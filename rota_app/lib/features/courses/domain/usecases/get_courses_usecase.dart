/*
 * ============================================================================
 * FILE: lib/features/courses/domain/usecases/get_courses_usecase.dart
 * OWNER: Developer 5 (State & Business Logic Lead)
 * PHASE: Phase 1 — Core Services, DTOs, Utils, Shared Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Retrieves the catalog of university courses filtered by an optional search
 * query and ordered by `CourseSortOption`, or fetches a single `CourseEntity`
 * by ID.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/enums/course_sort_option.dart`
 * - `lib/core/error/failures.dart`
 * - `lib/features/courses/domain/entities/course_entity.dart`
 * - `lib/features/courses/domain/repositories/courses_repository.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 5 (Clean Layer Isolation): Domain use case mediating between
 *   `CoursesCubit` / `CourseDetailCubit` and `CoursesRepository`.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class GetCoursesUseCase`:
 *    - `final CoursesRepository repository;`
 *    - `const GetCoursesUseCase(this.repository);`
 *    - `Future<Either<Failure, List<CourseEntity>>> call({String? searchQuery, CourseSortOption sortOption = CourseSortOption.codeAscending}) => repository.getCourses(searchQuery: searchQuery, sortOption: sortOption);`
 *    - `Future<Either<Failure, CourseEntity>> getById(String courseId) => repository.getCourseById(courseId);`
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [x] Implement `GetCoursesUseCase` with `call(...)` and `getById(...)`.
 * ============================================================================
 */

import '../../../../core/enums/course_sort_option.dart';
import '../../../../core/error/failures.dart';
import '../entities/course_entity.dart';
import '../repositories/courses_repository.dart';

/// Retrieves the university course catalog and individual course details.
class GetCoursesUseCase {
  final CoursesRepository repository;

  /// Creates a [GetCoursesUseCase] backed by [repository].
  const GetCoursesUseCase(this.repository);

  /// Fetches courses filtered by optional [searchQuery] and ordered by [sortOption].
  Future<Either<Failure, List<CourseEntity>>> call({
    String? searchQuery,
    CourseSortOption sortOption = CourseSortOption.codeAscending,
  }) {
    return repository.getCourses(
      searchQuery: searchQuery?.trim(),
      sortOption: sortOption,
    );
  }

  /// Fetches a single [CourseEntity] by [courseId].
  Future<Either<Failure, CourseEntity>> getById(String courseId) {
    return repository.getCourseById(courseId);
  }
}
