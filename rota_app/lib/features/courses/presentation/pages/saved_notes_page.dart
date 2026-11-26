/*
 * ============================================================================
 * FILE: lib/features/courses/presentation/pages/saved_notes_page.dart
 * OWNER: Developer 6 (Feature Screens & QA Lead)
 * PHASE: Phase 3 — Screens & App Wiring
 * ============================================================================
 *
 * PURPOSE:
 * Displays all bookmarked/saved lecture notes (`List<NoteEntity>`) for the
 * currently authenticated student so they can quickly reopen notes for offline
 * exam study or remove bookmarks.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/constants/app_colors.dart`
 * - `lib/core/constants/app_dimensions.dart`
 * - `lib/core/widgets/rota_wave_header.dart`
 * - `lib/core/widgets/state_views/empty_state_view.dart`
 * - `lib/core/widgets/state_views/error_state_view.dart`
 * - `lib/core/widgets/state_views/loading_state_view.dart`
 * - `lib/features/auth/presentation/cubit/auth_cubit.dart`
 * - `lib/features/courses/presentation/cubit/saved_notes_cubit.dart`
 * - `lib/features/courses/presentation/cubit/saved_notes_state.dart`
 * - `lib/features/courses/presentation/widgets/lecture_note_card.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Constraint 1 & Rule 5: Reads per-user saved `NoteEntity` records from
 *   `SavedNotesCubit` (automatically reflecting any Student A <-> Student B
 *   Demo Account Switch).
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class SavedNotesPage extends StatefulWidget`:
 *    - In `initState()`, reads `currentUser.id` from `AuthCubit` and calls
 *      `context.read<SavedNotesCubit>().loadSavedNotes(userId: currentUser.id)`.
 * 2. UI Layout:
 *    - `RotaWaveHeader(title: 'Saved Lecture Notes', subtitle: 'Your offline bookmarked study library', showBackButton: true)`
 *    - `BlocBuilder<SavedNotesCubit, SavedNotesState>`:
 *      - Renders `LoadingStateView`, `ErrorStateView`, `EmptyStateView(icon: Icons.bookmarks_outlined, title: 'No Saved Notes Yet', message: 'Tap the bookmark icon on any lecture note to save it for quick offline study.')`, or `ListView.separated` of `LectureNoteCard` items.
 *      - Tapping a card navigates to `/courses/note/${note.id}`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `SavedNotesPage` using `SavedNotesCubit` and `LectureNoteCard`.
 * ============================================================================
 */
