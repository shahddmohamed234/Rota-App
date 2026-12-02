/*
 * ============================================================================
 * FILE: lib/features/objections/presentation/cubit/objections_state.dart
 * OWNER: Developer 5 (State & Business Logic Lead)
 * PHASE: Phase 2 — Local Data Layer, Cubits, Feature Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Immutable `Equatable` state for `ObjectionsCubit` managing the list of
 * `ObjectionEntity` items, status tab filters (`All`, `In Review`, `Resolved`,
 * `Rejected`), ownership filters (`All`, `On My Notes (Owner)`, `Submitted By Me`),
 * the currently inspected `selectedObjection` and its target `targetNote`, and
 * submission/approval outcomes.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `package:equatable/equatable.dart`
 * - `lib/core/enums/objection_status.dart`
 * - `lib/features/courses/domain/entities/note_entity.dart`
 * - `lib/features/objections/domain/entities/objection_entity.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Constraint 2 & Rule 4: Tracks both `selectedObjection` (`ObjectionEntity?`)
 *   and `targetNote` (`NoteEntity?`) so `ObjectionReviewDetailPage` can render
 *   the before/after diff against the note's live `ocrText` and determine if
 *   the active student is the Note Owner (`note.ownerId == currentUser.id`).
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Define `enum ObjectionsCubitStatus { initial, loading, loaded, submitting, submitSuccess, reviewing, reviewSuccess, error }`.
 * 2. Define `enum ObjectionScopeFilter { all, onMyNotesToReview, submittedByMe }`.
 * 3. Create `class ObjectionsState extends Equatable`:
 *    - `final ObjectionsCubitStatus status;`
 *    - `final List<ObjectionEntity> allObjections;`
 *    - `final List<ObjectionEntity> filteredObjections;`
 *    - `final ObjectionStatus? statusFilter;` (`null` means All statuses)
 *    - `final ObjectionScopeFilter scopeFilter;`
 *    - `final ObjectionEntity? selectedObjection;`
 *    - `final NoteEntity? targetNote;`
 *    - `final String? errorMessage;`
 *    - `final String? actionSuccessMessage;`
 * 4. Implement `const ObjectionsState({...})`, `factory ObjectionsState.initial()`, `copyWith`, and `props`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [x] Define `ObjectionsCubitStatus`, `ObjectionScopeFilter`, and `ObjectionsState` extending `Equatable`.
 * ============================================================================
 */

import 'package:equatable/equatable.dart';

import '../../../../core/enums/objection_status.dart';
import '../../../courses/domain/entities/note_entity.dart';
import '../../domain/entities/objection_entity.dart';

/// Lifecycle states for the Objections Hub, submission, and owner review flow.
enum ObjectionsCubitStatus {
  initial,
  loading,
  loaded,
  submitting,
  submitSuccess,
  reviewing,
  reviewSuccess,
  error,
}

/// Ownership scope filters in the Objections Hub.
enum ObjectionScopeFilter { all, onMyNotesToReview, submittedByMe }

/// Immutable state managed by [ObjectionsCubit].
class ObjectionsState extends Equatable {
  final ObjectionsCubitStatus status;
  final List<ObjectionEntity> allObjections;
  final List<ObjectionEntity> filteredObjections;
  final ObjectionStatus? statusFilter;
  final ObjectionScopeFilter scopeFilter;
  final ObjectionEntity? selectedObjection;
  final NoteEntity? targetNote;
  final String? errorMessage;
  final String? actionSuccessMessage;

  /// Creates an [ObjectionsState].
  const ObjectionsState({
    this.status = ObjectionsCubitStatus.initial,
    this.allObjections = const <ObjectionEntity>[],
    this.filteredObjections = const <ObjectionEntity>[],
    this.statusFilter,
    this.scopeFilter = ObjectionScopeFilter.all,
    this.selectedObjection,
    this.targetNote,
    this.errorMessage,
    this.actionSuccessMessage,
  });

  /// Creates the initial [ObjectionsState].
  factory ObjectionsState.initial() => const ObjectionsState();

  /// Whether an objections load, submission, or owner review is in progress.
  bool get isBusy =>
      status == ObjectionsCubitStatus.loading ||
      status == ObjectionsCubitStatus.submitting ||
      status == ObjectionsCubitStatus.reviewing;

  /// Returns a copy of this state with the provided fields updated.
  ObjectionsState copyWith({
    ObjectionsCubitStatus? status,
    List<ObjectionEntity>? allObjections,
    List<ObjectionEntity>? filteredObjections,
    ObjectionStatus? statusFilter,
    bool clearStatusFilter = false,
    ObjectionScopeFilter? scopeFilter,
    ObjectionEntity? selectedObjection,
    bool clearSelectedObjection = false,
    NoteEntity? targetNote,
    bool clearTargetNote = false,
    String? errorMessage,
    bool clearErrorMessage = false,
    String? actionSuccessMessage,
    bool clearActionSuccessMessage = false,
  }) {
    return ObjectionsState(
      status: status ?? this.status,
      allObjections: allObjections ?? this.allObjections,
      filteredObjections: filteredObjections ?? this.filteredObjections,
      statusFilter: clearStatusFilter
          ? null
          : (statusFilter ?? this.statusFilter),
      scopeFilter: scopeFilter ?? this.scopeFilter,
      selectedObjection: clearSelectedObjection
          ? null
          : (selectedObjection ?? this.selectedObjection),
      targetNote: clearTargetNote ? null : (targetNote ?? this.targetNote),
      errorMessage: clearErrorMessage
          ? null
          : (errorMessage ?? this.errorMessage),
      actionSuccessMessage: clearActionSuccessMessage
          ? null
          : (actionSuccessMessage ?? this.actionSuccessMessage),
    );
  }

  @override
  List<Object?> get props => <Object?>[
    status,
    allObjections,
    filteredObjections,
    statusFilter,
    scopeFilter,
    selectedObjection,
    targetNote,
    errorMessage,
    actionSuccessMessage,
  ];
}
