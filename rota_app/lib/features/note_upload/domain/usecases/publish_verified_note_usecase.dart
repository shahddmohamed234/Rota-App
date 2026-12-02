/*
 * ============================================================================
 * FILE: lib/features/note_upload/domain/usecases/publish_verified_note_usecase.dart
 * OWNER: Developer 5 (State & Business Logic Lead)
 * PHASE: Phase 1 — Core Services, DTOs, Utils, Shared Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Finalizes and publishes an English-verified lecture note (`NoteEntity`) to
 * the local Hive course library after the student has reviewed the OCR text in
 * the Split-View Comparator.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/config/app_config.dart`
 * - `lib/core/enums/language_filter_status.dart`
 * - `lib/core/error/failures.dart`
 * - `lib/features/courses/domain/entities/note_entity.dart`
 * - `lib/features/note_upload/domain/entities/ocr_pipeline_result_entity.dart`
 * - `lib/features/note_upload/domain/repositories/note_upload_repository.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 3 (On-Device English Language Filter Gate): Strictly blocks
 *   publication if `pipelineResult.languageStatus != LanguageFilterStatus.validEnglish`
 *   or `pipelineResult.detectedLanguageCode != 'en'`, returning
 *   `Left(NonEnglishLanguageFailure(...))`.
 * - Rule 5 (Single Source of Truth): Produces and persists a canonical
 *   `NoteEntity` in `HiveBoxes.notesBox`.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class PublishVerifiedNoteUseCase`:
 *    - `final NoteUploadRepository repository;`
 *    - `const PublishVerifiedNoteUseCase(this.repository);`
 * 2. Method `Future<Either<Failure, NoteEntity>> call({required OcrPipelineResultEntity pipelineResult, required String finalReviewedOcrText}) async`:
 *    - Check `if (!pipelineResult.isEnglishValid)` -> return `Left(NonEnglishLanguageFailure('Cannot publish note: language filter status is not valid English.', detectedLanguage: pipelineResult.detectedLanguageCode))`.
 *    - Check `if (finalReviewedOcrText.trim().length < AppConfig.minOcrTextCharacters)` -> return `const Left(ValidationFailure('Reviewed OCR text cannot be empty or shorter than 20 characters.'))`.
 *    - Delegate to `repository.publishVerifiedNote(pipelineResult: pipelineResult, finalReviewedOcrText: finalReviewedOcrText.trim())`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [x] Implement `PublishVerifiedNoteUseCase` enforcing Rule 3 English gate before saving to Hive.
 * ============================================================================
 */

import '../../../../core/config/app_config.dart';
import '../../../../core/error/failures.dart';
import '../../../courses/domain/entities/note_entity.dart';
import '../entities/ocr_pipeline_result_entity.dart';
import '../repositories/note_upload_repository.dart';

/// Publishes an English-verified lecture note to the local library.
class PublishVerifiedNoteUseCase {
  final NoteUploadRepository repository;

  /// Creates a [PublishVerifiedNoteUseCase] backed by [repository].
  const PublishVerifiedNoteUseCase(this.repository);

  /// Enforces the Rule 3 English-only gate and minimum OCR text length before
  /// saving the note via [repository].
  Future<Either<Failure, NoteEntity>> call({
    required OcrPipelineResultEntity pipelineResult,
    required String finalReviewedOcrText,
  }) async {
    if (!pipelineResult.isEnglishValid) {
      return Left<Failure, NoteEntity>(
        NonEnglishLanguageFailure(
          'Cannot publish note: language filter status is not valid English.',
          detectedLanguage: pipelineResult.detectedLanguageCode,
        ),
      );
    }

    final String trimmedText = finalReviewedOcrText.trim();
    if (trimmedText.length < AppConfig.minOcrTextCharacters) {
      return const Left<Failure, NoteEntity>(
        ValidationFailure(
          'Reviewed OCR text cannot be empty or shorter than 20 characters.',
        ),
      );
    }

    return repository.publishVerifiedNote(
      pipelineResult: pipelineResult,
      finalReviewedOcrText: trimmedText,
    );
  }
}
