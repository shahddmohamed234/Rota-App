/*
 * ============================================================================
 * FILE: lib/features/courses/domain/repositories/courses_repository.dart
 * OWNER: Developer 4 (Data Models & Domain Contracts Lead)
 * PHASE: Phase 0 — Foundation
 * ============================================================================
 *
 * PURPOSE:
 * Declares the abstract Domain repository contract for querying courses,
 * fetching lecture notes by course or ID, managing student saved/bookmarked
 * notes, and posting/reading course Q&A discussion posts.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/enums/course_sort_option.dart`
 * - `lib/core/error/failures.dart`
 * - `lib/features/courses/domain/entities/course_entity.dart`
 * - `lib/features/courses/domain/entities/discussion_post_entity.dart`
 * - `lib/features/courses/domain/entities/note_entity.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Constraint 1 & Rule 5 (Clean Repository Abstraction): Pure Domain contract
 *   returning `Either<Failure, T>`, completely independent of Hive.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `abstract class CoursesRepository`:
 *    - `Future<Either<Failure, List<CourseEntity>>> getCourses({String? searchQuery, CourseSortOption sortOption = CourseSortOption.codeAscending});`
 *    - `Future<Either<Failure, CourseEntity>> getCourseById(String courseId);`
 *    - `Future<Either<Failure, List<NoteEntity>>> getNotesByCourseId(String courseId, {String? searchQuery});`
 *    - `Future<Either<Failure, NoteEntity>> getNoteById(String noteId);`
 *    - `Future<Either<Failure, List<NoteEntity>>> getSavedNotes({required String userId});`
 *    - `Future<Either<Failure, List<String>>> getSavedNoteIds({required String userId});`
 *    - `Future<Either<Failure, bool>> toggleSaveNote({required String userId, required String noteId});` (returns `true` if now saved, `false` if unsaved)
 *    - `Future<Either<Failure, List<DiscussionPostEntity>>> getCourseDiscussions(String courseId);`
 *    - `Future<Either<Failure, DiscussionPostEntity>> addCourseDiscussionPost({required String courseId, required String authorId, required String authorName, required String authorEmail, required String content});`
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Declare `CoursesRepository` interface with all 9 methods returning `Either<Failure, T>`.
 * ============================================================================
 */
import '../../../../core/enums/course_sort_option.dart';
import '../../../../core/error/failures.dart';
import '../entities/course_entity.dart';
import '../entities/discussion_post_entity.dart';
import '../entities/note_entity.dart';

abstract class CoursesRepository {
  Future<Either<Failure, List<CourseEntity>>> getCourses({
    String? searchQuery,
    CourseSortOption sortOption = CourseSortOption.codeAscending,
  });

  Future<Either<Failure, CourseEntity>> getCourseById(String courseId);

  Future<Either<Failure, List<NoteEntity>>> getNotesByCourseId(
    String courseId, {
    String? searchQuery,
  });

  Future<Either<Failure, NoteEntity>> getNoteById(String noteId);

  Future<Either<Failure, List<NoteEntity>>> getSavedNotes({
    required String userId,
  });

  Future<Either<Failure, List<String>>> getSavedNoteIds({
    required String userId,
  });

  Future<Either<Failure, bool>> toggleSaveNote({
    required String userId,
    required String noteId,
  });

  Future<Either<Failure, List<DiscussionPostEntity>>> getCourseDiscussions(
    String courseId,
  );

  Future<Either<Failure, DiscussionPostEntity>> addCourseDiscussionPost({
    required String courseId,
    required String authorId,
    required String authorName,
    required String authorEmail,
    required String content,
  });

  Future<Either<Failure, CourseEntity>> addCourse({
    required String code,
    required String title,
    required String department,
    required String instructorName,
    required int semester,
    String summaryDescription = '',
  });
}
