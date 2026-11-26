/*
 * ============================================================================
 * FILE: lib/features/home/presentation/widgets/recent_note_tile.dart
 * OWNER: Developer 2 (UI/UX & Design Lead)
 * PHASE: Phase 2 — Local Data Layer, Cubits, Feature Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Compact rounded list tile displayed under "Recently Verified English Notes" on
 * `HomeDashboardPage` and inside `GlobalSearchResultsPage` showing the note's
 * course code, title, file type (`Image` / `PDF`), owner, and matched OCR snippet.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/constants/app_colors.dart`
 * - `lib/core/constants/app_dimensions.dart`
 * - `lib/core/utils/date_time_helper.dart`
 * - `lib/features/courses/domain/entities/note_entity.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rules 2, 3, 4, 5: Displays `NoteEntity` metadata, `"EN"` badge, file format
 *   icon, and optional highlighted OCR search match snippet.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class RecentNoteTile extends StatelessWidget`:
 *    - Properties:
 *      - `final NoteEntity note;`
 *      - `final String? matchedOcrSnippet;`
 *      - `final VoidCallback onTap;`
 * 2. Layout:
 *    - Leading rounded Navy/Turquoise square showing PDF or Image icon and `note.courseCode`.
 *    - Center column: `note.title`, `"${note.weekLabel} • By ${note.ownerName}"`, and 2-line OCR preview (`matchedOcrSnippet ?? note.ocrText`).
 *    - Trailing column: green `"EN"` badge and relative timestamp (`DateTimeHelper.formatRelativeTime(note.updatedAt)`).
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `RecentNoteTile` rendering `NoteEntity` and optional `matchedOcrSnippet`.
 * ============================================================================
 */
