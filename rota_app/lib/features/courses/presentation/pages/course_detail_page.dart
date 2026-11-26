/*
 * ============================================================================
 * FILE: lib/features/courses/presentation/pages/course_detail_page.dart
 * OWNER: Developer 6 (Feature Screens & QA Lead)
 * PHASE: Phase 3 — Screens & App Wiring
 * ============================================================================
 *
 * PURPOSE:
 * Displays a specific course's hub (`CourseInfoHeader` + `CourseTabSelector`)
 * with three switchable views: verified English `Lecture Notes` (searchable by
 * title/OCR text), `CourseSummaryView`, and `CourseDiscussionThread`.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/constants/app_colors.dart`
 * - `lib/core/constants/app_dimensions.dart`
 * - `lib/core/router/route_names.dart`
 * - `lib/core/widgets/state_views/empty_state_view.dart`
 * - `lib/core/widgets/state_views/error_state_view.dart`
 * - `lib/core/widgets/state_views/loading_state_view.dart`
 * - `lib/features/auth/presentation/cubit/auth_cubit.dart`
 * - `lib/features/courses/presentation/cubit/course_detail_cubit.dart`
 * - `lib/features/courses/presentation/cubit/course_detail_state.dart`
 * - `lib/features/courses/presentation/widgets/course_discussion_thread.dart`
 * - `lib/features/courses/presentation/widgets/course_info_header.dart`
 * - `lib/features/courses/presentation/widgets/course_summary_view.dart`
 * - `lib/features/courses/presentation/widgets/course_tab_selector.dart`
 * - `lib/features/courses/presentation/widgets/lecture_note_card.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 4 & Rule 5: Highlights which notes belong to the currently logged-in
 *   student (`note.isOwnedBy(currentUser.id)`) and links each `LectureNoteCard`
 *   to `NoteDetailReaderPage` (`/courses/note/${note.id}`) or `SubmitObjectionPage`
 *   (`/objections/submit/${note.id}`).
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class CourseDetailPage extends StatefulWidget`:
 *    - Property: `final String courseId;`
 *    - In `initState()`, reads `currentUserId` from `AuthCubit` and calls
 *      `context.read<CourseDetailCubit>().loadCourseDetail(courseId: widget.courseId, currentUserId: currentUserId)`.
 * 2. UI Structure inside `BlocBuilder<CourseDetailCubit, CourseDetailState>`:
 *    - Top `AppBar` with course code and `"Saved Notes"` shortcut.
 *    - `CourseInfoHeader(course: state.course!, actualNotesCount: state.notes.length, onUploadNoteTap: () => context.go(RouteNames.uploadPath))`
 *    - `CourseTabSelector(activeTab: state.activeTab, notesCount: state.notes.length, discussionsCount: state.discussions.length, onTabSelected: cubit.selectTab)`
 *    - Active Tab Body:
 *      - `CourseDetailTab.lectureNotes`: within-course OCR search bar + `ListView` of `LectureNoteCard` items.
 *      - `CourseDetailTab.summary`: `CourseSummaryView(course: state.course!, notes: state.notes)`.
 *      - `CourseDetailTab.discussions`: `CourseDiscussionThread(...)` calling `cubit.postDiscussion(...)`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `CourseDetailPage` binding `CourseDetailCubit` and all 3 sub-tab widgets.
 * ============================================================================
 */
