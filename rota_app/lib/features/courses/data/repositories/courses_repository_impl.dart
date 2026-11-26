/*
 * ============================================================================
 * FILE: lib/features/courses/data/repositories/courses_repository_impl.dart
 * OWNER: Developer 3 (Local Persistence & On-Device ML/OCR Lead)
 * PHASE: Phase 2 — Local Data Layer, Cubits, Feature Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Concrete implementation of `CoursesRepository` wrapping
 * `CoursesLocalDataSource` and translating exceptions into `Either<Failure, T>`.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/enums/course_sort_option.dart`
 * - `lib/core/error/exceptions.dart`
 * - `lib/core/error/failures.dart`
 * - `lib/features/courses/data/datasources/courses_local_datasource.dart`
 * - `lib/features/courses/domain/entities/course_entity.dart`
 * - `lib/features/courses/domain/entities/discussion_post_entity.dart`
 * - `lib/features/courses/domain/entities/note_entity.dart`
 * - `lib/features/courses/domain/repositories/courses_repository.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 5 (Clean Layer Isolation): Converts `CourseModel`, `NoteModel`, and
 *   `DiscussionPostModel` to their Domain entities before returning `Right(...)`.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class CoursesRepositoryImpl implements CoursesRepository`:
 *    - `final CoursesLocalDataSource localDataSource;`
 *    - `const CoursesRepositoryImpl({required this.localDataSource});`
 * 2. Implement all 9 `CoursesRepository` methods catching `LocalCacheException`
 *    and returning `Left(LocalStorageFailure(e.message))`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement all 9 methods of `CoursesRepository` in `CoursesRepositoryImpl`.
 * ============================================================================
 */
