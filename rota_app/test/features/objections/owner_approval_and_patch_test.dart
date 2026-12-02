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
import 'package:flutter_test/flutter_test.dart';

import 'package:rota_app/core/enums/objection_status.dart';
import 'package:rota_app/core/utils/text_patch_helper.dart';
import 'package:rota_app/features/objections/domain/entities/objection_entity.dart';

void main() {
  const ownerId = 'user_student_a';
  const submitterId = 'user_student_b';
  const thirdPartyId = 'user_student_c';

  const originalText =
      'The backpropogation gradients are calculated during training.';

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

      expect(
        patchedText,
        'The backpropagation gradients are calculated during training.',
      );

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
}
