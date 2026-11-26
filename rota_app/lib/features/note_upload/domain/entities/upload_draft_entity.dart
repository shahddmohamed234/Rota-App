/*
 * ============================================================================
 * FILE: lib/features/note_upload/domain/entities/upload_draft_entity.dart
 * OWNER: Developer 4 (Data Models & Domain Contracts Lead)
 * PHASE: Phase 0 — Foundation
 * ============================================================================
 *
 * PURPOSE:
 * Immutable Domain entity representing a student's in-progress lecture note
 * upload draft before and during the `pdfx` -> ML Kit OCR -> ML Kit Language
 * ID pipeline.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `package:equatable/equatable.dart`
 * - `lib/core/enums/note_file_type.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 2 (Dual File Format & 20 MB Cap): Holds validated file metadata
 *   (`filePath`, `fileName`, `extension`, `fileSizeBytes <= 20 MB`,
 *   `fileType` of `handwrittenImage` or `pdfDocument`) and course metadata
 *   (`courseId`, `courseCode`, `title`, `weekLabel`).
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class UploadDraftEntity extends Equatable`:
 *    - `final String draftId;`
 *    - `final String courseId;`
 *    - `final String courseCode;`
 *    - `final String title;`
 *    - `final String weekLabel;`
 *    - `final String ownerId;`
 *    - `final String ownerName;`
 *    - `final String ownerEmail;`
 *    - `final String filePath;`
 *    - `final String fileName;`
 *    - `final String extension;`
 *    - `final int fileSizeBytes;`
 *    - `final NoteFileType fileType;`
 * 2. Convenience getters:
 *    - `double get fileSizeMB => fileSizeBytes / (1024 * 1024);`
 *    - `bool get isPdf => fileType == NoteFileType.pdfDocument;`
 * 3. Implement `const UploadDraftEntity({...})`, `copyWith`, and `props`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Define `UploadDraftEntity` extending `Equatable` with all 13 fields.
 * - [ ] Add `fileSizeMB` and `isPdf` convenience getters.
 * ============================================================================
 */
