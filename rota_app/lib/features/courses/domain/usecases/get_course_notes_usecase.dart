/*
 * ============================================================================
 * FILE: lib/features/courses/domain/usecases/get_course_notes_usecase.dart
 * OWNER: Developer 5 (State & Business Logic Lead)
 * PHASE: Phase 1 — Core Services, DTOs, Utils, Shared Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Fetches all verified English lecture notes (`List<NoteEntity>`) belonging to
 * a specific course, or fetches a single `NoteEntity` by `noteId` for the
 * Split-View Note Detail Reader.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/error/failures.dart`
 * - `lib/features/courses/domain/entities/note_entity.dart`
 * - `lib/features/courses/domain/repositories/courses_repository.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 4 & Rule 5: Returns the up-to-date `NoteEntity` (including any
 *   owner-approved OCR objection patches persisted in Hive).
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class GetCourseNotesUseCase`:
 *    - `final CoursesRepository repository;`
 *    - `const GetCourseNotesUseCase(this.repository);`
 *    - `Future<Either<Failure, List<NoteEntity>>> call(String courseId, {String? searchQuery}) => repository.getNotesByCourseId(courseId, searchQuery: searchQuery);`
 *    - `Future<Either<Failure, NoteEntity>> getNoteById(String noteId) => repository.getNoteById(noteId);`
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [x] Implement `GetCourseNotesUseCase` with `call` and `getNoteById`.
 * ============================================================================
 */

import '../../../../core/error/failures.dart';
import '../entities/note_entity.dart';
import '../repositories/courses_repository.dart';

/// Retrieves verified English lecture notes for a course or a single note.
class GetCourseNotesUseCase {
  final CoursesRepository repository;

  /// Creates a [GetCourseNotesUseCase] backed by [repository].
  const GetCourseNotesUseCase(this.repository);

  /// Fetches all verified notes in [courseId] matching optional [searchQuery].
  Future<Either<Failure, List<NoteEntity>>> call(
    String courseId, {
    String? searchQuery,
  }) {
    return repository.getNotesByCourseId(
      courseId,
      searchQuery: searchQuery?.trim(),
    );
  }

  /// Fetches the latest [NoteEntity] by [noteId], including any OCR patches.
  Future<Either<Failure, NoteEntity>> getNoteById(String noteId) {
    return repository.getNoteById(noteId);
  }
}
