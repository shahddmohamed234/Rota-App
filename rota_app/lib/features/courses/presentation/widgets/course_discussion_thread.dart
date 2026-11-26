/*
 * ============================================================================
 * FILE: lib/features/courses/presentation/widgets/course_discussion_thread.dart
 * OWNER: Developer 2 (UI/UX & Design Lead)
 * PHASE: Phase 2 — Local Data Layer, Cubits, Feature Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Renders the Q&A discussion list and bottom message composer inside the
 * "Discussions" tab of `CourseDetailPage`.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/constants/app_colors.dart`
 * - `lib/core/constants/app_dimensions.dart`
 * - `lib/core/utils/date_time_helper.dart`
 * - `lib/core/widgets/state_views/empty_state_view.dart`
 * - `lib/features/courses/domain/entities/discussion_post_entity.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - UI Identity Constraint: Displays student author name, verified `.edu` email
 *   badge, relative timestamp, and message bubble without Karma points.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class CourseDiscussionThread extends StatefulWidget`:
 *    - Properties:
 *      - `final List<DiscussionPostEntity> discussions;`
 *      - `final bool isPosting;`
 *      - `final ValueChanged<String> onPostSubmitted;`
 * 2. Layout:
 *    - Upper section: `discussions.isEmpty` -> `EmptyStateView(icon: Icons.forum_outlined, title: 'No Discussions Yet', message: 'Start a course Q&A thread below.')`, else `ListView.separated` of rounded white discussion cards.
 *    - Bottom composer bar: `TextField` ("Ask a question about this course...") + Turquoise `IconButton(icon: Icon(Icons.send_rounded))` calling `onPostSubmitted(_controller.text)` and clearing the field.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `CourseDiscussionThread` with discussion cards and message composer bar.
 * ============================================================================
 */
