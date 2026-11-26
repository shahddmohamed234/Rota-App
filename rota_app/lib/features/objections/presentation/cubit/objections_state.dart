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
 * - [ ] Define `ObjectionsCubitStatus`, `ObjectionScopeFilter`, and `ObjectionsState` extending `Equatable`.
 * ============================================================================
 */
