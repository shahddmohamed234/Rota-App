/*
 * ============================================================================
 * FILE: lib/features/courses/data/datasources/courses_local_datasource.dart
 * OWNER: Developer 3 (Local Persistence & On-Device ML/OCR Lead)
 * PHASE: Phase 2 — Local Data Layer, Cubits, Feature Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Executes local Hive queries and mutations against `coursesBox`, `notesBox`,
 * `savedNotesBox`, and `discussionsBox` for browsing courses, reading lecture
 * notes, bookmarking notes per student, and posting course discussions.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/enums/course_sort_option.dart`
 * - `lib/core/error/exceptions.dart`
 * - `lib/core/services/hive_init_service.dart`
 * - `lib/features/courses/data/models/course_model.dart`
 * - `lib/features/courses/data/models/discussion_post_model.dart`
 * - `lib/features/courses/data/models/note_model.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Constraint 1 (100% Local Hive Storage): Reads and writes all courses,
 *   published notes, per-user saved note IDs, and discussions in Hive.
 * - Rule 5 (Single Source of Truth): Always calculates dynamic `notesCount`
 *   and `discussionsCount` from `notesBox` and `discussionsBox` so newly
 *   uploaded notes or patched OCR text are reflected immediately.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Declare `abstract class CoursesLocalDataSource` and `class CoursesLocalDataSourceImpl implements CoursesLocalDataSource`:
 *    - Injected dependency: `final HiveInitService hiveService;`.
 * 2. Methods to implement:
 *    - `Future<List<CourseModel>> getCourses({String? searchQuery, CourseSortOption sortOption = CourseSortOption.codeAscending})`:
 *      - Reads all maps from `hiveService.coursesBox.values`, filters by `searchQuery` (matching `code`, `title`, `department`, or `instructorName`), and sorts according to `sortOption`.
 *    - `Future<CourseModel> getCourseById(String courseId)`:
 *      - Looks up `hiveService.coursesBox.get(courseId)`; throws `LocalCacheException` if null.
 *    - `Future<List<NoteModel>> getNotesByCourseId(String courseId, {String? searchQuery})`:
 *      - Filters `hiveService.notesBox.values` where `note.courseId == courseId`.
 *      - If `searchQuery` is non-empty, filters where `note.title`, `note.weekLabel`, or `note.ocrText` contains `searchQuery` (case-insensitive).
 *      - Sorts descending by `createdAt`.
 *    - `Future<NoteModel> getNoteById(String noteId)`:
 *      - Looks up `hiveService.notesBox.get(noteId)`; throws `LocalCacheException('Note not found: $noteId')` if null.
 *    - `Future<List<String>> getSavedNoteIds({required String userId})`:
 *      - Reads `List<String>.from(hiveService.savedNotesBox.get(userId) ?? const <String>[])`.
 *    - `Future<List<NoteModel>> getSavedNotes({required String userId})`:
 *      - Fetches saved note IDs for `userId` and resolves each `NoteModel` from `notesBox`.
 *    - `Future<bool> toggleSaveNote({required String userId, required String noteId})`:
 *      - If `noteId` is in user's saved list, removes it and returns `false`; otherwise adds it, writes back to `savedNotesBox.put(userId, list)`, and returns `true`.
 *    - `Future<List<DiscussionPostModel>> getCourseDiscussions(String courseId)`
 *    - `Future<DiscussionPostModel> addCourseDiscussionPost({...})` -> creates `DiscussionPostModel`, writes to `discussionsBox`, increments `discussionsCount` on the course in `coursesBox`, and returns the model.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `CoursesLocalDataSource` and `CoursesLocalDataSourceImpl`.
 * - [ ] Support sorting by `CourseSortOption` and case-insensitive filtering over `ocrText`.
 * ============================================================================
 */
