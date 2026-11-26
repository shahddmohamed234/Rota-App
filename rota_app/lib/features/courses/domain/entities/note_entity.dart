/*
 * ============================================================================
 * FILE: lib/features/courses/domain/entities/note_entity.dart
 * OWNER: Developer 4 (Data Models & Domain Contracts Lead)
 * PHASE: Phase 0 — Foundation
 * ============================================================================
 *
 * PURPOSE:
 * Defines the Single Source of Truth `NoteEntity` representing a published,
 * English-verified lecture note with its original file metadata, rendered image
 * paths for Split-View comparison, searchable `ocrText`, and `ownerId`.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `package:equatable/equatable.dart`
 * - `lib/core/enums/language_filter_status.dart`
 * - `lib/core/enums/note_file_type.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 2 (Dual File Format & 20 MB Cap): Tracks `fileType` (`handwrittenImage`
 *   or `pdfDocument`), `fileSizeBytes` (`<= 20 * 1024 * 1024`), `originalFilePath`,
 *   and `renderedImagePaths` (rasterized pages from `pdfx` or original image).
 * - Rule 3 (On-Device English Language Filter Gate): Tracks `detectedLanguageCode`
 *   (`'en'`), `languageConfidence`, and `languageStatus` (`LanguageFilterStatus.validEnglish`).
 * - Rule 4 (Human-in-the-Loop OCR Objections & Note Owner Approval): Tracks
 *   `ownerId` (only `currentUser.id == note.ownerId` can approve/reject objections),
 *   `ocrText` (automatically patched when an objection is approved), and
 *   `appliedObjectionPatchesCount`.
 * - Rule 5 (Single Source of Truth): `NoteEntity` lives ONLY in
 *   `lib/features/courses/domain/entities/note_entity.dart` and is imported by
 *   `home`, `courses`, `note_upload`, and `objections` — never duplicated.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class NoteEntity extends Equatable`:
 *    - `final String id;`
 *    - `final String courseId;`
 *    - `final String courseCode;`
 *    - `final String title;`
 *    - `final String weekLabel;` (e.g., `'Week 4'`)
 *    - `final String ownerId;` (links to `UserEntity.id` — enforces Rule 4 Note Owner check)
 *    - `final String ownerName;`
 *    - `final String ownerEmail;`
 *    - `final NoteFileType fileType;`
 *    - `final String originalFileName;`
 *    - `final String originalFilePath;`
 *    - `final List<String> renderedImagePaths;` (used by Split-View Reader & Comparator)
 *    - `final int fileSizeBytes;`
 *    - `final String ocrText;` (full searchable & patchable English OCR text)
 *    - `final String detectedLanguageCode;` (`'en'`)
 *    - `final double languageConfidence;`
 *    - `final LanguageFilterStatus languageStatus;`
 *    - `final int appliedObjectionPatchesCount;`
 *    - `final DateTime createdAt;`
 *    - `final DateTime updatedAt;`
 * 2. Convenience getters:
 *    - `bool isOwnedBy(String userId) => ownerId == userId;`
 *    - `double get fileSizeMB => fileSizeBytes / (1024 * 1024);`
 * 3. Implement `const NoteEntity({...})`, `NoteEntity copyWith({...})`, and `props`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Define `NoteEntity` extending `Equatable` with all 20 fields.
 * - [ ] Add `isOwnedBy(String userId)` helper for Rule 4 Note Owner authorization.
 * - [ ] Implement `copyWith` (crucial for updating `ocrText` and `appliedObjectionPatchesCount` when an objection is approved).
 * ============================================================================
 */
