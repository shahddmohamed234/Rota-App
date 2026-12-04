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
 *      - `final Future<bool> Function(String) onPostSubmitted;`
 * 2. Layout:
 *    - Upper section: `discussions.isEmpty` -> `EmptyStateView(icon: Icons.forum_outlined, title: 'No Discussions Yet', message: 'Start a course Q&A thread below.')`, else `ListView.separated` of rounded white discussion cards.
 *    - Bottom composer bar: `TextField` ("Ask a question about this course...") + Turquoise `IconButton(icon: Icon(Icons.send_rounded))` awaiting `onPostSubmitted(draft)` and clearing the field only on `true`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [x] Implement `CourseDiscussionThread` with discussion cards and message composer bar.
 * ============================================================================
 */

import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/utils/date_time_helper.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/state_views/empty_state_view.dart';
import '../../domain/entities/discussion_post_entity.dart';

/// A discussion list and composer. Use a bounded tab body for a lazy list.
class CourseDiscussionThread extends StatefulWidget {
  const CourseDiscussionThread({
    super.key,
    required this.discussions,
    required this.isPosting,
    required this.onPostSubmitted,
  });

  final List<DiscussionPostEntity> discussions;
  final bool isPosting;

  /// Returns true only when this specific submission is confirmed successful.
  /// The parent must keep the composer mounted during posting and on failure.
  final Future<bool> Function(String) onPostSubmitted;

  @override
  State<CourseDiscussionThread> createState() => _CourseDiscussionThreadState();
}

class _CourseDiscussionThreadState extends State<CourseDiscussionThread> {
  final _controller = TextEditingController();
  bool _submitting = false;
  bool _submissionFailed = false;
  int _draftRevision = 0;

  bool get _isBusy => _submitting || widget.isPosting;

  Future<void> _submit() async {
    if (_isBusy) return;
    final draft = _controller.text.trim();
    if (draft.isEmpty) return;
    final revision = _draftRevision;

    setState(() {
      _submitting = true;
      _submissionFailed = false;
    });

    bool success;
    try {
      success = await widget.onPostSubmitted(draft);
    } catch (_) {
      success = false;
    }
    if (!mounted) return;

    if (success && revision == _draftRevision) {
      _controller.clear();
    }
    setState(() {
      _submitting = false;
      _submissionFailed = !success;
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final status = _isBusy
        ? 'Posting…'
        : _submissionFailed
        ? 'Post failed. Your draft is still here.'
        : null;
    final canSend = !_isBusy && _controller.text.trim().isNotEmpty;

    return LayoutBuilder(
      builder: (context, constraints) {
        final bounded = constraints.hasBoundedHeight;
        final discussion = widget.discussions.isEmpty
            ? const EmptyStateView(
                icon: Icons.forum_outlined,
                title: 'No Discussions Yet',
                message: 'Start a course Q&A thread below.',
              )
            : ListView.separated(
                primary: false,
                shrinkWrap: !bounded,
                physics: bounded ? null : const NeverScrollableScrollPhysics(),
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                itemCount: widget.discussions.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppDimensions.spaceXS),
                itemBuilder: (context, index) =>
                    _postCard(context, widget.discussions[index]),
              );
        final editor = Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppDimensions.spaceXS,
          children: [
            if (status != null)
              Semantics(
                liveRegion: true,
                child: Text(
                  status,
                  style: TextStyle(
                    color: _isBusy
                        ? AppColors.textSecondary
                        : Theme.of(context).colorScheme.onErrorContainer,
                  ),
                ),
              ),

            TextField(
              controller: _controller,
              minLines: 1,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Question',
                hint: Text('Ask a question about this course...', maxLines: 3),
                floatingLabelStyle: TextStyle(color: AppColors.primaryNavy),
              ),
              onChanged: (_) => setState(() {
                _draftRevision++;
                _submissionFailed = false;
              }),
            ),
          ],
        );
        return Column(
          mainAxisSize: bounded ? MainAxisSize.max : MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (bounded) Expanded(child: discussion) else discussion,
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              spacing: AppDimensions.spaceXS,
              children: [
                Expanded(
                  child: bounded
                      ? ConstrainedBox(
                          constraints: BoxConstraints(
                            maxHeight: constraints.maxHeight,
                          ),
                          child: SingleChildScrollView(
                            primary: false,
                            child: editor,
                          ),
                        )
                      : editor,
                ),
                Tooltip(
                  message: 'Send question',
                  excludeFromSemantics: true,
                  child: IconButton.filled(
                    onPressed: canSend ? _submit : null,
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.accentTurquoise,
                      foregroundColor: AppColors.primaryNavy,
                      minimumSize: const Size.square(kMinInteractiveDimension),
                      tapTargetSize: MaterialTapTargetSize.padded,
                      visualDensity: VisualDensity.standard,
                    ),
                    icon: const Icon(
                      Icons.send_rounded,
                      semanticLabel: 'Send question',
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _postCard(BuildContext context, DiscussionPostEntity post) {
    final name = post.authorName.trim();
    final textTheme = Theme.of(context).textTheme;
    const metadata = TextStyle(color: AppColors.textSecondary);

    return Card(
      color: AppColors.cardSurface,
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.spaceMD),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppDimensions.spaceXS,
          children: [
            Text(
              name.isEmpty ? 'Student' : name,
              style: textTheme.titleSmall?.copyWith(
                color: AppColors.primaryNavy,
                fontWeight: FontWeight.bold,
              ),
            ),
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppDimensions.spaceXS,
              runSpacing: AppDimensions.spaceXXS,
              children: [
                if (Validators.isValidEduEmail(post.authorEmail))
                  const DecoratedBox(
                    decoration: ShapeDecoration(
                      color: AppColors.accentTurquoiseSurface,
                      shape: StadiumBorder(),
                    ),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: AppDimensions.spaceXS,
                        vertical: AppDimensions.spaceXXS,
                      ),
                      child: Text(
                        'Academic email',
                        style: TextStyle(color: AppColors.primaryNavy),
                      ),
                    ),
                  ),
                Text(
                  DateTimeHelper.formatRelativeTime(post.createdAt),
                  style: metadata,
                ),
              ],
            ),
            Text(
              post.content,
              style: const TextStyle(color: AppColors.textPrimary),
            ),
          ],
        ),
      ),
    );
  }
}
