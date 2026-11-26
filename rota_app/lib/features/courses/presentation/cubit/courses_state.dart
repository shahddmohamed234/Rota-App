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
 * - [ ] Define `CoursesStatus` and `CoursesState` extending `Equatable`.
 * ============================================================================
 */
