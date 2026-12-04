/*
 * ============================================================================
 * FILE: lib/features/courses/presentation/cubit/saved_notes_cubit.dart
 * OWNER: Developer 5 (State & Business Logic Lead)
 * PHASE: Phase 2 — Local Data Layer, Cubits, Feature Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Manages loading and unbookmarking of a student's saved lecture notes on
 * `SavedNotesPage`.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `package:flutter_bloc/flutter_bloc.dart`
 * - `lib/features/courses/domain/usecases/get_saved_notes_usecase.dart`
 * - `lib/features/courses/domain/usecases/toggle_save_note_usecase.dart`
 * - `lib/features/courses/presentation/cubit/saved_notes_state.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Constraint 2 (Cubit Only): Exposes `loadSavedNotes` and `removeSavedNote`
 *   methods directly.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class SavedNotesCubit extends Cubit<SavedNotesState>`:
 *    - `final GetSavedNotesUseCase getSavedNotesUseCase;`
 *    - `final ToggleSaveNoteUseCase toggleSaveNoteUseCase;`
 * 2. Methods to implement:
 *    - `Future<void> loadSavedNotes({required String userId}) async`:
 *      - Emits `SavedNotesStatus.loading`, calls `getSavedNotesUseCase(userId: userId)`, and emits `loaded` or `error`.
 *    - `Future<void> toggleSave({required String userId, required String noteId}) async`:
 *      - Calls `toggleSaveNoteUseCase(userId: userId, noteId: noteId)` and refreshes `loadSavedNotes(userId: userId)`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [x] Implement `SavedNotesCubit` with `loadSavedNotes` and `toggleSave`.
 * ============================================================================
 */

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/note_entity.dart';
import '../../domain/usecases/get_saved_notes_usecase.dart';
import '../../domain/usecases/toggle_save_note_usecase.dart';
import 'saved_notes_state.dart';

/// Manages loading and unbookmarking of saved lecture notes on `SavedNotesPage`.
class SavedNotesCubit extends Cubit<SavedNotesState> {
  final GetSavedNotesUseCase getSavedNotesUseCase;
  final ToggleSaveNoteUseCase toggleSaveNoteUseCase;

  int _loadRequestToken = 0;
  String? _activeUserId;

  /// Creates a [SavedNotesCubit] with its required Domain use cases.
  SavedNotesCubit({
    required this.getSavedNotesUseCase,
    required this.toggleSaveNoteUseCase,
  }) : super(SavedNotesState.initial());

  /// Loads all bookmarked lecture notes for [userId].
  ///
  /// Ignores stale responses from a previously active student.
  Future<void> loadSavedNotes({required String userId}) async {
    _activeUserId = userId;
    final int requestToken = ++_loadRequestToken;

    emit(
      state.copyWith(
        status: SavedNotesStatus.loading,
        clearErrorMessage: true,
      ),
    );

    final Either<Failure, List<NoteEntity>> result = await getSavedNotesUseCase(
      userId: userId,
    );
    if (requestToken != _loadRequestToken || _activeUserId != userId) {
      return;
    }

    result.fold(
      (Failure failure) => emit(
        state.copyWith(
          status: SavedNotesStatus.error,
          errorMessage: failure.message,
        ),
      ),
      (List<NoteEntity> notes) => emit(
        state.copyWith(
          status: SavedNotesStatus.loaded,
          savedNotes: notes,
          clearErrorMessage: true,
        ),
      ),
    );
  }

  /// Toggles bookmark state for [noteId] under [userId] and refreshes the list.
  Future<void> toggleSave({
    required String userId,
    required String noteId,
  }) async {
    final Either<Failure, bool> result = await toggleSaveNoteUseCase(
      userId: userId,
      noteId: noteId,
    );
    if (_activeUserId != null && _activeUserId != userId) {
      return;
    }

    await result.fold(
      (Failure failure) async {
        emit(
          state.copyWith(
            status: SavedNotesStatus.error,
            errorMessage: failure.message,
          ),
        );
      },
      (_) => loadSavedNotes(userId: userId),
    );
  }
}
