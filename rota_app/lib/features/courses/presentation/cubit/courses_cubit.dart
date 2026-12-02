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
 * - [x] Implement `CoursesCubit` with `loadCourses`, `updateSearchQuery`, `updateSortOption`, and `filterByDepartment`.
 * ============================================================================
 */

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/enums/course_sort_option.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/course_entity.dart';
import '../../domain/usecases/get_courses_usecase.dart';
import 'courses_state.dart';

/// Drives the university Courses Catalog screen with search, sort, and filter.
class CoursesCubit extends Cubit<CoursesState> {
  final GetCoursesUseCase getCoursesUseCase;

  /// Creates a [CoursesCubit] backed by [getCoursesUseCase].
  CoursesCubit({required this.getCoursesUseCase})
    : super(CoursesState.initial());

  /// Loads courses using the current search query, sort option, and department.
  Future<void> loadCourses() async {
    emit(
      state.copyWith(
        status: CoursesStatus.loading,
        clearErrorMessage: true,
      ),
    );

    final Either<Failure, List<CourseEntity>> result = await getCoursesUseCase(
      searchQuery: state.searchQuery.trim().isEmpty ? null : state.searchQuery,
      sortOption: state.sortOption,
    );

    result.fold(
      (Failure failure) => emit(
        state.copyWith(
          status: CoursesStatus.error,
          errorMessage: failure.message,
        ),
      ),
      (List<CourseEntity> courses) {
        final String? dept = state.selectedDepartment;
        final List<CourseEntity> filtered = (dept == null || dept.isEmpty)
            ? courses
            : courses
                  .where(
                    (CourseEntity c) =>
                        c.department.toLowerCase() == dept.toLowerCase(),
                  )
                  .toList();
        emit(
          state.copyWith(
            status: CoursesStatus.loaded,
            courses: filtered,
            clearErrorMessage: true,
          ),
        );
      },
    );
  }

  /// Updates the search query and reloads matching courses.
  Future<void> updateSearchQuery(String query) async {
    emit(state.copyWith(searchQuery: query));
    await loadCourses();
  }

  /// Updates the sort order and reloads courses.
  Future<void> updateSortOption(CourseSortOption option) async {
    emit(state.copyWith(sortOption: option));
    await loadCourses();
  }

  /// Filters courses by [department] (or clears the filter when `null`).
  Future<void> filterByDepartment(String? department) async {
    emit(
      state.copyWith(
        selectedDepartment: department,
        clearSelectedDepartment: department == null || department.isEmpty,
      ),
    );
    await loadCourses();
  }
}
