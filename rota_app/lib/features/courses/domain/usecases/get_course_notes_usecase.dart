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
 * - [ ] Implement `GetCourseNotesUseCase` with `call` and `getNoteById`.
 * ============================================================================
 */
