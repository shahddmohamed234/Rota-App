/*
 * ============================================================================
 * FILE: lib/features/home/presentation/pages/global_search_results_page.dart
 * OWNER: Developer 6 (Feature Screens & QA Lead)
 * PHASE: Phase 3 — Screens & App Wiring
 * ============================================================================
 *
 * PURPOSE:
 * Dedicated full-text library search page where students type any academic
 * keyword or phrase to search simultaneously across course codes, note titles,
 * and the full extracted/patched English OCR text (`note.ocrText`) stored in Hive.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/constants/app_colors.dart`
 * - `lib/core/constants/app_dimensions.dart`
 * - `lib/core/widgets/rota_wave_header.dart`
 * - `lib/core/widgets/state_views/empty_state_view.dart`
 * - `lib/core/widgets/state_views/loading_state_view.dart`
 * - `lib/features/home/presentation/cubit/home_cubit.dart`
 * - `lib/features/home/presentation/cubit/home_state.dart`
 * - `lib/features/home/presentation/widgets/recent_note_tile.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 3 & Rule 4: Searches over the live English `note.ocrText` in Hive so
 *   that any OCR text patched via Note Owner objection approval is immediately
 *   discoverable via full-text search.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class GlobalSearchResultsPage extends StatefulWidget`:
 *    - Optional `final String? initialQuery;`
 *    - `_searchController = TextEditingController()`
 * 2. UI Structure:
 *    - `RotaWaveHeader` with back button and autofocused search `TextField`
 *      calling `context.read<HomeCubit>().executeFullTextSearch(value)`.
 *    - `BlocBuilder<HomeCubit, HomeState>`:
 *      - If `searchQuery.trim().isEmpty`, shows prompt card (`"Search inside handwritten & PDF OCR lecture notes"`).
 *      - If `status == HomeStatus.searching`, shows `LoadingStateView`.
 *      - If `searchResult != null && searchResult!.isEmpty`, shows `EmptyStateView(title: 'No Matching Notes or Courses', message: 'No OCR text or course matched "${state.searchQuery}".')`.
 *      - Otherwise renders:
 *        - `"Matched Courses (${result.matchedCourses.length})"` section.
 *        - `"Matched inside Note Titles & OCR Text (${result.matchedNotes.length})"` section using `RecentNoteTile(note: item.note, matchedOcrSnippet: item.matchedSnippetPreview, onTap: () => context.push('/courses/note/${item.note.id}'))`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `GlobalSearchResultsPage` wired to `HomeCubit.executeFullTextSearch`.
 * - [ ] Display matched context snippets from `NoteOcrMatchItem.matchedSnippetPreview`.
 * ============================================================================
 */
