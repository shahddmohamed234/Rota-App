import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/enums/objection_status.dart';
import '../../../../core/utils/date_time_helper.dart';
import '../../domain/entities/objection_entity.dart';
import 'objection_status_badge.dart';

class ObjectionListCard extends StatelessWidget {
  const ObjectionListCard({
    super.key,
    required this.objection,
    required this.currentUserId,
    required this.onTap,
  });

  final ObjectionEntity objection;
  final String currentUserId;
  final VoidCallback onTap;

  static const Color _removedText = Color(0xFF991B1B);
  static const Color _addedText = Color(0xFF065F46);

  Color _statusAccent(ObjectionStatus status) {
    return switch (status) {
      ObjectionStatus.inReview => AppColors.warningAmber,
      ObjectionStatus.resolved => AppColors.successGreen,
      ObjectionStatus.rejected => AppColors.errorRed,
    };
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final statusAccent = _statusAccent(objection.status);

    final courseBadge = Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
      decoration: BoxDecoration(
        color: AppColors.accentSkySurface,
        borderRadius: const BorderRadius.all(Radius.circular(7)),
        border: Border.all(color: const Color(0xFFBAE6FD)),
      ),
      child: Text(
        objection.courseCode,
        style: textTheme.labelSmall?.copyWith(
          color: AppColors.accentSky,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.25,
        ),
      ),
    );
    final title = Text(
      objection.noteTitle,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: textTheme.titleMedium?.copyWith(
        fontSize: 15.5,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.2,
        height: 1.28,
        color: AppColors.textPrimary,
      ),
    );
    final statusBadge = ObjectionStatusBadge(status: objection.status);

    return DecoratedBox(
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.all(Radius.circular(16)),
        boxShadow: AppColors.softCardShadows,
      ),
      child: Card(
        margin: EdgeInsets.zero,
        color: AppColors.cardSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        clipBehavior: Clip.antiAlias,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
          side: BorderSide(color: AppColors.dividerBorder),
        ),
        child: Semantics(
          button: true,
          child: InkWell(
            onTap: onTap,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(height: 4, color: statusAccent),
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final textScale =
                              MediaQuery.textScalerOf(context).scale(14) / 14;
                          if (constraints.maxWidth >= 480 * textScale) {
                            return Row(
                              children: [
                                Flexible(child: courseBadge),
                                const SizedBox(width: AppDimensions.spaceXS),
                                Expanded(flex: 2, child: title),
                                const SizedBox(width: AppDimensions.spaceXS),
                                Flexible(child: statusBadge),
                              ],
                            );
                          }

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  courseBadge,
                                  const SizedBox(width: AppDimensions.spaceXS),
                                  Expanded(
                                    child: Align(
                                      alignment: AlignmentDirectional.centerEnd,
                                      child: statusBadge,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              title,
                            ],
                          );
                        },
                      ),
                      if (objection.canBeReviewedBy(currentUserId)) ...[
                        const SizedBox(height: 9),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.accentSkySurface.withValues(
                              alpha: 0.75,
                            ),
                            borderRadius: const BorderRadius.all(
                              Radius.circular(9),
                            ),
                            border: Border.all(
                              color: const Color(0xFFBAE6FD),
                            ),
                          ),
                          child: Row(
                            children: [
                              const ExcludeSemantics(
                                child: Icon(
                                  Icons.auto_fix_high_rounded,
                                  size: 14,
                                  color: AppColors.accentSky,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  'You are the Note Owner • Tap to Approve & Patch or Reject',
                                  style: textTheme.labelSmall?.copyWith(
                                    fontSize: 12,
                                    color: AppColors.accentSky,
                                    fontWeight: FontWeight.w600,
                                    height: 1.3,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: const BorderRadius.all(
                          Radius.circular(9),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _SnippetRow(
                              label: 'Before',
                              snippet: objection.erroneousSnippet,
                              background: AppColors.diffRemovedBg.withValues(
                                alpha: 0.52,
                              ),
                              accentColor: _removedText,
                              style: const TextStyle(
                                decoration: TextDecoration.lineThrough,
                                decorationColor: _removedText,
                              ),
                            ),
                            const Divider(
                              height: 1,
                              thickness: 1,
                              color: AppColors.dividerBorder,
                            ),
                            _SnippetRow(
                              label: 'After',
                              snippet: objection.proposedCorrection,
                              background: AppColors.diffAddedBg.withValues(
                                alpha: 0.52,
                              ),
                              accentColor: _addedText,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      DefaultTextStyle.merge(
                        style: textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                        child: Wrap(
                          spacing: 6,
                          runSpacing: 3,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text('Submitted by ${objection.submitterName}'),
                            const Text(
                              '•',
                              style: TextStyle(color: AppColors.textMuted),
                            ),
                            Text('Owner: ${objection.noteOwnerName}'),
                            const Text(
                              '•',
                              style: TextStyle(color: AppColors.textMuted),
                            ),
                            Text(
                              DateTimeHelper.formatRelativeTime(
                                objection.createdAt,
                              ),
                              style: textTheme.bodySmall?.copyWith(
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SnippetRow extends StatelessWidget {
  const _SnippetRow({
    required this.label,
    required this.snippet,
    required this.background,
    required this.accentColor,
    required this.style,
  });

  final String label;
  final String snippet;
  final Color background;
  final Color accentColor;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    const previewLimit = 120;
    final excerpt = snippet.characters.take(previewLimit + 1);
    final preview = excerpt.length > previewLimit
        ? '${excerpt.take(previewLimit)}…'
        : snippet;
    final textTheme = Theme.of(context).textTheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        border: Border(left: BorderSide(color: accentColor, width: 3)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            SizedBox(
              width: 46,
              child: Text(
                label.toUpperCase(),
                style: textTheme.labelSmall?.copyWith(
                  fontSize: 10,
                  color: accentColor,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.4,
                ),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                preview,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodySmall
                    ?.merge(style)
                    .copyWith(color: AppColors.textPrimary, height: 1.35),
              ),
            ),
          ],
        ),
      ),
    );
  }
}