/*
 * ============================================================================
 * FILE: lib/features/courses/presentation/cubit/courses_cubit.dart
 * OWNER: Developer 5 (State & Business Logic Lead)
 * PHASE: Phase 2 — Local Data Layer, Cubits, Feature Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Drives the Courses Catalog tab (`CoursesCatalogPage`), managing course
 * loading, live search filtering, department filtering, and `CourseSortOption`
 * ordering via `GetCoursesUseCase`.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `package:flutter_bloc/flutter_bloc.dart`
 * - `lib/core/enums/course_sort_option.dart`
 * - `lib/features/courses/domain/usecases/get_courses_usecase.dart`
 * - `lib/features/courses/presentation/cubit/courses_state.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Constraint 2 (Cubit Only): Exposes direct state mutation methods (`loadCourses`,
 *   `updateSearchQuery`, `updateSortOption`, `filterByDepartment`) with no BLoC events.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class CoursesCubit extends Cubit<CoursesState>`:
 *    - `final GetCoursesUseCase getCoursesUseCase;`
 *    - `CoursesCubit({required this.getCoursesUseCase}) : super(CoursesState.initial());`
 * 2. Methods to implement:
 *    - `Future<void> loadCourses() async`:
 *      - Emits `state.copyWith(status: CoursesStatus.loading)`.
 *      - Calls `getCoursesUseCase(searchQuery: state.searchQuery, sortOption: state.sortOption)`.
 *      - Filters by `state.selectedDepartment` if non-null, and emits `CoursesStatus.loaded` or `CoursesStatus.error`.
 *    - `Future<void> updateSearchQuery(String query) async`:
 *      - Emits `state.copyWith(searchQuery: query)` and invokes `loadCourses()`.
 *    - `Future<void> updateSortOption(CourseSortOption option) async`:
 *      - Emits `state.copyWith(sortOption: option)` and invokes `loadCourses()`.
 *    - `Future<void> filterByDepartment(String? department) async`:
 *      - Emits `state.copyWith(selectedDepartment: department)` and invokes `loadCourses()`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `CoursesCubit` with `loadCourses`, `updateSearchQuery`, `updateSortOption`, and `filterByDepartment`.
 * ============================================================================
 */
