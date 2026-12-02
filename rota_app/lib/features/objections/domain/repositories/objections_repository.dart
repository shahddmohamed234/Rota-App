/*
 * ============================================================================
 * FILE: lib/features/objections/domain/repositories/objections_repository.dart
 * OWNER: Developer 4 (Data Models & Domain Contracts Lead)
 * PHASE: Phase 0 — Foundation
 * ============================================================================
 *
 * PURPOSE:
 * Declares the abstract Domain repository contract for submitting new OCR
 * objections (`In Review`), querying objections by filter/status, and executing
 * Note Owner approval (`Resolved` + automatic `NoteEntity.ocrText` patching in
 * Hive) or rejection (`Rejected`).
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/enums/objection_status.dart`
 * - `lib/core/error/failures.dart`
 * - `lib/features/courses/domain/entities/note_entity.dart`
 * - `lib/features/objections/domain/entities/objection_entity.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 4 (Human-in-the-Loop OCR Objections & Note Owner Approval):
 *   `reviewObjectionByOwner` verifies `currentUserId == note.ownerId` and
 *   `currentUserId != objection.submitterId`; when `approve == true`, it
 *   atomically patches the target `NoteEntity.ocrText` in Hive and updates the
 *   `ObjectionEntity.status` to `ObjectionStatus.resolved`.
 * - Rule 5 (Single Source of Truth): Returns the updated `NoteEntity` from
 *   `features/courses/domain/entities/note_entity.dart` alongside the updated
 *   `ObjectionEntity`.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Define return record or value class `class ObjectionReviewOutcome`:
 *    - `final ObjectionEntity updatedObjection;`
 *    - `final NoteEntity updatedNote;`
 *    - `const ObjectionReviewOutcome({required this.updatedObjection, required this.updatedNote});`
 * 2. Create `abstract class ObjectionsRepository`:
 *    - `Future<Either<Failure, List<ObjectionEntity>>> getObjections({ObjectionStatus? statusFilter, String? noteIdFilter});`
 *    - `Future<Either<Failure, ObjectionEntity>> getObjectionById(String objectionId);`
 *    - `Future<Either<Failure, ObjectionEntity>> submitOcrObjection({required String noteId, required String submitterId, required String submitterName, required String submitterEmail, required String erroneousSnippet, required String proposedCorrection, String? explanation});`
 *    - `Future<Either<Failure, ObjectionReviewOutcome>> reviewObjectionByOwner({required String objectionId, required String actingUserId, required bool approve, String? ownerReviewComment});`
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Define `ObjectionReviewOutcome` and `ObjectionsRepository` interface with all 4 methods.
 * ============================================================================
 */
import '../../../../core/enums/objection_status.dart';
import '../../../../core/error/failures.dart';
import '../../../courses/domain/entities/note_entity.dart';
import '../entities/objection_entity.dart';

class ObjectionReviewOutcome {
  final ObjectionEntity updatedObjection;
  final NoteEntity updatedNote;

  const ObjectionReviewOutcome({
    required this.updatedObjection,
    required this.updatedNote,
  });
}

abstract class ObjectionsRepository {
  Future<Either<Failure, List<ObjectionEntity>>> getObjections({
    ObjectionStatus? statusFilter,
    String? noteIdFilter,
  });

  Future<Either<Failure, ObjectionEntity>> getObjectionById(String objectionId);

  Future<Either<Failure, ObjectionEntity>> submitOcrObjection({
    required String noteId,
    required String submitterId,
    required String submitterName,
    required String submitterEmail,
    required String erroneousSnippet,
    required String proposedCorrection,
    String? explanation,
  });

  Future<Either<Failure, ObjectionReviewOutcome>> reviewObjectionByOwner({
    required String objectionId,
    required String actingUserId,
    required bool approve,
    String? ownerReviewComment,
  });
}
