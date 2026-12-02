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
 * - [x] Implement `PickNoteFileUseCase` with `pickFromDevice` and `validateCandidate`.
 * - [x] Ensure 20 MB boundary (`20 * 1024 * 1024` bytes) and format checks work deterministically in unit tests.
 * ============================================================================
 */

import '../../../../core/config/app_config.dart';
import '../../../../core/enums/note_file_type.dart';
import '../../../../core/error/failures.dart';
import '../entities/upload_draft_entity.dart';
import '../repositories/note_upload_repository.dart';

/// Picks and validates a handwritten image (JPG/PNG) or PDF file under 20 MB.
class PickNoteFileUseCase {
  final NoteUploadRepository repository;

  /// Creates a [PickNoteFileUseCase] backed by [repository].
  const PickNoteFileUseCase(this.repository);

  /// Acquires a file from [source] on the device and validates metadata, format,
  /// and the 20 MB size cap.
  Future<Either<Failure, UploadDraftEntity?>> pickFromDevice({
    required FilePickSource source,
    required String courseId,
    required String courseCode,
    required String title,
    required String weekLabel,
    required String ownerId,
    required String ownerName,
    required String ownerEmail,
  }) async {
    if (courseId.trim().isEmpty) {
      return const Left<Failure, UploadDraftEntity?>(
        ValidationFailure('Please select a course before picking a file.'),
      );
    }
    if (title.trim().isEmpty) {
      return const Left<Failure, UploadDraftEntity?>(
        ValidationFailure('Please enter a lecture note title.'),
      );
    }
    if (weekLabel.trim().isEmpty) {
      return const Left<Failure, UploadDraftEntity?>(
        ValidationFailure('Please specify the lecture week label.'),
      );
    }

    return repository.pickAndValidateNoteFile(
      source: source,
      courseId: courseId.trim(),
      courseCode: courseCode.trim(),
      title: title.trim(),
      weekLabel: weekLabel.trim(),
      ownerId: ownerId,
      ownerName: ownerName,
      ownerEmail: ownerEmail,
    );
  }

  /// Validates a raw file candidate against Rule 2 format and 20 MB limits.
  Either<Failure, UploadDraftEntity> validateCandidate({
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
  }) {
    final String ext = _extractExtension(fileName);
    if (ext.isEmpty || NoteFileType.fromExtension(ext) == null) {
      return Left<Failure, UploadDraftEntity>(
        UnsupportedFileFormatFailure(
          'Unsupported format ".$ext". Allowed: JPG, JPEG, PNG, PDF.',
        ),
      );
    }

    if (fileSizeBytes <= 0 ||
        fileSizeBytes > AppConfig.maxUploadFileSizeBytes) {
      return const Left<Failure, UploadDraftEntity>(
        FileSizeExceededFailure(
          'File size exceeds the maximum allowed 20 MB limit.',
        ),
      );
    }

    return repository.validateRawFileCandidate(
      filePath: filePath,
      fileName: fileName,
      fileSizeBytes: fileSizeBytes,
      courseId: courseId.trim(),
      courseCode: courseCode.trim(),
      title: title.trim(),
      weekLabel: weekLabel.trim(),
      ownerId: ownerId,
      ownerName: ownerName,
      ownerEmail: ownerEmail,
    );
  }

  String _extractExtension(String fileName) {
    final int dotIndex = fileName.lastIndexOf('.');
    if (dotIndex == -1 || dotIndex == fileName.length - 1) {
      return '';
    }
    return fileName.substring(dotIndex + 1).trim().toLowerCase();
  }
}
