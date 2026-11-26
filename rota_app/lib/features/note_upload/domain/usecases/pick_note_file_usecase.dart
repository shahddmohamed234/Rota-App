/*
 * ============================================================================
 * FILE: lib/features/note_upload/domain/usecases/pick_note_file_usecase.dart
 * OWNER: Developer 5 (State & Business Logic Lead)
 * PHASE: Phase 1 — Core Services, DTOs, Utils, Shared Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Domain use case that picks or validates a student's lecture note file
 * (Handwritten Image `.jpg`/`.jpeg`/`.png` or `.pdf`) and enforces the strict
 * 20 MB maximum file size cap and format whitelist before starting OCR.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/config/app_config.dart`
 * - `lib/core/enums/note_file_type.dart`
 * - `lib/core/error/failures.dart`
 * - `lib/features/note_upload/domain/entities/upload_draft_entity.dart`
 * - `lib/features/note_upload/domain/repositories/note_upload_repository.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 2 (Dual File Format & 20 MB Cap):
 *   - Rejects files with `fileSizeBytes <= 0` or `fileSizeBytes > 20 * 1024 * 1024`
 *     (20,971,520 bytes) by returning `Left(FileSizeExceededFailure(...))`.
 *   - Rejects files whose extension is not in `['jpg', 'jpeg', 'png', 'pdf']`
 *     by returning `Left(UnsupportedFileFormatFailure(...))`.
 *   - Directly tested in `test/features/note_upload/file_size_format_guard_test.dart`.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class PickNoteFileUseCase`:
 *    - `final NoteUploadRepository repository;`
 *    - `const PickNoteFileUseCase(this.repository);`
 * 2. Method `Future<Either<Failure, UploadDraftEntity?>> pickFromDevice({...})`:
 *    - Validates `courseId`, `title`, and `weekLabel` are non-empty.
 *    - Delegates to `repository.pickAndValidateNoteFile(...)`.
 * 3. Method `Either<Failure, UploadDraftEntity> validateCandidate({required String filePath, required String fileName, required int fileSizeBytes, required String courseId, required String courseCode, required String title, required String weekLabel, required String ownerId, required String ownerName, required String ownerEmail})`:
 *    - Extracts lowercase extension from `fileName`.
 *    - Checks `NoteFileType.fromExtension(ext)`; if `null`, returns `Left(UnsupportedFileFormatFailure('Unsupported format ".$ext". Allowed: JPG, JPEG, PNG, PDF.'))`.
 *    - Checks `if (fileSizeBytes <= 0 || fileSizeBytes > AppConfig.maxUploadFileSizeBytes)` -> returns `Left(FileSizeExceededFailure('File size exceeds the maximum allowed 20 MB limit.'))`.
 *    - Delegates to `repository.validateRawFileCandidate(...)`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `PickNoteFileUseCase` with `pickFromDevice` and `validateCandidate`.
 * - [ ] Ensure 20 MB boundary (`20 * 1024 * 1024` bytes) and format checks work deterministically in unit tests.
 * ============================================================================
 */
