/*
 * ============================================================================
 * FILE: lib/features/courses/presentation/pages/note_detail_reader_page.dart
 * OWNER: Developer 6 (Feature Screens & QA Lead)
 * PHASE: Phase 3 — Screens & App Wiring
 * ============================================================================
 *
 * PURPOSE:
 * Full-featured lecture note reader screen wrapping `NoteSplitReaderView` so
 * students can read the original Handwritten Image / PDF alongside the
 * searchable English OCR text, bookmark the note, or launch `SubmitObjectionPage`
 * to report an OCR recognition error.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/constants/app_colors.dart`
 * - `lib/core/constants/app_dimensions.dart`
 * - `lib/core/router/route_names.dart`
 * - `lib/core/widgets/rota_primary_button.dart`
 * - `lib/core/widgets/state_views/error_state_view.dart`
 * - `lib/core/widgets/state_views/loading_state_view.dart`
 * - `lib/features/auth/presentation/cubit/auth_cubit.dart`
 * - `lib/features/courses/presentation/cubit/course_detail_cubit.dart`
 * - `lib/features/courses/presentation/cubit/course_detail_state.dart`
 * - `lib/features/courses/presentation/widgets/note_split_reader_view.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 2 & Rule 3: Displays the file format (`Handwritten Image` or `PDF`),
 *   size in MB, and `"English Verified"` badge.
 * - Rule 4 (Human-in-the-Loop OCR Objections):
 *   - Any student can tap `"Submit OCR Objection"` (passing any highlighted text
 *     snippet via `extra` or query parameter to `/objections/submit/${note.id}`).
 *   - Displays whether the current user is the **Note Owner** (`note.ownerId == currentUser.id`)
 *     and how many OCR patches have been approved on this note.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class NoteDetailReaderPage extends StatefulWidget`:
 *    - Property: `final String noteId;`
 *    - In `initState()`, calls `context.read<CourseDetailCubit>().loadNoteDetail(noteId: widget.noteId, currentUserId: currentUserId)`.
 * 2. UI Layout:
 *    - `AppBar`: displays `note.courseCode` + `note.weekLabel`, bookmark toggle `IconButton`, and `"Objections"` badge button.
 *    - Note Metadata Bar: displays `note.title`, `"Owner: ${note.ownerName}"` (with `"Note Owner (You)"` Turquoise badge if owned by current user), `note.fileType.label`, and `"${note.fileSizeMB.toStringAsFixed(2)} MB"`.
 *    - `Expanded(child: NoteSplitReaderView(note: note, onSubmitObjectionWithSnippet: (snippet) => context.push('/objections/submit/${note.id}', extra: snippet)))`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `NoteDetailReaderPage` loading `NoteEntity` via `CourseDetailCubit.loadNoteDetail`.
 * - [ ] Connect `NoteSplitReaderView` objection callback to `/objections/submit/:noteId`.
 * ============================================================================
 */
