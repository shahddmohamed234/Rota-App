/*
 * ============================================================================
 * FILE: lib/features/courses/presentation/pages/courses_catalog_page.dart
 * OWNER: Developer 6 (Feature Screens & QA Lead)
 * PHASE: Phase 3 — Screens & App Wiring
 * ============================================================================
 *
 * PURPOSE:
 * Main Tab 1 screen (`Courses`) displaying the searchable, sortable university
 * course catalog with quick access to `SavedNotesPage` and individual
 * `CourseDetailPage` routes.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/constants/app_colors.dart`
 * - `lib/core/constants/app_dimensions.dart`
 * - `lib/core/enums/course_sort_option.dart`
 * - `lib/core/router/route_names.dart`
 * - `lib/core/widgets/rota_wave_header.dart`
 * - `lib/core/widgets/state_views/empty_state_view.dart`
 * - `lib/core/widgets/state_views/error_state_view.dart`
 * - `lib/core/widgets/state_views/loading_state_view.dart`
 * - `lib/features/courses/presentation/cubit/courses_cubit.dart`
 * - `lib/features/courses/presentation/cubit/courses_state.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - UI Identity & Navigation Constraint: Serves as Tab 1 (`Courses`) inside
 *   `MainScaffoldShell`.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class CoursesCatalogPage extends StatefulWidget`:
 *    - In `initState()`, calls `context.read<CoursesCubit>().loadCourses()`.
 * 2. UI Sections:
 *    - `RotaWaveHeader` with title `'University Courses'`, subtitle `'Browse verified English lecture notes by course'`, and trailing `"Saved Notes"` bookmark button navigating to `RouteNames.savedNotesPath`.
 *    - Search & Sort Bar:
 *      - `TextField` calling `coursesCubit.updateSearchQuery(value)`.
 *      - `PopupMenuButton<CourseSortOption>` calling `coursesCubit.updateSortOption(option)`.
 *    - `BlocBuilder<CoursesCubit, CoursesState>`:
 *      - `loading` -> `LoadingStateView()`
 *      - `error` -> `ErrorStateView(message: state.errorMessage!, onRetry: coursesCubit.loadCourses)`
 *      - `loaded`: if `state.courses.isEmpty`, renders `EmptyStateView`; otherwise renders `ListView.separated` of rounded course cards showing `course.code`, `course.title`, `course.instructorName`, `"${course.notesCount} Notes"`, and `"${course.discussionsCount} Discussions"`.
 *      - Tapping a course card navigates to `/courses/detail/${course.id}`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `CoursesCatalogPage` with search bar, `CourseSortOption` menu, and course list.
 * - [ ] Wire navigation to `CourseDetailPage` and `SavedNotesPage`.
 * ============================================================================
 */
