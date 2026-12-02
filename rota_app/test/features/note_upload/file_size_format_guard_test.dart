/*
 * ============================================================================
 * FILE: test/features/note_upload/file_size_format_guard_test.dart
 * OWNER: Developer 6 (Feature Screens & QA Lead)
 * PHASE: Phase 4 — QA & Business Rule Tests
 * ============================================================================
 *
 * PURPOSE:
 * Unit test suite verifying **Critical Business Rule 2 (Dual File Format &
 * Strict 20 MB Maximum Size Cap)** across `Validators`, `FilePickerService`,
 * and `PickNoteFileUseCase`.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `package:flutter_test/flutter_test.dart`
 * - `lib/core/config/app_config.dart`
 * - `lib/core/enums/note_file_type.dart`
 * - `lib/core/error/failures.dart`
 * - `lib/core/utils/validators.dart`
 * - `lib/features/note_upload/domain/usecases/pick_note_file_usecase.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 2 (Dual File Format & 20 MB Cap):
 *   - Accepts Handwritten Images (`.jpg`, `.jpeg`, `.png`) and PDF documents
 *     (`.pdf`) up to `20 * 1024 * 1024` bytes (20,971,520 bytes = 20.00 MB).
 *   - Rejects any file exceeding 20,971,520 bytes with `FileSizeExceededFailure`.
 *   - Rejects any unsupported format (`.docx`, `.txt`, `.pptx`, `.zip`, `.mp4`)
 *     with `UnsupportedFileFormatFailure`.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `void main()` with `group('Rule 2 — Dual File Format & 20 MB Cap Guard Tests', () { ... })`.
 * 2. Test Cases to Implement:
 *    - Test 1 (Valid Handwritten Images `.jpg`, `.jpeg`, `.png` Within 20 MB):
 *      Validates that `lecture_page1.jpg` (2.5 MB), `board_notes.jpeg` (4 MB),
 *      and `diagram.png` (8 MB) succeed (`Right(UploadDraftEntity)`) with
 *      `fileType == NoteFileType.handwrittenImage` and `requiresPdfRendering == false`.
 *    - Test 2 (Valid `.pdf` Document Up to Exact 20 MB Boundary):
 *      Validates that `comp301_week4.pdf` at exactly `20 * 1024 * 1024` bytes
 *      (20,971,520 bytes) succeeds with `fileType == NoteFileType.pdfDocument`
 *      and `requiresPdfRendering == true`.
 *    - Test 3 (Rejects File 1 Byte Over 20 MB Cap):
 *      Validates that `oversized_scan.pdf` at `(20 * 1024 * 1024) + 1` bytes
 *      (20,971,521 bytes) or 25 MB is rejected with `Left(FileSizeExceededFailure)`.
 *    - Test 4 (Rejects Zero-Byte or Negative-Byte File):
 *      Validates that `empty.pdf` at `0` bytes is rejected with `Left(FileSizeExceededFailure)`.
 *    - Test 5 (Rejects Unsupported File Extensions):
 *      Validates that `notes.docx`, `lecture.pptx`, `script.txt`, and
 *      `archive.zip` (even when under 20 MB) are rejected with
 *      `Left(UnsupportedFileFormatFailure)`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement all 5 boundary and format tests for Rule 2 (`<= 20 MB` and `jpg/jpeg/png/pdf`).
 * ============================================================================
 */

import 'package:flutter_test/flutter_test.dart';

import 'package:rota_app/core/config/app_config.dart';
import 'package:rota_app/core/enums/note_file_type.dart';
import 'package:rota_app/core/error/exceptions.dart';
import 'package:rota_app/core/services/file_picker_service.dart';
import 'package:rota_app/core/utils/validators.dart';

void main() {
  late FilePickerService service;

  const int mb = 1024 * 1024;
  const int maxBytes = 20 * mb;

  setUp(() {
    service = FilePickerService();
  });

  PickedNoteFile validateFile(String fileName, int size) {
    return service.validateAndBuildPickedFile(
      filePath: '/test/$fileName',
      fileName: fileName,
      fileSizeBytes: size,
    );
  }

  group('Rule 2 - Dual File Format & 20 MB Cap Guard Tests', () {
    test('Test 1: Accepts valid handwritten images within 20 MB', () {
      final files = <String, int>{
        'lecture_page1.jpg': (2.5 * mb).toInt(),
        'board_notes.jpeg': 4 * mb,
        'diagram.png': 8 * mb,
      };

      for (final file in files.entries) {
        expect(Validators.isFileSizeValid(file.value), isTrue);
        expect(Validators.isFileExtensionValid(file.key), isTrue);

        final result = validateFile(file.key, file.value);

        expect(result.fileType, NoteFileType.handwrittenImage);
        expect(result.fileType.requiresPdfRendering, isFalse);
        expect(result.fileSizeBytes, file.value);
        expect(result.fileName, file.key);
      }
    });

    test('Test 2: Accepts PDF at the exact 20 MB boundary', () {
      const fileName = 'comp301_week4.pdf';

      expect(AppConfig.maxUploadFileSizeBytes, maxBytes);
      expect(Validators.isFileSizeValid(maxBytes), isTrue);
      expect(Validators.isFileExtensionValid(fileName), isTrue);

      final result = validateFile(fileName, maxBytes);

      expect(result.fileType, NoteFileType.pdfDocument);
      expect(result.fileType.requiresPdfRendering, isTrue);
      expect(result.fileSizeBytes, 20971520);
      expect(result.fileSizeMB, 20.0);
    });

    test('Test 3: Rejects files exceeding the 20 MB cap', () {
      for (final size in <int>[maxBytes + 1, 25 * mb]) {
        expect(Validators.isFileSizeValid(size), isFalse);

        expect(
          () => validateFile('oversized_scan.pdf', size),
          throwsA(isA<FileSizeLimitExceededException>()),
        );
      }
    });

    test('Test 4: Rejects zero-byte and negative-byte files', () {
      for (final size in <int>[0, -1]) {
        expect(Validators.isFileSizeValid(size), isFalse);

        expect(
          () => validateFile('empty.pdf', size),
          throwsA(isA<FileSizeLimitExceededException>()),
        );
      }
    });

    test('Test 5: Rejects unsupported file extensions', () {
      final unsupportedFiles = <String>[
        'notes.docx',
        'lecture.pptx',
        'script.txt',
        'archive.zip',
        'video.mp4',
      ];

      for (final fileName in unsupportedFiles) {
        expect(Validators.isFileExtensionValid(fileName), isFalse);

        expect(
          () => validateFile(fileName, mb),
          throwsA(isA<UnsupportedFileFormatException>()),
        );
      }
    });
  });
}
