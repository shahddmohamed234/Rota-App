/*
 * ============================================================================
 * FILE: lib/features/note_upload/presentation/widgets/uploaded_note_summary_card.dart
 * OWNER: Developer 2 (UI/UX & Design Lead)
 * PHASE: Phase 2 — Local Data Layer, Cubits, Feature Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Displays a confirmation summary card of the newly published `NoteEntity` on
 * `UploadSuccessPage`, highlighting its course code, week label, file type,
 * file size, English verification badge, and searchable OCR character count.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/constants/app_colors.dart`
 * - `lib/core/constants/app_dimensions.dart`
 * - `lib/features/courses/domain/entities/note_entity.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rules 2, 3, 5: Confirms the published `NoteEntity` is persisted in Hive
 *   with verified English OCR text and ready for full-text search and peer
 *   review.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class UploadedNoteSummaryCard extends StatelessWidget`:
 *    - Property: `final NoteEntity note;`
 * 2. Layout:
 *    - Rounded white card with green `"Published & Indexed for Full-Text OCR Search"` header banner.
 *    - Key-value metadata rows: Course (`note.courseCode`), Title (`note.title`), Week (`note.weekLabel`), Source Format (`note.fileType.label`), File Size (`"${note.fileSizeMB.toStringAsFixed(2)} MB"`), Language Verdict (`"English (en) — Verified"`), and Owner (`note.ownerName`).
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `UploadedNoteSummaryCard` rendering all key `NoteEntity` confirmation details.
 * ============================================================================
 */
