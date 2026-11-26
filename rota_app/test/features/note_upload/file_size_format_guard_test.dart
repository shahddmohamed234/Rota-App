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
