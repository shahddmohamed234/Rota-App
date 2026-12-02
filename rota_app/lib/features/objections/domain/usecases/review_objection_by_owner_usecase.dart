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
 * - [x] Define `ReviewObjectionParams` and `ReviewObjectionByOwnerUseCase`.
 * - [x] Enforce strict Note Owner check (`actingUserId == noteOwnerId`) and non-self-approval check (`actingUserId != submitterId`).
 * ============================================================================
 */

import 'package:equatable/equatable.dart';

import '../../../../core/enums/objection_status.dart';
import '../../../../core/error/failures.dart';
import '../entities/objection_entity.dart';
import '../repositories/objections_repository.dart';

/// Parameters required for a Note Owner to approve or reject an OCR objection.
class ReviewObjectionParams extends Equatable {
  final String objectionId;
  final String actingUserId;
  final bool approve;
  final String? ownerReviewComment;

  /// Creates [ReviewObjectionParams] for [ReviewObjectionByOwnerUseCase].
  const ReviewObjectionParams({
    required this.objectionId,
    required this.actingUserId,
    required this.approve,
    this.ownerReviewComment,
  });

  @override
  List<Object?> get props => <Object?>[
    objectionId,
    actingUserId,
    approve,
    ownerReviewComment,
  ];
}

/// Enforces Rule 4 Note Owner authorization before approving (patching OCR
/// text) or rejecting an OCR correction objection.
class ReviewObjectionByOwnerUseCase {
  final ObjectionsRepository repository;

  /// Creates a [ReviewObjectionByOwnerUseCase] backed by [repository].
  const ReviewObjectionByOwnerUseCase(this.repository);

  /// Verifies Note Owner identity and anti-self-approval before applying the
  /// owner's decision via [repository].
  Future<Either<Failure, ObjectionReviewOutcome>> call(
    ReviewObjectionParams params,
  ) async {
    if (params.actingUserId.trim().isEmpty) {
      return const Left<Failure, ObjectionReviewOutcome>(
        ObjectionPermissionFailure(
          'Only an authenticated Note Owner can review an OCR objection.',
        ),
      );
    }

    final Either<Failure, ObjectionEntity> fetchResult =
        await repository.getObjectionById(params.objectionId);

    return fetchResult.fold(
      (Failure failure) => Left<Failure, ObjectionReviewOutcome>(failure),
      (ObjectionEntity objection) async {
        if (params.actingUserId != objection.noteOwnerId) {
          return const Left<Failure, ObjectionReviewOutcome>(
            ObjectionPermissionFailure(
              'Only the Note Owner can approve or reject an OCR objection.',
            ),
          );
        }

        if (params.actingUserId == objection.submitterId) {
          return const Left<Failure, ObjectionReviewOutcome>(
            ObjectionPermissionFailure(
              'Submitters cannot approve or reject their own OCR objection.',
            ),
          );
        }

        if (objection.status != ObjectionStatus.inReview) {
          return const Left<Failure, ObjectionReviewOutcome>(
            ValidationFailure('This objection has already been finalized.'),
          );
        }

        return repository.reviewObjectionByOwner(
          objectionId: params.objectionId,
          actingUserId: params.actingUserId,
          approve: params.approve,
          ownerReviewComment: params.ownerReviewComment?.trim().isEmpty == true
              ? null
              : params.ownerReviewComment?.trim(),
        );
      },
    );
  }
}
