/*
 * ============================================================================
 * FILE: lib/core/services/file_picker_service.dart
 * OWNER: Developer 3 (Local Persistence & On-Device ML/OCR Lead)
 * PHASE: Phase 1 — Core Services, DTOs, Utils, Shared Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Wraps `image_picker` (Camera / Photo Gallery for handwritten `.jpg`, `.jpeg`,
 * `.png` notes) and `file_picker` (Device storage for `.pdf` and image files)
 * while enforcing the strict 20 MB file size cap and format whitelist at the
 * entry boundary.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/config/app_config.dart`
 * - `lib/core/enums/note_file_type.dart`
 * - `lib/core/error/exceptions.dart`
 * - `lib/core/utils/validators.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 2 (Dual File Format & 20 MB Cap): Every selected camera photo, gallery
 *   image, or PDF document is immediately inspected for byte length and file
 *   extension. Files exceeding `20 * 1024 * 1024` bytes (20 MB) throw
 *   `FileSizeLimitExceededException`; unsupported extensions throw
 *   `UnsupportedFileFormatException`.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Define value class `class PickedNoteFile`:
 *    - `final String filePath;`
 *    - `final String fileName;`
 *    - `final String extension;`
 *    - `final int fileSizeBytes;`
 *    - `final NoteFileType fileType;`
 *    - `double get fileSizeMB => fileSizeBytes / (1024 * 1024);`
 * 2. Create `class FilePickerService`:
 *    - Method `Future<PickedNoteFile?> pickImageFromCamera()`:
 *      - Uses `ImagePicker().pickImage(source: ImageSource.camera, imageQuality: 92)`.
 *      - Returns `null` if user cancels.
 *      - Validates extension and byte length via `validateAndBuildPickedFile(...)`.
 *    - Method `Future<PickedNoteFile?> pickImageFromGallery()`:
 *      - Uses `ImagePicker().pickImage(source: ImageSource.gallery)`.
 *      - Validates extension and byte length via `validateAndBuildPickedFile(...)`.
 *    - Method `Future<PickedNoteFile?> pickDocumentOrImageFile()`:
 *      - Uses `FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: AppConfig.allAllowedExtensions)`.
 *      - Validates extension and byte length via `validateAndBuildPickedFile(...)`.
 *    - Method `PickedNoteFile validateAndBuildPickedFile({required String filePath, required String fileName, required int fileSizeBytes})`:
 *      - Extracts lowercase extension.
 *      - Calls `NoteFileType.fromExtension(ext)`; if `null`, throws `UnsupportedFileFormatException`.
 *      - Checks `if (fileSizeBytes <= 0 || fileSizeBytes > AppConfig.maxUploadFileSizeBytes)` -> throws `FileSizeLimitExceededException(actualBytes: fileSizeBytes)`.
 *      - Returns constructed `PickedNoteFile`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Define `PickedNoteFile` data carrier class.
 * - [ ] Implement `pickImageFromCamera`, `pickImageFromGallery`, and `pickDocumentOrImageFile`.
 * - [ ] Implement `validateAndBuildPickedFile` enforcing Rule 2 (<= 20 MB & JPG/JPEG/PNG/PDF only).
 * ============================================================================
 */
