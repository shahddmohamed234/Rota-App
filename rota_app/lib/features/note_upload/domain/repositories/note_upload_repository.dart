/*
 * ============================================================================
 * FILE: lib/features/note_upload/domain/repositories/note_upload_repository.dart
 * OWNER: Developer 4 (Data Models & Domain Contracts Lead)
 * PHASE: Phase 0 — Foundation
 * ============================================================================
 *
 * PURPOSE:
 * Declares the abstract Domain repository contract for picking/validating
 * handwritten image or PDF files (<= 20 MB), executing the on-device `pdfx` +
 * Google ML Kit OCR + Language ID pipeline, and publishing verified English
 * lecture notes (`NoteEntity`) into the local course library.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/error/failures.dart`
 * - `lib/features/courses/domain/entities/note_entity.dart`
 * - `lib/features/note_upload/domain/entities/ocr_pipeline_result_entity.dart`
 * - `lib/features/note_upload/domain/entities/upload_draft_entity.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 2 (Dual File Format & 20 MB Cap): Exposes file picking from Camera,
 *   Gallery, or File Browser plus direct validation of raw file metadata.
 * - Rule 3 (On-Device English Language Filter Gate): `executeOcrAndLanguagePipeline`
 *   returns `OcrPipelineResultEntity` containing the English Language ID verdict;
 *   `publishVerifiedNote` strictly refuses to save any note whose `languageStatus != LanguageFilterStatus.validEnglish`.
 * - Rule 5 (Single Source of Truth): `publishVerifiedNote` returns the canonical
 *   `NoteEntity` from `features/courses/domain/entities/note_entity.dart`.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Define `enum FilePickSource { cameraImage, galleryImage, documentOrImageFile }`.
 * 2. Create `abstract class NoteUploadRepository`:
 *    - `Future<Either<Failure, UploadDraftEntity?>> pickAndValidateNoteFile({required FilePickSource source, required String courseId, required String courseCode, required String title, required String weekLabel, required String ownerId, required String ownerName, required String ownerEmail});`
 *    - `Either<Failure, UploadDraftEntity> validateRawFileCandidate({required String filePath, required String fileName, required int fileSizeBytes, required String courseId, required String courseCode, required String title, required String weekLabel, required String ownerId, required String ownerName, required String ownerEmail});`
 *    - `Future<Either<Failure, OcrPipelineResultEntity>> executeOcrAndLanguagePipeline({required UploadDraftEntity draft, String? simulatedOcrTextOverride});`
 *    - `Future<Either<Failure, NoteEntity>> publishVerifiedNote({required OcrPipelineResultEntity pipelineResult, required String finalReviewedOcrText});`
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Define `FilePickSource` enum and `NoteUploadRepository` interface with all 4 methods.
 * ============================================================================
 */
import '../../../../core/error/failures.dart';
import '../../../courses/domain/entities/note_entity.dart';
import '../entities/ocr_pipeline_result_entity.dart';
import '../entities/upload_draft_entity.dart';

enum FilePickSource { cameraImage, galleryImage, documentOrImageFile }

abstract class NoteUploadRepository {
  Future<Either<Failure, UploadDraftEntity?>> pickAndValidateNoteFile({
    required FilePickSource source,
    required String courseId,
    required String courseCode,
    required String title,
    required String weekLabel,
    required String ownerId,
    required String ownerName,
    required String ownerEmail,
  });

  Either<Failure, UploadDraftEntity> validateRawFileCandidate({
    required String filePath,
    required String fileName,
    required int fileSizeBytes,
    required String courseId,
    required String courseCode,
    required String title,
    required String weekLabel,
    required String ownerId,
    required String ownerName,
    required String ownerEmail,
  });

  Future<Either<Failure, OcrPipelineResultEntity>>
  executeOcrAndLanguagePipeline({
    required UploadDraftEntity draft,
    String? simulatedOcrTextOverride,
  });

  Future<Either<Failure, NoteEntity>> publishVerifiedNote({
    required OcrPipelineResultEntity pipelineResult,
    required String finalReviewedOcrText,
  });
}
