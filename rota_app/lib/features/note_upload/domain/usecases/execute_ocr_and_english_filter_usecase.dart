/*
 * ============================================================================
 * FILE: lib/features/note_upload/domain/usecases/execute_ocr_and_english_filter_usecase.dart
 * OWNER: Developer 5 (State & Business Logic Lead)
 * PHASE: Phase 1 — Core Services, DTOs, Utils, Shared Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Executes the on-device AI pipeline on a validated `UploadDraftEntity`:
 * converts PDF pages to images via `pdfx` (if `.pdf`), extracts text via
 * Google ML Kit Text Recognition, and evaluates the extracted text via Google
 * ML Kit Language Identification to enforce the English-only gate.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/config/app_config.dart`
 * - `lib/core/enums/language_filter_status.dart`
 * - `lib/core/error/failures.dart`
 * - `lib/features/note_upload/domain/entities/ocr_pipeline_result_entity.dart`
 * - `lib/features/note_upload/domain/entities/upload_draft_entity.dart`
 * - `lib/features/note_upload/domain/repositories/note_upload_repository.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 2 (Dual File Format & `pdfx` Rendering): Routes `.pdf` drafts through
 *   `pdfx` page-to-image conversion before OCR.
 * - Rule 3 (On-Device English Language Filter Gate): Verifies that the
 *   extracted OCR text is English (`detectedLanguageCode == 'en'` and
 *   `languageConfidence >= 0.65`). Non-English notes return an
 *   `OcrPipelineResultEntity` with `LanguageFilterStatus.invalidNonEnglish` so
 *   the presentation layer routes to the "Not Valid" screen.
 *   Directly tested in `test/features/note_upload/english_filter_gate_test.dart`.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class ExecuteOcrAndEnglishFilterUseCase`:
 *    - `final NoteUploadRepository repository;`
 *    - `const ExecuteOcrAndEnglishFilterUseCase(this.repository);`
 * 2. Method `Future<Either<Failure, OcrPipelineResultEntity>> call({required UploadDraftEntity draft, String? simulatedOcrTextOverride}) async`:
 *    - Double-checks Rule 2 constraints on `draft.fileSizeBytes <= AppConfig.maxUploadFileSizeBytes`.
 *    - Delegates to `repository.executeOcrAndLanguagePipeline(draft: draft, simulatedOcrTextOverride: simulatedOcrTextOverride)`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [x] Implement `ExecuteOcrAndEnglishFilterUseCase` calling `repository.executeOcrAndLanguagePipeline`.
 * ============================================================================
 */

import '../../../../core/config/app_config.dart';
import '../../../../core/error/failures.dart';
import '../entities/ocr_pipeline_result_entity.dart';
import '../entities/upload_draft_entity.dart';
import '../repositories/note_upload_repository.dart';

/// Executes on-device PDF rendering, OCR text extraction, and English-language
/// gate verification on an [UploadDraftEntity].
class ExecuteOcrAndEnglishFilterUseCase {
  final NoteUploadRepository repository;

  /// Creates an [ExecuteOcrAndEnglishFilterUseCase] backed by [repository].
  const ExecuteOcrAndEnglishFilterUseCase(this.repository);

  /// Re-validates the 20 MB Rule 2 size cap and runs the OCR + Language ID
  /// pipeline via [repository].
  Future<Either<Failure, OcrPipelineResultEntity>> call({
    required UploadDraftEntity draft,
    String? simulatedOcrTextOverride,
  }) async {
    if (!AppConfig.isBytesWithinLimit(draft.fileSizeBytes)) {
      return const Left<Failure, OcrPipelineResultEntity>(
        FileSizeExceededFailure(
          'File size exceeds the maximum allowed 20 MB limit.',
        ),
      );
    }

    return repository.executeOcrAndLanguagePipeline(
      draft: draft,
      simulatedOcrTextOverride: simulatedOcrTextOverride,
    );
  }
}
