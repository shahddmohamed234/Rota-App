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
 * - [x] Implement `SavedNotesStatus` and `SavedNotesState` extending `Equatable`.
 * ============================================================================
 */

import 'package:equatable/equatable.dart';

import '../../domain/entities/note_entity.dart';

/// Lifecycle states for the Saved Notes screen.
enum SavedNotesStatus { initial, loading, loaded, error }

/// Immutable state managed by [SavedNotesCubit].
class SavedNotesState extends Equatable {
  final SavedNotesStatus status;
  final List<NoteEntity> savedNotes;
  final String? errorMessage;

  /// Creates a [SavedNotesState].
  const SavedNotesState({
    this.status = SavedNotesStatus.initial,
    this.savedNotes = const <NoteEntity>[],
    this.errorMessage,
  });

  /// Creates the initial [SavedNotesState].
  factory SavedNotesState.initial() => const SavedNotesState();

  /// Returns a copy of this state with the provided fields updated.
  SavedNotesState copyWith({
    SavedNotesStatus? status,
    List<NoteEntity>? savedNotes,
    String? errorMessage,
    bool clearErrorMessage = false,
  }) {
    return SavedNotesState(
      status: status ?? this.status,
      savedNotes: savedNotes ?? this.savedNotes,
      errorMessage: clearErrorMessage
          ? null
          : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => <Object?>[status, savedNotes, errorMessage];
}
