// ============================================================================
// FILE: lib/features/objections/data/datasources/objections_local_datasource.dart
// OWNER: Developer 3 (Local Persistence & On-Device ML/OCR Lead)
// PHASE: Phase 2 – Local Data Layer, Cubits, Feature Widgets
// ============================================================================

import '../../../../core/enums/objection_status.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/services/hive_init_service.dart';
import '../../../../core/utils/text_patch_helper.dart';
import '../../../courses/data/models/note_model.dart';
import '../../../profile/data/models/local_notification_model.dart';
import '../../domain/repositories/objections_repository.dart';
import '../models/objection_model.dart';

/// Contract for local Hive reads and transactional writes for OCR objections.
abstract class ObjectionsLocalDataSource {
  /// Returns all objections, optionally filtered by [statusFilter],
  /// [noteIdFilter], [submitterId], or [noteOwnerId].
  Future<List<ObjectionModel>> getObjections({
    ObjectionStatus? statusFilter,
    String? noteIdFilter,
    String? submitterId,
    String? noteOwnerId,
  });

  /// Returns the [ObjectionModel] with [objectionId], throwing
  /// [LocalCacheException] if not found.
  Future<ObjectionModel> getObjectionById(String objectionId);

  /// Submits a new OCR objection after verifying the erroneous snippet exists
  /// in the note's OCR text. Creates a local notification for the note owner.
  Future<ObjectionModel> submitOcrObjection({
    required String noteId,
    required String submitterId,
    required String submitterName,
    required String submitterEmail,
    required String erroneousSnippet,
    required String proposedCorrection,
    String? explanation,
  });

  /// Reviews an objection as the note owner: approves (patching the note OCR
  /// text) or rejects. Creates a local notification for the submitter and
  /// returns both the updated objection and note inside [ObjectionReviewOutcome].
  Future<ObjectionReviewOutcome> reviewObjectionByOwner({
    required String objectionId,
    required String actingUserId,
    required bool approve,
    String? ownerReviewComment,
  });
}

/// [ObjectionsLocalDataSource] implementation backed by [HiveInitService].
class ObjectionsLocalDataSourceImpl implements ObjectionsLocalDataSource {
  /// Creates an [ObjectionsLocalDataSourceImpl] with the required [hiveService].
  const ObjectionsLocalDataSourceImpl({required this._hiveService});

  final HiveInitService _hiveService;

  @override
  Future<List<ObjectionModel>> getObjections({
    ObjectionStatus? statusFilter,
    String? noteIdFilter,
    String? submitterId,
    String? noteOwnerId,
  }) async {
    try {
      final List<ObjectionModel> objections = _hiveService.objectionsBox.values
          .whereType<Map>()
          .map(
            (dynamic raw) =>
                ObjectionModel.fromMap(raw as Map<dynamic, dynamic>),
          )
          .where((ObjectionModel o) {
            if (statusFilter != null && o.status != statusFilter) {
              return false;
            }
            if (noteIdFilter != null && o.noteId != noteIdFilter) {
              return false;
            }
            if (submitterId != null && o.submitterId != submitterId) {
              return false;
            }
            if (noteOwnerId != null && o.noteOwnerId != noteOwnerId) {
              return false;
            }
            return true;
          })
          .toList();

      objections.sort(
        (ObjectionModel a, ObjectionModel b) =>
            b.createdAt.compareTo(a.createdAt),
      );
      return objections;
    } catch (e) {
      throw LocalCacheException('Failed to load objections: $e');
    }
  }

  @override
  Future<ObjectionModel> getObjectionById(String objectionId) async {
    try {
      final dynamic raw = _hiveService.objectionsBox.get(objectionId);
      if (raw == null) {
        throw LocalCacheException('Objection not found: $objectionId');
      }
      return ObjectionModel.fromMap(raw as Map<dynamic, dynamic>);
    } on RotaAppException {
      rethrow;
    } catch (e) {
      throw LocalCacheException('Failed to load objection $objectionId: $e');
    }
  }

  @override
  Future<ObjectionModel> submitOcrObjection({
    required String noteId,
    required String submitterId,
    required String submitterName,
    required String submitterEmail,
    required String erroneousSnippet,
    required String proposedCorrection,
    String? explanation,
  }) async {
    try {
      // Load the target note.
      final dynamic rawNote = _hiveService.notesBox.get(noteId);
      if (rawNote == null) {
        throw LocalCacheException('Note not found: $noteId');
      }
      final NoteModel note = NoteModel.fromMap(
        rawNote as Map<dynamic, dynamic>,
      );

      if(submitterId == note.ownerId){
        throw const UnauthorizedObjectionApprovalException(
          'You cannot submit an OCR objection on your own note.',
        );
      }

      final String trimmedSnippet = erroneousSnippet.trim();
      final String trimmedCorrection = proposedCorrection.trim();
      final String? trimmedExplanation = explanation?.trim();
      final String? normalizedExplanation =
          (trimmedExplanation == null || trimmedExplanation.isEmpty)
          ? null
          : trimmedExplanation;

      // Verify the erroneous snippet is non-empty and exists in the note OCR.
      if (trimmedSnippet.isEmpty ||
          trimmedCorrection.isEmpty ||
          !note.ocrText.contains(trimmedSnippet)) {
        throw const TextPatchException(
          'The erroneous snippet was not found in the note OCR text.',
        );
      }

      // Create and persist the objection.
      final String objectionId = 'obj_${DateTime.now().millisecondsSinceEpoch}';
      final ObjectionModel objection = ObjectionModel(
        id: objectionId,
        noteId: note.id,
        noteTitle: note.title,
        courseId: note.courseId,
        courseCode: note.courseCode,
        noteOwnerId: note.ownerId,
        noteOwnerName: note.ownerName,
        submitterId: submitterId,
        submitterName: submitterName,
        submitterEmail: submitterEmail,
        erroneousSnippet: trimmedSnippet,
        proposedCorrection: trimmedCorrection,
        explanation: normalizedExplanation,
        status: ObjectionStatus.inReview,
        createdAt: DateTime.now(),
      );
      await _hiveService.objectionsBox.put(objectionId, objection.toMap());

      // Notify the note owner.
      await _persistNotification(
        recipientUserId: note.ownerId,
        title: 'New OCR Objection',
        body:
            '$submitterName flagged a possible error in "${note.title}". '
            'Please review the objection.',
        relatedNoteId: note.id,
        relatedObjectionId: objectionId,
      );

      return objection;
    } on RotaAppException {
      rethrow;
    } catch (e) {
      throw LocalCacheException('Failed to submit objection: $e');
    }
  }

  @override
  Future<ObjectionReviewOutcome> reviewObjectionByOwner({
    required String objectionId,
    required String actingUserId,
    required bool approve,
    String? ownerReviewComment,
  }) async {
    try {
      // 1. Load objection and note.
      final ObjectionModel objection = await getObjectionById(objectionId);
      final dynamic rawNote = _hiveService.notesBox.get(objection.noteId);
      if (rawNote == null) {
        throw LocalCacheException('Note not found: ${objection.noteId}');
      }
      final NoteModel note = NoteModel.fromMap(
        rawNote as Map<dynamic, dynamic>,
      );

      // 2. Only the note owner may review.
      if (actingUserId != note.ownerId) {
        throw const UnauthorizedObjectionApprovalException(
          'Only the Note Owner can approve or reject this objection.',
        );
      }

      // 3. Submitter cannot approve their own objection.
      if (actingUserId == objection.submitterId) {
        throw const UnauthorizedObjectionApprovalException(
          'The objection submitter can never approve their own objection.',
        );
      }

      // 4. Only in-review objections can be acted upon.
      if (objection.status != ObjectionStatus.inReview) {
        throw const UnauthorizedObjectionApprovalException(
          'This objection has already been finalized.',
        );
      }

      final DateTime reviewedAt = DateTime.now();
      NoteModel resultingNote = note;

      if (approve) {
        // 5a. Apply the text patch to the note's OCR text.
        final String patchedOcr = TextPatchHelper.applyApprovedPatch(
          originalOcrText: note.ocrText,
          erroneousSnippet: objection.erroneousSnippet,
          proposedCorrection: objection.proposedCorrection,
        );

        resultingNote = NoteModel(
          id: note.id,
          courseId: note.courseId,
          courseCode: note.courseCode,
          title: note.title,
          weekLabel: note.weekLabel,
          ownerId: note.ownerId,
          ownerName: note.ownerName,
          ownerEmail: note.ownerEmail,
          fileType: note.fileType,
          originalFileName: note.originalFileName,
          originalFilePath: note.originalFilePath,
          renderedImagePaths: note.renderedImagePaths,
          fileSizeBytes: note.fileSizeBytes,
          ocrText: patchedOcr,
          detectedLanguageCode: note.detectedLanguageCode,
          languageConfidence: note.languageConfidence,
          languageStatus: note.languageStatus,
          appliedObjectionPatchesCount: note.appliedObjectionPatchesCount + 1,
          createdAt: note.createdAt,
          updatedAt: reviewedAt,
        );
        await _hiveService.notesBox.put(note.id, resultingNote.toMap());
      }

      // 6. Update the objection status.
      final ObjectionModel updatedObjection = ObjectionModel(
        id: objection.id,
        noteId: objection.noteId,
        noteTitle: objection.noteTitle,
        courseId: objection.courseId,
        courseCode: objection.courseCode,
        noteOwnerId: objection.noteOwnerId,
        noteOwnerName: objection.noteOwnerName,
        submitterId: objection.submitterId,
        submitterName: objection.submitterName,
        submitterEmail: objection.submitterEmail,
        erroneousSnippet: objection.erroneousSnippet,
        proposedCorrection: objection.proposedCorrection,
        explanation: objection.explanation,
        status: approve ? ObjectionStatus.resolved : ObjectionStatus.rejected,
        ownerReviewComment: ownerReviewComment,
        createdAt: objection.createdAt,
        reviewedAt: reviewedAt,
      );
      await _hiveService.objectionsBox.put(
        objection.id,
        updatedObjection.toMap(),
      );

      // 7. Notify the submitter of the owner's decision.
      final String outcomeLabel = approve ? 'approved ✓' : 'rejected ✗';
      await _persistNotification(
        recipientUserId: objection.submitterId,
        title: 'Objection ${approve ? 'Approved' : 'Rejected'}',
        body:
            '${objection.noteOwnerName} has $outcomeLabel your objection on '
            '"${objection.noteTitle}".',
        relatedNoteId: objection.noteId,
        relatedObjectionId: objection.id,
      );

      return ObjectionReviewOutcome(
        updatedObjection: updatedObjection.toEntity(),
        updatedNote: resultingNote.toEntity(),
      );
    } on RotaAppException {
      rethrow;
    } catch (e) {
      throw LocalCacheException('Failed to review objection: $e');
    }
  }

  // ---------------------------------------------------------------------------
  // Private helpers
  // ---------------------------------------------------------------------------

  Future<void> _persistNotification({
    required String recipientUserId,
    required String title,
    required String body,
    String? relatedNoteId,
    String? relatedObjectionId,
  }) async {
    final String notifId = 'notif_${DateTime.now().millisecondsSinceEpoch}';
    final LocalNotificationModel notification = LocalNotificationModel(
      id: notifId,
      recipientUserId: recipientUserId,
      title: title,
      body: body,
      relatedNoteId: relatedNoteId,
      relatedObjectionId: relatedObjectionId,
      createdAt: DateTime.now(),
    );
    await _hiveService.notificationsBox.put(notifId, notification.toMap());
  }
}
