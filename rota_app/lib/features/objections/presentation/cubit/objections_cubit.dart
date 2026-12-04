/*
 * ============================================================================
 * FILE: lib/features/objections/presentation/cubit/objections_cubit.dart
 * OWNER: Developer 5 (State & Business Logic Lead)
 * PHASE: Phase 2 — Local Data Layer, Cubits, Feature Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Drives `ObjectionsHubPage`, `SubmitObjectionPage`, `ObjectionReviewDetailPage`,
 * and `ObjectionConfirmationPage` by loading objections, filtering by status
 * and Note Owner scope, submitting new OCR objections, and executing Note Owner
 * approvals (`Resolved` + automatic OCR text patch) or rejections (`Rejected`).
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `package:flutter_bloc/flutter_bloc.dart`
 * - `lib/core/enums/objection_status.dart`
 * - `lib/features/courses/domain/usecases/get_course_notes_usecase.dart`
 * - `lib/features/objections/domain/usecases/get_objections_usecase.dart`
 * - `lib/features/objections/domain/usecases/review_objection_by_owner_usecase.dart`
 * - `lib/features/objections/domain/usecases/submit_ocr_objection_usecase.dart`
 * - `lib/features/objections/presentation/cubit/objections_state.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Constraint 2 (Cubit Only): Direct methods without BLoC event classes.
 * - Rule 4 (Human-in-the-Loop OCR Objections & Note Owner Approval):
 *   `reviewObjectionAsOwner` calls `ReviewObjectionByOwnerUseCase`; upon
 *   approval, updates both `selectedObjection` (`Resolved`) and `targetNote`
 *   (with the newly patched `ocrText`).
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class ObjectionsCubit extends Cubit<ObjectionsState>`:
 *    - Injected use cases: `GetObjectionsUseCase`, `SubmitOcrObjectionUseCase`,
 *      `ReviewObjectionByOwnerUseCase`, `GetCourseNotesUseCase`.
 * 2. Methods to implement:
 *    - `Future<void> loadObjections({String? currentUserId}) async`:
 *      - Emits `loading`, calls `getObjectionsUseCase()`, applies `statusFilter` and `scopeFilter`, and emits `loaded`.
 *    - `void setStatusFilter(ObjectionStatus? status, {String? currentUserId})`
 *    - `void setScopeFilter(ObjectionScopeFilter scope, {required String currentUserId})`
 *    - `Future<void> loadNoteForNewObjection(String noteId) async`:
 *      - Fetches `getCourseNotesUseCase.getNoteById(noteId)` and emits `targetNote: note`.
 *    - `Future<void> loadObjectionDetail(String objectionId) async`:
 *      - Emits `loading`, fetches `getObjectionsUseCase.getById(objectionId)` and `getCourseNotesUseCase.getNoteById(objection.noteId)`, and emits `loaded` with `selectedObjection` and `targetNote`.
 *    - `Future<void> submitObjection({required String noteId, required String submitterId, required String submitterName, required String submitterEmail, required String erroneousSnippet, required String proposedCorrection, String? explanation}) async`:
 *      - Emits `submitting`, calls `submitOcrObjectionUseCase(SubmitObjectionParams(...))`, and emits `submitSuccess` with `selectedObjection: createdObjection` or `error`.
 *    - `Future<void> reviewObjectionAsOwner({required String objectionId, required String actingUserId, required bool approve, String? ownerReviewComment}) async`:
 *      - Emits `reviewing`, calls `reviewObjectionByOwnerUseCase(ReviewObjectionParams(objectionId: objectionId, actingUserId: actingUserId, approve: approve, ownerReviewComment: ownerReviewComment))`.
 *      - On `Right(outcome)`: updates `selectedObjection: outcome.updatedObjection`, `targetNote: outcome.updatedNote`, refreshes list, and emits `reviewSuccess`.
 *      - On `Left(failure)`: emits `error` with `errorMessage: failure.message`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [x] Implement `ObjectionsCubit` with `loadObjections`, `setStatusFilter`, `setScopeFilter`, `loadNoteForNewObjection`, `loadObjectionDetail`, `submitObjection`, and `reviewObjectionAsOwner`.
 * ============================================================================
 */

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/enums/objection_status.dart';
import '../../../../core/error/failures.dart';
import '../../../courses/domain/entities/note_entity.dart';
import '../../../courses/domain/usecases/get_course_notes_usecase.dart';
import '../../domain/entities/objection_entity.dart';
import '../../domain/repositories/objections_repository.dart';
import '../../domain/usecases/get_objections_usecase.dart';
import '../../domain/usecases/review_objection_by_owner_usecase.dart';
import '../../domain/usecases/submit_ocr_objection_usecase.dart';
import 'objections_state.dart';

/// Manages OCR Objections listing, filtering, submission, and owner reviews.
class ObjectionsCubit extends Cubit<ObjectionsState> {
  final GetObjectionsUseCase getObjectionsUseCase;
  final SubmitOcrObjectionUseCase submitOcrObjectionUseCase;
  final ReviewObjectionByOwnerUseCase reviewObjectionByOwnerUseCase;
  final GetCourseNotesUseCase getCourseNotesUseCase;

  bool _isMutationInFlight = false;
  int _loadToken = 0;
  String? _activeUserId;

  /// Creates an [ObjectionsCubit] with its required Domain use cases.
  ObjectionsCubit({
    required this.getObjectionsUseCase,
    required this.submitOcrObjectionUseCase,
    required this.reviewObjectionByOwnerUseCase,
    required this.getCourseNotesUseCase,
  }) : super(ObjectionsState.initial());

  /// Loads all objections and applies active status and scope filters.
  ///
  /// Uses a request token and active-user guard so a newer refresh (e.g.
  /// after switching demo accounts) supersedes any older in-flight load.
  Future<void> loadObjections({String? currentUserId}) async {
    if (_isMutationInFlight ||
        state.status == ObjectionsCubitStatus.submitting ||
        state.status == ObjectionsCubitStatus.reviewing) {
      return;
    }
    _activeUserId = currentUserId;
    final int requestToken = ++_loadToken;

    emit(
      state.copyWith(
        status: ObjectionsCubitStatus.loading,
        clearErrorMessage: true,
        clearActionSuccessMessage: true,
      ),
    );

    final Either<Failure, List<ObjectionEntity>> result =
        await getObjectionsUseCase();

    if (requestToken != _loadToken || _activeUserId != currentUserId) {
      return;
    }

    result.fold(
      (Failure failure) => emit(
        state.copyWith(
          status: ObjectionsCubitStatus.error,
          errorMessage: failure.message,
        ),
      ),
      (List<ObjectionEntity> objections) {
        final List<ObjectionEntity> sorted = List<ObjectionEntity>.from(
          objections,
        )..sort(
            (ObjectionEntity a, ObjectionEntity b) =>
                b.createdAt.compareTo(a.createdAt),
          );
        final List<ObjectionEntity> filtered = _applyFilters(
          objections: sorted,
          statusFilter: state.statusFilter,
          scopeFilter: state.scopeFilter,
          currentUserId: currentUserId,
        );
        emit(
          state.copyWith(
            status: ObjectionsCubitStatus.loaded,
            allObjections: sorted,
            filteredObjections: filtered,
            clearErrorMessage: true,
          ),
        );
      },
    );
  }

  /// Updates the status tab filter (`All`, `In Review`, `Resolved`, `Rejected`).
  void setStatusFilter(ObjectionStatus? status, {String? currentUserId}) {
    final List<ObjectionEntity> filtered = _applyFilters(
      objections: state.allObjections,
      statusFilter: status,
      scopeFilter: state.scopeFilter,
      currentUserId: currentUserId,
    );
    emit(
      state.copyWith(
        statusFilter: status,
        clearStatusFilter: status == null,
        filteredObjections: filtered,
        clearErrorMessage: true,
      ),
    );
  }

  /// Updates the ownership scope filter (`All`, `On My Notes`, `Submitted By Me`).
  void setScopeFilter(
    ObjectionScopeFilter scope, {
    required String currentUserId,
  }) {
    final List<ObjectionEntity> filtered = _applyFilters(
      objections: state.allObjections,
      statusFilter: state.statusFilter,
      scopeFilter: scope,
      currentUserId: currentUserId,
    );
    emit(
      state.copyWith(
        scopeFilter: scope,
        filteredObjections: filtered,
        clearErrorMessage: true,
      ),
    );
  }

  /// Loads [noteId] as [targetNote] so the user can submit an OCR objection.
  Future<void> loadNoteForNewObjection(String noteId) async {
    if (_isMutationInFlight ||
        state.status == ObjectionsCubitStatus.submitting ||
        state.status == ObjectionsCubitStatus.reviewing) {
      return;
    }
    final int requestToken = ++_loadToken;

    emit(
      state.copyWith(
        status: ObjectionsCubitStatus.loading,
        clearErrorMessage: true,
        clearActionSuccessMessage: true,
      ),
    );

    final Either<Failure, NoteEntity> result =
        await getCourseNotesUseCase.getNoteById(noteId);
    if (requestToken != _loadToken) {
      return;
    }

    result.fold(
      (Failure failure) => emit(
        state.copyWith(
          status: ObjectionsCubitStatus.error,
          errorMessage: failure.message,
        ),
      ),
      (NoteEntity note) => emit(
        state.copyWith(
          status: ObjectionsCubitStatus.loaded,
          targetNote: note,
          clearErrorMessage: true,
        ),
      ),
    );
  }

  /// Loads [objectionId] and its target [NoteEntity] for side-by-side review.
  Future<void> loadObjectionDetail(String objectionId) async {
    if (_isMutationInFlight ||
        state.status == ObjectionsCubitStatus.submitting ||
        state.status == ObjectionsCubitStatus.reviewing) {
      return;
    }
    final int requestToken = ++_loadToken;

    emit(
      state.copyWith(
        status: ObjectionsCubitStatus.loading,
        clearErrorMessage: true,
        clearActionSuccessMessage: true,
      ),
    );

    final Either<Failure, ObjectionEntity> objectionResult =
        await getObjectionsUseCase.getById(objectionId);
    if (requestToken != _loadToken) {
      return;
    }

    await objectionResult.fold(
      (Failure failure) async {
        emit(
          state.copyWith(
            status: ObjectionsCubitStatus.error,
            errorMessage: failure.message,
          ),
        );
      },
      (ObjectionEntity objection) async {
        final Either<Failure, NoteEntity> noteResult =
            await getCourseNotesUseCase.getNoteById(objection.noteId);
        if (requestToken != _loadToken) {
          return;
        }
        noteResult.fold(
          (Failure failure) => emit(
            state.copyWith(
              status: ObjectionsCubitStatus.loaded,
              selectedObjection: objection,
              clearTargetNote: true,
              errorMessage: failure.message,
            ),
          ),
          (NoteEntity note) => emit(
            state.copyWith(
              status: ObjectionsCubitStatus.loaded,
              selectedObjection: objection,
              targetNote: note,
              clearErrorMessage: true,
            ),
          ),
        );
      },
    );
  }

  /// Submits a peer OCR correction objection in `In Review` status.
  Future<void> submitObjection({
    required String noteId,
    required String submitterId,
    required String submitterName,
    required String submitterEmail,
    required String erroneousSnippet,
    required String proposedCorrection,
    String? explanation,
  }) async {
    if (_isMutationInFlight || state.isBusy) {
      return;
    }
    _isMutationInFlight = true;
    _activeUserId = submitterId;

    try {
      emit(
        state.copyWith(
          status: ObjectionsCubitStatus.submitting,
          clearErrorMessage: true,
          clearActionSuccessMessage: true,
        ),
      );

      final Either<Failure, ObjectionEntity> result =
          await submitOcrObjectionUseCase(
            SubmitObjectionParams(
              noteId: noteId,
              submitterId: submitterId,
              submitterName: submitterName,
              submitterEmail: submitterEmail,
              erroneousSnippet: erroneousSnippet,
              proposedCorrection: proposedCorrection,
              explanation: explanation,
            ),
          );

      _isMutationInFlight = false;
      result.fold(
        (Failure failure) => emit(
          state.copyWith(
            status: ObjectionsCubitStatus.error,
            errorMessage: failure.message,
          ),
        ),
        (ObjectionEntity createdObjection) {
          final List<ObjectionEntity> updatedAll = <ObjectionEntity>[
            createdObjection,
            ...state.allObjections,
          ];
          final List<ObjectionEntity> updatedFiltered = _applyFilters(
            objections: updatedAll,
            statusFilter: state.statusFilter,
            scopeFilter: state.scopeFilter,
            currentUserId: submitterId,
          );
          emit(
            state.copyWith(
              status: ObjectionsCubitStatus.submitSuccess,
              allObjections: updatedAll,
              filteredObjections: updatedFiltered,
              selectedObjection: createdObjection,
              actionSuccessMessage:
                  'Objection submitted and routed to the Note Owner for review.',
              clearErrorMessage: true,
            ),
          );
        },
      );
    } finally {
      _isMutationInFlight = false;
    }
  }

  /// Approves (`Resolved` + automatic OCR patch) or rejects (`Rejected`) an
  /// objection strictly as the Note Owner.
  Future<void> reviewObjectionAsOwner({
    required String objectionId,
    required String actingUserId,
    required bool approve,
    String? ownerReviewComment,
  }) async {
    if (_isMutationInFlight || state.isBusy) {
      return;
    }
    _isMutationInFlight = true;
    _activeUserId = actingUserId;

    try {
      emit(
        state.copyWith(
          status: ObjectionsCubitStatus.reviewing,
          clearErrorMessage: true,
          clearActionSuccessMessage: true,
        ),
      );

      final Either<Failure, ObjectionReviewOutcome> result =
          await reviewObjectionByOwnerUseCase(
            ReviewObjectionParams(
              objectionId: objectionId,
              actingUserId: actingUserId,
              approve: approve,
              ownerReviewComment: ownerReviewComment,
            ),
          );

      _isMutationInFlight = false;
      result.fold(
        (Failure failure) => emit(
          state.copyWith(
            status: ObjectionsCubitStatus.error,
            errorMessage: failure.message,
          ),
        ),
        (ObjectionReviewOutcome outcome) {
          final List<ObjectionEntity> updatedAll = state.allObjections
              .map(
                (ObjectionEntity item) =>
                    item.id == outcome.updatedObjection.id
                        ? outcome.updatedObjection
                        : item,
              )
              .toList();
          final List<ObjectionEntity> updatedFiltered = _applyFilters(
            objections: updatedAll,
            statusFilter: state.statusFilter,
            scopeFilter: state.scopeFilter,
            currentUserId: actingUserId,
          );
          emit(
            state.copyWith(
              status: ObjectionsCubitStatus.reviewSuccess,
              allObjections: updatedAll,
              filteredObjections: updatedFiltered,
              selectedObjection: outcome.updatedObjection,
              targetNote: outcome.updatedNote,
              actionSuccessMessage: approve
                  ? 'Objection approved and note OCR text patched.'
                  : 'Objection rejected.',
              clearErrorMessage: true,
            ),
          );
        },
      );
    } finally {
      _isMutationInFlight = false;
    }
  }

  List<ObjectionEntity> _applyFilters({
    required List<ObjectionEntity> objections,
    required ObjectionStatus? statusFilter,
    required ObjectionScopeFilter scopeFilter,
    required String? currentUserId,
  }) {
    return objections.where((ObjectionEntity item) {
      if (statusFilter != null && item.status != statusFilter) {
        return false;
      }
      if (currentUserId != null && currentUserId.isNotEmpty) {
        switch (scopeFilter) {
          case ObjectionScopeFilter.all:
            return true;
          case ObjectionScopeFilter.onMyNotesToReview:
            return item.isNoteOwner(currentUserId);
          case ObjectionScopeFilter.submittedByMe:
            return item.isSubmittedBy(currentUserId);
        }
      }
      return true;
    }).toList();
  }
}
