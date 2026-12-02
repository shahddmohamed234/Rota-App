/*
 * ============================================================================
 * FILE: lib/features/courses/presentation/cubit/courses_state.dart
 * OWNER: Developer 5 (State & Business Logic Lead)
 * PHASE: Phase 2 — Local Data Layer, Cubits, Feature Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Immutable `Equatable` state for `CoursesCubit` managing the university course
 * catalog list, active search filter query, selected department chip, and
 * `CourseSortOption`.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `package:equatable/equatable.dart`
 * - `lib/core/enums/course_sort_option.dart`
 * - `lib/features/courses/domain/entities/course_entity.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Constraint 2 (Cubit Only + Equatable): Value-comparable state without BLoC events.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Define `enum CoursesStatus { initial, loading, loaded, error }`.
 * 2. Create `class CoursesState extends Equatable`:
 *    - `final CoursesStatus status;`
 *    - `final List<CourseEntity> courses;`
 *    - `final String searchQuery;`
 *    - `final CourseSortOption sortOption;`
 *    - `final String? selectedDepartment;`
 *    - `final String? errorMessage;`
 * 3. Implement `const CoursesState({...})`, `factory CoursesState.initial()`, `copyWith`, and `props`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [x] Define `CoursesStatus` and `CoursesState` extending `Equatable`.
 * ============================================================================
 */

import 'package:equatable/equatable.dart';

import '../../../../core/enums/course_sort_option.dart';
import '../../domain/entities/course_entity.dart';

/// Lifecycle states for the university Courses Catalog screen.
enum CoursesStatus { initial, loading, loaded, error }

/// Immutable state managed by [CoursesCubit].
class CoursesState extends Equatable {
  final CoursesStatus status;
  final List<CourseEntity> courses;
  final String searchQuery;
  final CourseSortOption sortOption;
  final String? selectedDepartment;
  final String? errorMessage;

  /// Creates a [CoursesState].
  const CoursesState({
    this.status = CoursesStatus.initial,
    this.courses = const <CourseEntity>[],
    this.searchQuery = '',
    this.sortOption = CourseSortOption.codeAscending,
    this.selectedDepartment,
    this.errorMessage,
  });

  /// Creates the initial [CoursesState].
  factory CoursesState.initial() => const CoursesState();

  /// Returns a copy of this state with the provided fields updated.
  CoursesState copyWith({
    CoursesStatus? status,
    List<CourseEntity>? courses,
    String? searchQuery,
    CourseSortOption? sortOption,
    String? selectedDepartment,
    bool clearSelectedDepartment = false,
    String? errorMessage,
    bool clearErrorMessage = false,
  }) {
    return CoursesState(
      status: status ?? this.status,
      courses: courses ?? this.courses,
      searchQuery: searchQuery ?? this.searchQuery,
      sortOption: sortOption ?? this.sortOption,
      selectedDepartment: clearSelectedDepartment
          ? null
          : (selectedDepartment ?? this.selectedDepartment),
      errorMessage: clearErrorMessage
          ? null
          : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => <Object?>[
    status,
    courses,
    searchQuery,
    sortOption,
    selectedDepartment,
    errorMessage,
  ];
}
