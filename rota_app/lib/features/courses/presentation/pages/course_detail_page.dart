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
 * - [x] Implement `CourseDetailPage` binding `CourseDetailCubit` and all 3 sub-tab widgets.
 * ============================================================================
 */

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/widgets/state_views/empty_state_view.dart';
import '../../../../core/widgets/state_views/error_state_view.dart';
import '../../../../core/widgets/state_views/loading_state_view.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../domain/entities/course_entity.dart';
import '../../domain/entities/note_entity.dart';
import '../cubit/course_detail_cubit.dart';
import '../cubit/course_detail_state.dart';
import '../widgets/course_discussion_thread.dart';
import '../widgets/course_info_header.dart';
import '../widgets/course_summary_view.dart';
import '../widgets/course_tab_selector.dart';
import '../widgets/lecture_note_card.dart';

/// Displays a course's header, 3-tab selector, verified lecture notes,
/// course summary, and peer Q&A discussion thread.
class CourseDetailPage extends StatefulWidget {
  const CourseDetailPage({
    super.key,
    required this.courseId,
  });

  final String courseId;

  @override
  State<CourseDetailPage> createState() => _CourseDetailPageState();
}

class _CourseDetailPageState extends State<CourseDetailPage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadCourse();
  }

  @override
  void didUpdateWidget(covariant CourseDetailPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.courseId != widget.courseId) {
      _searchController.clear();
      _loadCourse();
    }
  }

  Future<void> _loadCourse() async {
    final String currentUserId =
        context.read<AuthCubit>().state.currentUser?.id ?? '';
    await context.read<CourseDetailCubit>().loadCourseDetail(
      courseId: widget.courseId,
      currentUserId: currentUserId,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<CourseDetailCubit, CourseDetailState>(
      listenWhen: (CourseDetailState previous, CourseDetailState current) =>
          current.course != null &&
          current.errorMessage != null &&
          current.errorMessage != previous.errorMessage,
      listener: (BuildContext context, CourseDetailState state) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(state.errorMessage!)),
        );
      },
      builder: (BuildContext context, CourseDetailState state) {
        final CourseEntity? course = state.course;

        if (course == null) {
          return Scaffold(
            backgroundColor: AppColors.scaffoldBackground,
            appBar: AppBar(title: const Text('Course Details')),
            body: state.status == CourseDetailStatus.error
                ? ErrorStateView(
                    message:
                        state.errorMessage ?? 'Failed to load course details.',
                    onRetry: _loadCourse,
                  )
                : const LoadingStateView(message: 'Loading course details...'),
          );
        }

        final String? currentUserId =
            context.read<AuthCubit>().state.currentUser?.id;

        return Scaffold(
          backgroundColor: AppColors.scaffoldBackground,
          appBar: AppBar(
            title: Text(course.code),
            actions: <Widget>[
              IconButton(
                tooltip: 'Saved Notes',
                icon: const Icon(Icons.bookmarks_outlined),
                onPressed: () => context.push(RouteNames.savedNotesPath),
              ),
            ],
          ),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.pageHorizontalPadding,
                vertical: AppDimensions.pageVerticalPadding,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  CourseInfoHeader(
                    course: course,
                    actualNotesCount: state.notes.length,
                    onUploadNoteTap: () => context.go(RouteNames.uploadPath),
                  ),
                  const SizedBox(height: AppDimensions.spaceSM),
                  CourseTabSelector(
                    activeTab: state.activeTab,
                    notesCount: state.notes.length,
                    discussionsCount: state.discussions.length,
                    onTabSelected: context.read<CourseDetailCubit>().selectTab,
                  ),
                  const SizedBox(height: AppDimensions.spaceSM),
                  Expanded(
                    child: _buildTabBody(
                      context: context,
                      state: state,
                      course: course,
                      currentUserId: currentUserId,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTabBody({
    required BuildContext context,
    required CourseDetailState state,
    required CourseEntity course,
    required String? currentUserId,
  }) {
    final CourseDetailCubit cubit = context.read<CourseDetailCubit>();

    switch (state.activeTab) {
      case CourseDetailTab.lectureNotes:
        final List<NoteEntity> visibleNotes = state.displayedNotes;
        final bool hasSearchQuery = state.noteSearchQuery.trim().isNotEmpty;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                hintText: 'Search notes by title or OCR text...',
                prefixIcon: Icon(Icons.search_rounded),
              ),
              onChanged: (String query) => cubit.searchNotesInCourse(
                courseId: course.id,
                query: query,
              ),
            ),
            const SizedBox(height: AppDimensions.spaceSM),
            Expanded(
              child: visibleNotes.isEmpty
                  ? EmptyStateView(
                      icon: Icons.description_outlined,
                      title: hasSearchQuery
                          ? 'No Matching Notes'
                          : 'No Lecture Notes Found',
                      message: hasSearchQuery
                          ? 'No verified lecture notes matched "${state.noteSearchQuery.trim()}".'
                          : 'Upload a verified English lecture note or adjust your search.',
                    )
                  : ListView.separated(
                      itemCount: visibleNotes.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppDimensions.spaceSM),
                      itemBuilder: (BuildContext context, int index) {
                        final NoteEntity note = visibleNotes[index];
                        return LectureNoteCard(
                          note: note,
                          isSaved: state.isNoteSaved(note.id),
                          isCurrentUserOwner:
                              currentUserId != null &&
                              note.isOwnedBy(currentUserId),
                          onTap: () => context.push(
                            RouteNames.noteReader(note.id),
                          ),
                          onToggleSave: () {
                            if (currentUserId == null ||
                                currentUserId.isEmpty) {
                              return;
                            }
                            cubit.toggleSaveNote(
                              userId: currentUserId,
                              noteId: note.id,
                            );
                          },
                          onReportOcrIssue: () => context.push(
                            RouteNames.submitObjection(note.id),
                          ),
                        );
                      },
                    ),
            ),
          ],
        );

      case CourseDetailTab.summary:
        return SingleChildScrollView(
          child: CourseSummaryView(
            course: course,
            notes: state.notes,
          ),
        );

      case CourseDetailTab.discussions:
        return CourseDiscussionThread(
          discussions: state.discussions,
          isPosting: state.isPostingDiscussion,
          onPostSubmitted: (String content) async {
            final UserEntity? currentUser =
                context.read<AuthCubit>().state.currentUser;
            if (currentUser == null) {
              return false;
            }
            return cubit.postDiscussion(
              courseId: course.id,
              authorId: currentUser.id,
              authorName: currentUser.fullName,
              authorEmail: currentUser.email,
              content: content,
            );
          },
        );
    }
  }
}
