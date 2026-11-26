/*
 * ============================================================================
 * FILE: lib/features/courses/presentation/widgets/lecture_note_card.dart
 * OWNER: Developer 2 (UI/UX & Design Lead)
 * PHASE: Phase 2 — Local Data Layer, Cubits, Feature Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Reusable rounded card displaying a `NoteEntity` summary: week badge, file
 * type badge (`Handwritten Image` or `PDF`), file size in MB, `"EN Verified"`
 * badge, note title, OCR preview snippet, owner name, applied objection patch
 * count badge, save/bookmark toggle button, and quick "Report OCR Error" action.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/constants/app_colors.dart`
 * - `lib/core/constants/app_dimensions.dart`
 * - `lib/core/enums/note_file_type.dart`
 * - `lib/core/utils/date_time_helper.dart`
 * - `lib/features/courses/domain/entities/note_entity.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 2 (Dual File Format & 20 MB Cap): Shows whether the note originated
 *   from a Handwritten Image or PDF along with its size in MB.
 * - Rule 3 (English Filter Gate): Displays the green `"EN Verified"` pill.
 * - Rule 4 (Human-in-the-Loop OCR Objections): Shows how many OCR patches have
 *   been applied (`note.appliedObjectionPatchesCount`) and exposes an action to
 *   open the note in Split-View or submit an OCR objection.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class LectureNoteCard extends StatelessWidget`:
 *    - Properties:
 *      - `final NoteEntity note;`
 *      - `final bool isSaved;`
 *      - `final bool isCurrentUserOwner;`
 *      - `final VoidCallback onTap;`
 *      - `final VoidCallback onToggleSave;`
 *      - `final VoidCallback? onReportOcrIssue;`
 * 2. Layout:
 *    - Top metadata row: `note.weekLabel` Navy pill, `note.fileType.label` chip,
 *      green `"EN"` badge, and bookmark `IconButton(icon: Icon(isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded))`.
 *    - Title & OCR snippet: bold `note.title` + 2-line `Text(note.ocrText, maxLines: 2, overflow: TextOverflow.ellipsis)`.
 *    - Footer row: Owner name (`"By ${note.ownerName}"` + `" (You)"` badge if `isCurrentUserOwner`), date (`DateTimeHelper.formatShortDate(note.updatedAt)`), and `"${note.appliedObjectionPatchesCount} OCR Patches"` indicator if > 0.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `LectureNoteCard` rendering `NoteEntity` metadata, bookmark toggle, and owner badge.
 * ============================================================================
 */
