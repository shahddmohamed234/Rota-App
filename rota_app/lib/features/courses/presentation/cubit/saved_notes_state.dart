/*
 * ============================================================================
 * FILE: lib/features/courses/presentation/cubit/saved_notes_state.dart
 * OWNER: Developer 5 (State & Business Logic Lead)
 * PHASE: Phase 2 — Local Data Layer, Cubits, Feature Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Immutable `Equatable` state for `SavedNotesCubit` holding the student's
 * bookmarked `List<NoteEntity>` items and loading/error status.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `package:equatable/equatable.dart`
 * - `lib/features/courses/domain/entities/note_entity.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Constraint 2 & Rule 5: Reuses `NoteEntity` from `features/courses` inside
 *   an `Equatable` Cubit state.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Define `enum SavedNotesStatus { initial, loading, loaded, error }`.
 * 2. Create `class SavedNotesState extends Equatable`:
 *    - `final SavedNotesStatus status;`
 *    - `final List<NoteEntity> savedNotes;`
 *    - `final String? errorMessage;`
 * 3. Implement `const SavedNotesState({...})`, `factory SavedNotesState.initial()`, `copyWith`, and `props`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `SavedNotesStatus` and `SavedNotesState` extending `Equatable`.
 * ============================================================================
 */
