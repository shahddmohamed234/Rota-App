/*
 * ============================================================================
 * FILE: lib/features/objections/domain/usecases/review_objection_by_owner_usecase.dart
 * OWNER: Developer 5 (State & Business Logic Lead)
 * PHASE: Phase 1 — Core Services, DTOs, Utils, Shared Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Executes the Domain use case for a Note Owner approving (`Resolved` +
 * automatic OCR text patching in Hive) or rejecting (`Rejected`) an `In Review`
 * OCR objection.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/error/failures.dart`
 * - `lib/features/objections/domain/repositories/objections_repository.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 4 (Human-in-the-Loop OCR Objections & Note Owner Approval):
 *   - Strictly verifies at the Domain boundary that `actingUserId` is non-empty,
 *     matches `note.ownerId`, and is never the objection `submitterId`.
 *   - When `approve == true`, triggers automatic OCR text patching and Hive
 *     persistence via `ObjectionsRepository.reviewObjectionByOwner`.
 *   - Directly tested by `test/features/objections/owner_approval_and_patch_test.dart`.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create parameter class `class ReviewObjectionParams`:
 *    - `final String objectionId;`
 *    - `final String actingUserId;`
 *    - `final bool approve;`
 *    - `final String? ownerReviewComment;`
 *    - `const ReviewObjectionParams({required this.objectionId, required this.actingUserId, required this.approve, this.ownerReviewComment});`
 * 2. Create `class ReviewObjectionByOwnerUseCase`:
 *    - `final ObjectionsRepository repository;`
 *    - `const ReviewObjectionByOwnerUseCase(this.repository);`
 *    - `Future<Either<Failure, ObjectionReviewOutcome>> call(ReviewObjectionParams params) async`:
 *      - Pre-check objection via `repository.getObjectionById(params.objectionId)`:
 *        - If `params.actingUserId != objection.noteOwnerId`, return `const Left(ObjectionPermissionFailure('Only the Note Owner can approve or reject an OCR objection.'))`.
 *        - If `params.actingUserId == objection.submitterId`, return `const Left(ObjectionPermissionFailure('Submitters cannot approve or reject their own OCR objection.'))`.
 *      - Delegate to `repository.reviewObjectionByOwner(...)`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Define `ReviewObjectionParams` and `ReviewObjectionByOwnerUseCase`.
 * - [ ] Enforce strict Note Owner check (`actingUserId == noteOwnerId`) and non-self-approval check (`actingUserId != submitterId`).
 * ============================================================================
 */
