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

  String _initials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'S';
    if (parts.length == 1) return parts.first.characters.first.toUpperCase();
    return '${parts.first.characters.first}${parts.last.characters.first}'
        .toUpperCase();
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
                padding: const EdgeInsets.only(bottom: AppDimensions.spaceSM),
                itemCount: widget.discussions.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, index) =>
                    _postCard(context, widget.discussions[index]),
              );
        final editor = Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 6,
          children: [
            if (status != null)
              Semantics(
                liveRegion: true,
                child: Text(
                  status,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: _isBusy
                        ? AppColors.textSecondary
                        : Theme.of(context).colorScheme.onErrorContainer,
                    fontWeight: FontWeight.w500,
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
                fillColor: AppColors.cardSurface,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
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
            const SizedBox(height: AppDimensions.spaceXS),
            Container(
              padding: const EdgeInsets.all(AppDimensions.spaceXS),
              decoration: const BoxDecoration(
                color: AppColors.cardSurface,
                borderRadius: BorderRadius.all(Radius.circular(14)),
                border: Border.fromBorderSide(
                  BorderSide(color: AppColors.dividerBorder),
                ),
                boxShadow: AppColors.softCardShadows,
              ),
              child: Row(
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
                        backgroundColor: AppColors.primaryNavy,
                        foregroundColor: AppColors.textOnNavy,
                        disabledBackgroundColor: AppColors.elevatedSurface,
                        disabledForegroundColor: AppColors.textMuted,
                        minimumSize: const Size.square(
                          kMinInteractiveDimension,
                        ),
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.all(Radius.circular(11)),
                        ),
                        tapTargetSize: MaterialTapTargetSize.padded,
                        visualDensity: VisualDensity.standard,
                      ),
                      icon: const Icon(
                        Icons.send_rounded,
                        size: 20,
                        semanticLabel: 'Send question',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _postCard(BuildContext context, DiscussionPostEntity post) {
    final name = post.authorName.trim();
    final displayName = name.isEmpty ? 'Student' : name;
    final textTheme = Theme.of(context).textTheme;
    final isVerified = Validators.isValidEduEmail(post.authorEmail);

    return DecoratedBox(
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.all(Radius.circular(14)),
        boxShadow: AppColors.softCardShadows,
      ),
      child: Card(
        elevation: 0,
        color: AppColors.cardSurface,
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(14)),
          side: BorderSide(color: AppColors.dividerBorder),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  ExcludeSemantics(
                    child: Container(
                      width: 32,
                      height: 32,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        color: AppColors.accentSkySurface,
                        borderRadius: BorderRadius.all(Radius.circular(9)),
                        border: Border.fromBorderSide(
                          BorderSide(color: Color(0xFFBAE6FD)),
                        ),
                      ),
                      child: Text(
                        _initials(displayName),
                        style: textTheme.labelSmall?.copyWith(
                          color: AppColors.accentSky,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 6,
                          runSpacing: 2,
                          children: [
                            Text(
                              displayName,
                              style: textTheme.titleSmall?.copyWith(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            if (isVerified)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: const BoxDecoration(
                                  color: AppColors.accentSkySurface,
                                  borderRadius: BorderRadius.all(
                                    Radius.circular(6),
                                  ),
                                  border: Border.fromBorderSide(
                                    BorderSide(color: Color(0xFFBAE6FD)),
                                  ),
                                ),
                                child: Text(
                                  'Academic email',
                                  style: textTheme.labelSmall?.copyWith(
                                    color: AppColors.accentSky,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 1),
                        Text(
                          DateTimeHelper.formatRelativeTime(post.createdAt),
                          style: textTheme.labelSmall?.copyWith(
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                post.content,
                style: textTheme.bodyMedium?.copyWith(
                  color: AppColors.textPrimary,
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}