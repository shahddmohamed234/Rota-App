/*
 * ============================================================================
 * FILE: lib/features/courses/domain/usecases/toggle_save_note_usecase.dart
 * OWNER: Developer 5 (State & Business Logic Lead)
 * PHASE: Phase 1 — Core Services, DTOs, Utils, Shared Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Toggles a lecture note's bookmarked/saved state for the current student in
 * local storage.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/error/failures.dart`
 * - `lib/features/courses/domain/repositories/courses_repository.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Constraint 1 & Rule 5: Persists per-student saved note bookmarks offline
 *   in `HiveBoxes.savedNotesBox`.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class ToggleSaveNoteUseCase`:
 *    - `final CoursesRepository repository;`
 *    - `const ToggleSaveNoteUseCase(this.repository);`
 *    - `Future<Either<Failure, bool>> call({required String userId, required String noteId}) => repository.toggleSaveNote(userId: userId, noteId: noteId);`
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `ToggleSaveNoteUseCase`.
 * ============================================================================
 */
