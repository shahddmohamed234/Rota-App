/*
 * ============================================================================
 * FILE: lib/features/courses/domain/usecases/get_saved_notes_usecase.dart
 * OWNER: Developer 5 (State & Business Logic Lead)
 * PHASE: Phase 1 — Core Services, DTOs, Utils, Shared Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Retrieves the list of bookmarked/saved lecture notes (`List<NoteEntity>`) and
 * saved note IDs for the currently authenticated `.edu` student.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/error/failures.dart`
 * - `lib/features/courses/domain/entities/note_entity.dart`
 * - `lib/features/courses/domain/repositories/courses_repository.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 5 (Single Source of Truth): Resolves saved note IDs directly to the
 *   canonical `NoteEntity` objects stored in `notesBox`.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class GetSavedNotesUseCase`:
 *    - `final CoursesRepository repository;`
 *    - `const GetSavedNotesUseCase(this.repository);`
 *    - `Future<Either<Failure, List<NoteEntity>>> call({required String userId}) => repository.getSavedNotes(userId: userId);`
 *    - `Future<Either<Failure, List<String>>> getSavedIds({required String userId}) => repository.getSavedNoteIds(userId: userId);`
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `GetSavedNotesUseCase` with `call` and `getSavedIds`.
 * ============================================================================
 */
