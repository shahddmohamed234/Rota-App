/*
 * ============================================================================
 * FILE: lib/features/objections/domain/usecases/submit_ocr_objection_usecase.dart
 * OWNER: Developer 5 (State & Business Logic Lead)
 * PHASE: Phase 1 — Core Services, DTOs, Utils, Shared Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Validates and submits a new Human-in-the-Loop OCR Objection (`In Review`)
 * against an erroneous OCR text snippet in a published lecture note.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/error/failures.dart`
 * - `lib/features/objections/domain/entities/objection_entity.dart`
 * - `lib/features/objections/domain/repositories/objections_repository.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 4 (Human-in-the-Loop OCR Objections): Validates that
 *   `erroneousSnippet` and `proposedCorrection` are non-empty and not identical
 *   before creating the `In Review` objection in Hive.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create parameter class `class SubmitObjectionParams`:
 *    - `final String noteId;`
 *    - `final String submitterId;`
 *    - `final String submitterName;`
 *    - `final String submitterEmail;`
 *    - `final String erroneousSnippet;`
 *    - `final String proposedCorrection;`
 *    - `final String? explanation;`
 * 2. Create `class SubmitOcrObjectionUseCase`:
 *    - `final ObjectionsRepository repository;`
 *    - `const SubmitOcrObjectionUseCase(this.repository);`
 *    - `Future<Either<Failure, ObjectionEntity>> call(SubmitObjectionParams params) async`:
 *      - If `params.erroneousSnippet.trim().isEmpty`, return `const Left(ValidationFailure('Please provide the erroneous OCR snippet from the note.'))`.
 *      - If `params.proposedCorrection.trim().isEmpty`, return `const Left(ValidationFailure('Please provide the proposed text correction.'))`.
 *      - If `params.erroneousSnippet.trim() == params.proposedCorrection.trim()`, return `const Left(ValidationFailure('Proposed correction must differ from the erroneous snippet.'))`.
 *      - Delegate to `repository.submitOcrObjection(...)`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [x] Define `SubmitObjectionParams` and `SubmitOcrObjectionUseCase`.
 * ============================================================================
 */

import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../entities/objection_entity.dart';
import '../repositories/objections_repository.dart';

/// Parameters required to submit a new Human-in-the-Loop OCR objection.
class SubmitObjectionParams extends Equatable {
  final String noteId;
  final String submitterId;
  final String submitterName;
  final String submitterEmail;
  final String erroneousSnippet;
  final String proposedCorrection;
  final String? explanation;

  /// Creates [SubmitObjectionParams] for [SubmitOcrObjectionUseCase].
  const SubmitObjectionParams({
    required this.noteId,
    required this.submitterId,
    required this.submitterName,
    required this.submitterEmail,
    required this.erroneousSnippet,
    required this.proposedCorrection,
    this.explanation,
  });

  @override
  List<Object?> get props => <Object?>[
    noteId,
    submitterId,
    submitterName,
    submitterEmail,
    erroneousSnippet,
    proposedCorrection,
    explanation,
  ];
}

/// Validates and submits a peer OCR correction objection in `In Review` status.
class SubmitOcrObjectionUseCase {
  final ObjectionsRepository repository;

  /// Creates a [SubmitOcrObjectionUseCase] backed by [repository].
  const SubmitOcrObjectionUseCase(this.repository);

  /// Enforces Rule 4 input validation before persisting the objection.
  Future<Either<Failure, ObjectionEntity>> call(
    SubmitObjectionParams params,
  ) async {
    final String trimmedSnippet = params.erroneousSnippet.trim();
    final String trimmedCorrection = params.proposedCorrection.trim();

    if (trimmedSnippet.isEmpty) {
      return const Left<Failure, ObjectionEntity>(
        ValidationFailure('Please provide the erroneous OCR snippet from the note.'),
      );
    }

    if (trimmedCorrection.isEmpty) {
      return const Left<Failure, ObjectionEntity>(
        ValidationFailure('Please provide the proposed text correction.'),
      );
    }

    if (trimmedSnippet == trimmedCorrection) {
      return const Left<Failure, ObjectionEntity>(
        ValidationFailure(
          'Proposed correction must differ from the erroneous snippet.',
        ),
      );
    }

    return repository.submitOcrObjection(
      noteId: params.noteId,
      submitterId: params.submitterId,
      submitterName: params.submitterName,
      submitterEmail: params.submitterEmail,
      erroneousSnippet: trimmedSnippet,
      proposedCorrection: trimmedCorrection,
      explanation: params.explanation?.trim().isEmpty == true
          ? null
          : params.explanation?.trim(),
    );
  }
}
