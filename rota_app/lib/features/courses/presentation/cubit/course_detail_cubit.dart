/*
 * ============================================================================
 * FILE: lib/features/courses/presentation/cubit/course_detail_cubit.dart
 * OWNER: Developer 5 (State & Business Logic Lead)
 * PHASE: Phase 2 — Local Data Layer, Cubits, Feature Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Orchestrates `CourseDetailPage` and `NoteDetailReaderPage` state: loads
 * course metadata, verified English lecture notes (with within-course OCR
 * search), discussion posts, saved bookmark toggles, and individual note
 * inspection.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `package:flutter_bloc/flutter_bloc.dart`
 * - `lib/features/courses/domain/usecases/get_courses_usecase.dart`
 * - `lib/features/courses/domain/usecases/get_course_notes_usecase.dart`
 * - `lib/features/courses/domain/usecases/get_saved_notes_usecase.dart`
 * - `lib/features/courses/domain/usecases/manage_course_discussions_usecase.dart`
 * - `lib/features/courses/domain/usecases/toggle_save_note_usecase.dart`
 * - `lib/features/courses/presentation/cubit/course_detail_state.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 4 & Rule 5: `loadNoteDetail(String noteId)` always pulls the latest
 *   `NoteEntity` from `GetCourseNotesUseCase.getNoteById` so any newly approved
 *   OCR objection patch is immediately visible in the Split-View Reader.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class CourseDetailCubit extends Cubit<CourseDetailState>`:
 *    - Injected use cases: `GetCoursesUseCase`, `GetCourseNotesUseCase`,
 *      `GetSavedNotesUseCase`, `ToggleSaveNoteUseCase`, `ManageCourseDiscussionsUseCase`.
 * 2. Methods to implement:
 *    - `Future<void> loadCourseDetail({required String courseId, required String currentUserId}) async`:
 *      - Emits `loading`, fetches `getCoursesUseCase.getById(courseId)`, `getCourseNotesUseCase(courseId)`, `manageCourseDiscussionsUseCase.getDiscussions(courseId)`, and `getSavedNotesUseCase.getSavedIds(userId: currentUserId)`.
 *      - Emits `CourseDetailStatus.loaded`.
 *    - `void selectTab(CourseDetailTab tab) => emit(state.copyWith(activeTab: tab));`
 *    - `Future<void> searchNotesInCourse({required String courseId, required String query}) async`
 *    - `Future<void> loadNoteDetail({required String noteId, required String currentUserId}) async`:
 *      - Fetches `getCourseNotesUseCase.getNoteById(noteId)` and saved IDs, emitting `selectedNote: note`.
 *    - `Future<void> toggleSaveNote({required String userId, required String noteId}) async`:
 *      - Calls `toggleSaveNoteUseCase(userId: userId, noteId: noteId)` and updates `savedNoteIds` set.
 *    - `Future<void> postDiscussion({required String courseId, required String authorId, required String authorName, required String authorEmail, required String content}) async`:
 *      - Calls `manageCourseDiscussionsUseCase.postDiscussion(...)` and prepends/appends the new post to `state.discussions`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [x] Implement `CourseDetailCubit` with `loadCourseDetail`, `selectTab`, `searchNotesInCourse`, `loadNoteDetail`, `toggleSaveNote`, and `postDiscussion`.
 * ============================================================================
 */

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/course_entity.dart';
import '../../domain/entities/discussion_post_entity.dart';
import '../../domain/entities/note_entity.dart';
import '../../domain/usecases/get_course_notes_usecase.dart';
import '../../domain/usecases/get_courses_usecase.dart';
import '../../domain/usecases/get_saved_notes_usecase.dart';
import '../../domain/usecases/manage_course_discussions_usecase.dart';
import '../../domain/usecases/toggle_save_note_usecase.dart';
import 'course_detail_state.dart';

/// Orchestrates `CourseDetailPage` and `NoteDetailReaderPage` state.
class CourseDetailCubit extends Cubit<CourseDetailState> {
  final GetCoursesUseCase getCoursesUseCase;
  final GetCourseNotesUseCase getCourseNotesUseCase;
  final GetSavedNotesUseCase getSavedNotesUseCase;
  final ToggleSaveNoteUseCase toggleSaveNoteUseCase;
  final ManageCourseDiscussionsUseCase manageCourseDiscussionsUseCase;

  /// Creates a [CourseDetailCubit] with its required Domain use cases.
  CourseDetailCubit({
    required this.getCoursesUseCase,
    required this.getCourseNotesUseCase,
    required this.getSavedNotesUseCase,
    required this.toggleSaveNoteUseCase,
    required this.manageCourseDiscussionsUseCase,
  }) : super(CourseDetailState.initial());

  /// Loads course metadata, lecture notes, discussions, and saved note IDs.
  Future<void> loadCourseDetail({
    required String courseId,
    required String currentUserId,
  }) async {
    emit(
      state.copyWith(
        status: CourseDetailStatus.loading,
        clearErrorMessage: true,
      ),
    );

    final Either<Failure, CourseEntity> courseResult =
        await getCoursesUseCase.getById(courseId);

    await courseResult.fold(
      (Failure failure) async {
        emit(
          state.copyWith(
            status: CourseDetailStatus.error,
            errorMessage: failure.message,
          ),
        );
      },
      (CourseEntity course) async {
        final Either<Failure, List<NoteEntity>> notesResult =
            await getCourseNotesUseCase(courseId);
        final Either<Failure, List<DiscussionPostEntity>> discussionsResult =
            await manageCourseDiscussionsUseCase.getDiscussions(courseId);
        final Either<Failure, List<String>> savedIdsResult =
            await getSavedNotesUseCase.getSavedIds(userId: currentUserId);

        final Failure? firstFailure =
            notesResult.leftOrNull ??
            discussionsResult.leftOrNull ??
            savedIdsResult.leftOrNull;

        if (firstFailure != null) {
          emit(
            state.copyWith(
              status: CourseDetailStatus.error,
              course: course,
              errorMessage: firstFailure.message,
            ),
          );
          return;
        }

        emit(
          state.copyWith(
            status: CourseDetailStatus.loaded,
            course: course,
            notes: notesResult.rightOrNull ?? const <NoteEntity>[],
            discussions:
                discussionsResult.rightOrNull ??
                const <DiscussionPostEntity>[],
            savedNoteIds:
                (savedIdsResult.rightOrNull ?? const <String>[]).toSet(),
            clearErrorMessage: true,
          ),
        );
      },
    );
  }

  /// Switches the active segmented tab (`Lecture Notes`, `Summary`, `Discussions`).
  void selectTab(CourseDetailTab tab) {
    emit(state.copyWith(activeTab: tab));
  }

  /// Searches verified lecture notes inside [courseId] by [query].
  Future<void> searchNotesInCourse({
    required String courseId,
    required String query,
  }) async {
    emit(state.copyWith(noteSearchQuery: query, clearErrorMessage: true));

    final Either<Failure, List<NoteEntity>> result = await getCourseNotesUseCase(
      courseId,
      searchQuery: query.trim().isEmpty ? null : query,
    );

    result.fold(
      (Failure failure) => emit(
        state.copyWith(
          status: CourseDetailStatus.error,
          errorMessage: failure.message,
        ),
      ),
      (List<NoteEntity> notes) => emit(
        state.copyWith(
          status: CourseDetailStatus.loaded,
          notes: notes,
          clearErrorMessage: true,
        ),
      ),
    );
  }

  /// Fetches the latest [NoteEntity] (including approved OCR patches) and
  /// bookmark state for `NoteDetailReaderPage`.
  Future<void> loadNoteDetail({
    required String noteId,
    required String currentUserId,
  }) async {
    emit(
      state.copyWith(
        status: CourseDetailStatus.loading,
        clearErrorMessage: true,
      ),
    );

    final Either<Failure, NoteEntity> noteResult =
        await getCourseNotesUseCase.getNoteById(noteId);
    final Either<Failure, List<String>> savedIdsResult =
        await getSavedNotesUseCase.getSavedIds(userId: currentUserId);

    noteResult.fold(
      (Failure failure) => emit(
        state.copyWith(
          status: CourseDetailStatus.error,
          errorMessage: failure.message,
        ),
      ),
      (NoteEntity note) => emit(
        state.copyWith(
          status: CourseDetailStatus.loaded,
          selectedNote: note,
          savedNoteIds:
              savedIdsResult.rightOrNull?.toSet() ?? state.savedNoteIds,
          clearErrorMessage: true,
        ),
      ),
    );
  }

  /// Toggles bookmark state for [noteId] under [userId] and updates local state.
  Future<void> toggleSaveNote({
    required String userId,
    required String noteId,
  }) async {
    final Either<Failure, bool> result = await toggleSaveNoteUseCase(
      userId: userId,
      noteId: noteId,
    );

    result.fold(
      (Failure failure) => emit(
        state.copyWith(
          status: CourseDetailStatus.error,
          errorMessage: failure.message,
        ),
      ),
      (bool isSaved) {
        final Set<String> updatedIds = Set<String>.from(state.savedNoteIds);
        if (isSaved) {
          updatedIds.add(noteId);
        } else {
          updatedIds.remove(noteId);
        }
        emit(
          state.copyWith(
            status: CourseDetailStatus.loaded,
            savedNoteIds: updatedIds,
            clearErrorMessage: true,
          ),
        );
      },
    );
  }

  /// Posts a new peer Q&A discussion message inside [courseId].
  Future<void> postDiscussion({
    required String courseId,
    required String authorId,
    required String authorName,
    required String authorEmail,
    required String content,
  }) async {
    emit(
      state.copyWith(
        status: CourseDetailStatus.postingDiscussion,
        clearErrorMessage: true,
      ),
    );

    final Either<Failure, DiscussionPostEntity> result =
        await manageCourseDiscussionsUseCase.postDiscussion(
          courseId: courseId,
          authorId: authorId,
          authorName: authorName,
          authorEmail: authorEmail,
          content: content,
        );

    result.fold(
      (Failure failure) => emit(
        state.copyWith(
          status: CourseDetailStatus.error,
          errorMessage: failure.message,
        ),
      ),
      (DiscussionPostEntity newPost) {
        final List<DiscussionPostEntity> updatedDiscussions =
            <DiscussionPostEntity>[newPost, ...state.discussions, newPost];
        emit(
          state.copyWith(
            status: CourseDetailStatus.loaded,
            discussions: updatedDiscussions,
            clearErrorMessage: true,
          ),
        );
      },
    );
  }
}
