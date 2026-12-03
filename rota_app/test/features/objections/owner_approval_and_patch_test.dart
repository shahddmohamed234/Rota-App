/*
 * ============================================================================
 * FILE: test/features/objections/owner_approval_and_patch_test.dart
 * OWNER: Developer 6 (Feature Screens & QA Lead)
 * PHASE: Phase 4 — QA & Business Rule Tests
 * ============================================================================
 *
 * PURPOSE:
 * Unit/Integration test suite verifying **Critical Business Rule 4
 * (Human-in-the-Loop OCR Objections, Note Owner-Only Approval Gate, and
 * Automatic Searchable OCR Text Patching)** across `ObjectionEntity`,
 * `TextPatchHelper`, `ReviewObjectionByOwnerUseCase`, and
 * `ObjectionsRepositoryImpl`.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `package:flutter_test/flutter_test.dart`
 * - `lib/core/enums/objection_status.dart`
 * - `lib/core/error/failures.dart`
 * - `lib/core/utils/text_patch_helper.dart`
 * - `lib/features/courses/domain/entities/note_entity.dart`
 * - `lib/features/objections/domain/entities/objection_entity.dart`
 * - `lib/features/objections/domain/usecases/review_objection_by_owner_usecase.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 4 (Human-in-the-Loop OCR Objections & Note Owner Approval):
 *   1. Any student can submit an objection (`ObjectionStatus.inReview`).
 *   2. **Only the Note Owner** (`actingUserId == note.ownerId`) can Approve
 *      (`ObjectionStatus.resolved`) or Reject (`ObjectionStatus.rejected`) an
 *      objection.
 *   3. The submitter (`actingUserId == objection.submitterId`) or any third-party
 *      student (`actingUserId != note.ownerId`) is strictly blocked with
 *      `Left(ObjectionPermissionFailure)`.
 *   4. When the Note Owner approves (`approve: true`), the note's `ocrText` is
 *      automatically patched (`erroneousSnippet` replaced by `proposedCorrection`),
 *      `appliedObjectionPatchesCount` increments by 1, and the patched note is
 *      persisted in Hive.
 *   5. When the Note Owner rejects (`approve: false`), the objection transitions
 *      to `ObjectionStatus.rejected` and `note.ocrText` remains unchanged.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `void main()` with `group('Rule 4 — Note Owner Objection Approval & Automatic OCR Patch Tests', () { ... })`.
 * 2. Test Cases to Implement:
 *    - Test 1 (Submitter Cannot Approve Their Own Objection):
 *      Student B (`user_student_b`) submits an objection on Student A's note
 *      (`ownerId: 'user_student_a'`). When Student B attempts to call
 *      `ReviewObjectionByOwnerUseCase(actingUserId: 'user_student_b', approve: true)`,
 *      it returns `Left(ObjectionPermissionFailure)` and `note.ocrText` is unchanged.
 *    - Test 2 (Third-Party Non-Owner Cannot Approve or Reject):
 *      When Student C (`user_student_c`) attempts to approve or reject the
 *      objection on Student A's note, it returns `Left(ObjectionPermissionFailure)`.
 *    - Test 3 (Self-Submitted Objection by Note Owner Cannot Be Self-Approved):
 *      Even if `noteOwnerId == submitterId`, `objection.canBeReviewedBy(userId)`
 *      returns `false` because submitters can never approve their own objection.
 *    - Test 4 (Note Owner Approval Automatically Patches `note.ocrText` & Sets Status to `Resolved`):
 *      When Student A (`actingUserId: 'user_student_a'`) approves the objection
 *      (`erroneousSnippet: 'backpropogation gradients'`, `proposedCorrection: 'backpropagation gradients'`),
 *      the use case returns `Right(ObjectionReviewOutcome)` where:
 *      - `updatedObjection.status == ObjectionStatus.resolved`
 *      - `updatedNote.ocrText.contains('backpropagation gradients') == true`
 *      - `updatedNote.ocrText.contains('backpropogation gradients') == false`
 *      - `updatedNote.appliedObjectionPatchesCount == 1`
 *    - Test 5 (Note Owner Rejection Sets Status to `Rejected` Without Modifying `note.ocrText`):
 *      When Student A calls `ReviewObjectionByOwnerUseCase(actingUserId: 'user_student_a', approve: false)`,
 *      `updatedObjection.status == ObjectionStatus.rejected` and `updatedNote.ocrText`
 *      retains the original unpatched text.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement all 5 test cases verifying Note Owner authorization, submitter self-approval block, automatic OCR text patching on approval, and unchanged OCR text on rejection.
 * ============================================================================
 */

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:rota_app/core/enums/objection_status.dart';
import 'package:rota_app/core/enums/language_filter_status.dart';
import 'package:rota_app/core/enums/note_file_type.dart';
import 'package:rota_app/core/error/failures.dart';
import 'package:rota_app/core/services/hive_init_service.dart';
import 'package:rota_app/core/utils/text_patch_helper.dart';
import 'package:rota_app/features/courses/data/models/note_model.dart';
import 'package:rota_app/features/courses/domain/entities/note_entity.dart';
import 'package:rota_app/features/objections/data/datasources/objections_local_datasource.dart';
import 'package:rota_app/features/objections/data/models/objection_model.dart';
import 'package:rota_app/features/objections/data/repositories/objections_repository_impl.dart';
import 'package:rota_app/features/objections/domain/entities/objection_entity.dart';
import 'package:rota_app/features/objections/domain/usecases/review_objection_by_owner_usecase.dart';

void main() {
  const ownerId = 'user_student_a';
  const submitterId = 'user_student_b';
  const thirdPartyId = 'user_student_c';

  const originalText =
      'The backpropogation gradients are calculated during training.';

  const correctedText =
      'The backpropagation gradients are calculated during training.';

  late ObjectionEntity objection;

  setUp(() {
    objection = ObjectionEntity(
      id: 'objection_1',
      noteId: 'note_1',
      noteTitle: 'Week 4 Lecture Notes',
      courseId: 'course_comp301',
      courseCode: 'COMP301',
      noteOwnerId: ownerId,
      noteOwnerName: 'Student A',
      submitterId: submitterId,
      submitterName: 'Student B',
      submitterEmail: 'student.b@rota.edu.tr',
      erroneousSnippet: 'backpropogation gradients',
      proposedCorrection: 'backpropagation gradients',
      createdAt: DateTime(2026, 11, 28),
    );
  });

  group('Rule 4 - Owner Authorization and OCR Patch Tests', () {
    test('Submitter cannot review their own objection', () {
      expect(objection.canBeReviewedBy(submitterId), isFalse);
    });

    test('Third-party non-owner cannot review objection', () {
      expect(objection.canBeReviewedBy(thirdPartyId), isFalse);
    });

    test('Note owner cannot review a self-submitted objection', () {
      final selfSubmitted = objection.copyWith(
        submitterId: ownerId,
        submitterName: 'Student A',
        submitterEmail: 'student.a@rota.edu.tr',
      );

      expect(selfSubmitted.canBeReviewedBy(ownerId), isFalse);
    });

    test('Note owner can review a pending objection', () {
      expect(objection.status, ObjectionStatus.inReview);
      expect(objection.canBeReviewedBy(ownerId), isTrue);
    });

    test('OCR patch helper replaces erroneous text correctly', () {
      final patchedText = TextPatchHelper.applyApprovedPatch(
        originalOcrText: originalText,
        erroneousSnippet: objection.erroneousSnippet,
        proposedCorrection: objection.proposedCorrection,
      );

      expect(patchedText, correctedText);
      expect(patchedText, isNot(contains('backpropogation gradients')));
    });

    test('Finalized objections cannot be reviewed again', () {
      for (final status in [
        ObjectionStatus.resolved,
        ObjectionStatus.rejected,
      ]) {
        final finalized = objection.copyWith(status: status);

        expect(finalized.canBeReviewedBy(ownerId), isFalse);
      }
    });
  });

  group('Rule 4 - Owner Approval Hive Integration Tests', () {
    late Directory tempDirectory;
    late HiveInitService hiveService;
    late ObjectionsRepositoryImpl repository;
    late ReviewObjectionByOwnerUseCase reviewUseCase;

    NoteModel readStoredNote() {
      return NoteModel.fromMap(
        hiveService.notesBox.get('note_1') as Map<dynamic, dynamic>,
      );
    }

    ObjectionModel readStoredObjection() {
      return ObjectionModel.fromMap(
        hiveService.objectionsBox.get('objection_1') as Map<dynamic, dynamic>,
      );
    }

    setUp(() async {
      tempDirectory = await Directory.systemTemp.createTemp(
        'rota_owner_approval_test_',
      );

      hiveService = HiveInitService();

      await hiveService.initHive(testPath: tempDirectory.path);

      final localDataSource = ObjectionsLocalDataSourceImpl(
        hiveService: hiveService,
      );

      repository = ObjectionsRepositoryImpl(localDataSource: localDataSource);

      reviewUseCase = ReviewObjectionByOwnerUseCase(repository);

      final note = NoteEntity(
        id: 'note_1',
        courseId: 'course_comp301',
        courseCode: 'COMP301',
        title: 'Week 4 Lecture Notes',
        weekLabel: 'Week 4',
        ownerId: ownerId,
        ownerName: 'Student A',
        ownerEmail: 'student.a@rota.edu.tr',
        fileType: NoteFileType.handwrittenImage,
        originalFileName: 'lecture.jpg',
        originalFilePath: 'lecture.jpg',
        renderedImagePaths: const ['lecture.jpg'],
        fileSizeBytes: 1048576,
        ocrText: originalText,
        detectedLanguageCode: 'en',
        languageConfidence: 0.95,
        languageStatus: LanguageFilterStatus.validEnglish,
        appliedObjectionPatchesCount: 0,
        createdAt: DateTime(2026, 11, 28),
        updatedAt: DateTime(2026, 11, 28),
      );

      await hiveService.notesBox.put(
        note.id,
        NoteModel.fromEntity(note).toMap(),
      );

      await hiveService.objectionsBox.put(
        objection.id,
        ObjectionModel.fromEntity(objection).toMap(),
      );
    });

    tearDown(() async {
      await hiveService.closeAllBoxes();

      if (await tempDirectory.exists()) {
        await tempDirectory.delete(recursive: true);
      }
    });

    test('Submitter approval returns ObjectionPermissionFailure', () async {
      final result = await reviewUseCase(
        const ReviewObjectionParams(
          objectionId: 'objection_1',
          actingUserId: submitterId,
          approve: true,
        ),
      );

      expect(result.isLeft, isTrue);
      expect(result.leftOrNull, isA<ObjectionPermissionFailure>());

      expect(readStoredNote().ocrText, originalText);
      expect(readStoredNote().appliedObjectionPatchesCount, 0);
      expect(readStoredObjection().status, ObjectionStatus.inReview);
      expect(hiveService.notificationsBox.isEmpty, isTrue);
    });

    test('Third-party cannot approve or reject an objection', () async {
      for (final approve in [true, false]) {
        final result = await reviewUseCase(
          ReviewObjectionParams(
            objectionId: 'objection_1',
            actingUserId: thirdPartyId,
            approve: approve,
          ),
        );

        expect(result.isLeft, isTrue);
        expect(result.leftOrNull, isA<ObjectionPermissionFailure>());
      }

      expect(readStoredNote().ocrText, originalText);
      expect(readStoredNote().appliedObjectionPatchesCount, 0);
      expect(readStoredObjection().status, ObjectionStatus.inReview);
      expect(hiveService.notificationsBox.isEmpty, isTrue);
    });

    test('Owner cannot approve a self-submitted objection', () async {
      final selfSubmitted = objection.copyWith(
        submitterId: ownerId,
        submitterName: 'Student A',
        submitterEmail: 'student.a@rota.edu.tr',
      );

      await hiveService.objectionsBox.put(
        selfSubmitted.id,
        ObjectionModel.fromEntity(selfSubmitted).toMap(),
      );

      final result = await reviewUseCase(
        const ReviewObjectionParams(
          objectionId: 'objection_1',
          actingUserId: ownerId,
          approve: true,
        ),
      );

      expect(result.isLeft, isTrue);
      expect(result.leftOrNull, isA<ObjectionPermissionFailure>());
      expect(readStoredNote().ocrText, originalText);
      expect(readStoredObjection().status, ObjectionStatus.inReview);
      expect(hiveService.notificationsBox.isEmpty, isTrue);
    });

    test('Owner approval patches OCR and persists resolved status', () async {
      final result = await reviewUseCase(
        const ReviewObjectionParams(
          objectionId: 'objection_1',
          actingUserId: ownerId,
          approve: true,
        ),
      );

      expect(result.isRight, isTrue);

      final outcome = result.rightOrNull!;

      expect(outcome.updatedObjection.status, ObjectionStatus.resolved);
      expect(outcome.updatedNote.ocrText, correctedText);
      expect(
        outcome.updatedNote.ocrText,
        isNot(contains('backpropogation gradients')),
      );
      expect(outcome.updatedNote.appliedObjectionPatchesCount, 1);

      expect(readStoredNote().ocrText, correctedText);
      expect(readStoredNote().appliedObjectionPatchesCount, 1);
      expect(readStoredObjection().status, ObjectionStatus.resolved);
      expect(readStoredObjection().reviewedAt, isNotNull);

      expect(hiveService.notificationsBox.length, 1);

      final notification = hiveService.notificationsBox.values.single as Map;

      expect(notification['recipientUserId'], submitterId);
      expect(notification['relatedNoteId'], 'note_1');
      expect(notification['relatedObjectionId'], 'objection_1');
    });

    test('Owner rejection preserves original OCR text', () async {
      final result = await reviewUseCase(
        const ReviewObjectionParams(
          objectionId: 'objection_1',
          actingUserId: ownerId,
          approve: false,
          ownerReviewComment: 'Correction not required.',
        ),
      );

      expect(result.isRight, isTrue);

      final outcome = result.rightOrNull!;

      expect(outcome.updatedObjection.status, ObjectionStatus.rejected);
      expect(outcome.updatedNote.ocrText, originalText);
      expect(outcome.updatedNote.appliedObjectionPatchesCount, 0);

      expect(readStoredNote().ocrText, originalText);
      expect(readStoredNote().appliedObjectionPatchesCount, 0);
      expect(readStoredObjection().status, ObjectionStatus.rejected);
      expect(
        readStoredObjection().ownerReviewComment,
        'Correction not required.',
      );
      expect(readStoredObjection().reviewedAt, isNotNull);

      expect(hiveService.notificationsBox.length, 1);

      final notification = hiveService.notificationsBox.values.single as Map;

      expect(notification['recipientUserId'], submitterId);
    });

    test('Resolved objection cannot be approved twice', () async {
      const params = ReviewObjectionParams(
        objectionId: 'objection_1',
        actingUserId: ownerId,
        approve: true,
      );

      final firstResult = await reviewUseCase(params);
      expect(firstResult.isRight, isTrue);

      final secondResult = await reviewUseCase(params);
      expect(secondResult.isLeft, isTrue);

      expect(readStoredNote().ocrText, correctedText);
      expect(readStoredNote().appliedObjectionPatchesCount, 1);
      expect(readStoredObjection().status, ObjectionStatus.resolved);
      expect(hiveService.notificationsBox.length, 1);
    });
  });
}
