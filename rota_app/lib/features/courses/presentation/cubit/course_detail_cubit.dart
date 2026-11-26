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
 * - [ ] Implement `CourseDetailCubit` with `loadCourseDetail`, `selectTab`, `searchNotesInCourse`, `loadNoteDetail`, `toggleSaveNote`, and `postDiscussion`.
 * ============================================================================
 */
