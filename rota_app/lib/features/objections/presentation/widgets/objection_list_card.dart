/*
 * ============================================================================
 * FILE: lib/features/objections/presentation/widgets/objection_list_card.dart
 * OWNER: Developer 2 (UI/UX & Design Lead)
 * PHASE: Phase 2 — Local Data Layer, Cubits, Feature Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Renders a rounded summary card for an `ObjectionEntity` inside
 * `ObjectionsHubPage`, showing the course code, note title, `ObjectionStatusBadge`,
 * compact red-to-green snippet diff preview, submitter vs Note Owner badges,
 * and an `"Action Required (You are Note Owner)"` highlight when applicable.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/constants/app_colors.dart`
 * - `lib/core/constants/app_dimensions.dart`
 * - `lib/core/utils/date_time_helper.dart`
 * - `lib/features/objections/domain/entities/objection_entity.dart`
 * - `lib/features/objections/presentation/widgets/objection_status_badge.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 4 (Human-in-the-Loop OCR Objections & Note Owner Approval): Clearly
 *   distinguishes objections where the logged-in student is the **Note Owner**
 *   (and can Approve/Reject) vs objections where they are the **Submitter** or
 *   a general peer viewer.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class ObjectionListCard extends StatelessWidget`:
 *    - Properties:
 *      - `final ObjectionEntity objection;`
 *      - `final String currentUserId;`
 *      - `final VoidCallback onTap;`
 * 2. Layout:
 *    - Top Row: `objection.courseCode` Navy badge, `Expanded(child: Text(objection.noteTitle))`, and `ObjectionStatusBadge(status: objection.status)`.
 *    - Role Banner (if `objection.canBeReviewedBy(currentUserId)`): Turquoise highlight strip `"You are the Note Owner • Tap to Approve & Patch or Reject"`.
 *    - Inline Diff Box: Strikethrough red `objection.erroneousSnippet` -> Arrow -> Bold green `objection.proposedCorrection`.
 *    - Footer Row: `"Submitted by ${objection.submitterName}"`, `"Owner: ${objection.noteOwnerName}"`, and relative date (`DateTimeHelper.formatRelativeTime(objection.createdAt)`).
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [x] Implement `ObjectionListCard` with role highlight and compact diff preview.
 * ============================================================================
 */

import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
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

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final courseBadge = DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.primaryNavy,
        borderRadius: BorderRadius.circular(AppDimensions.radiusPill),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.spaceXS,
          vertical: AppDimensions.spaceXXS,
        ),
        child: Text(
          objection.courseCode,
          style: textTheme.labelMedium?.copyWith(color: AppColors.textOnNavy),
        ),
      ),
    );
    final title = Text(objection.noteTitle, style: textTheme.titleMedium);
    final statusBadge = ObjectionStatusBadge(status: objection.status);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppDimensions.spaceMD),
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
                        Wrap(
                          spacing: AppDimensions.spaceXS,
                          runSpacing: AppDimensions.spaceXS,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [courseBadge, statusBadge],
                        ),
                        const SizedBox(height: AppDimensions.spaceXS),
                        title,
                      ],
                    );
                  },
                ),
                if (objection.canBeReviewedBy(currentUserId)) ...[
                  const SizedBox(height: AppDimensions.spaceSM),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppDimensions.spaceXS),
                    decoration: BoxDecoration(
                      color: AppColors.accentTurquoiseSurface,
                      borderRadius: BorderRadius.circular(
                        AppDimensions.radiusSM,
                      ),
                    ),
                    child: Text(
                      'You are the Note Owner • Tap to Approve & Patch or Reject',
                      style: textTheme.labelMedium?.copyWith(
                        color: AppColors.primaryNavy,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: AppDimensions.spaceSM),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final before = _SnippetPreview(
                      label: 'Before',
                      snippet: objection.erroneousSnippet,
                      background: AppColors.diffRemovedBg,
                      style: const TextStyle(
                        decoration: TextDecoration.lineThrough,
                      ),
                    );
                    final after = _SnippetPreview(
                      label: 'After',
                      snippet: objection.proposedCorrection,
                      background: AppColors.diffAddedBg,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    );
                    final scale =
                        MediaQuery.textScalerOf(context).scale(14) / 14;
                    if (constraints.maxWidth < 480 * scale) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: AppDimensions.spaceXS,
                        children: [before, after],
                      );
                    }
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: AppDimensions.spaceXS,
                      children: [
                        Expanded(child: before),
                        const ExcludeSemantics(
                          child: Icon(
                            Icons.arrow_forward_rounded,
                            size: AppDimensions.iconSM,
                          ),
                        ),
                        Expanded(child: after),
                      ],
                    );
                  },
                ),
                const SizedBox(height: AppDimensions.spaceSM),
                DefaultTextStyle.merge(
                  style: textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                  child: Wrap(
                    spacing: AppDimensions.spaceSM,
                    runSpacing: AppDimensions.spaceXXS,
                    children: [
                      Text('Submitted by ${objection.submitterName}'),
                      Text('Owner: ${objection.noteOwnerName}'),
                      Text(
                        DateTimeHelper.formatRelativeTime(objection.createdAt),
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

class _SnippetPreview extends StatelessWidget {
  const _SnippetPreview({
    required this.label,
    required this.snippet,
    required this.background,
    required this.style,
  });

  final String label;
  final String snippet;
  final Color background;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    const previewLimit = 120;
    final excerpt = snippet.characters.take(previewLimit + 1);
    final preview = excerpt.length > previewLimit
        ? '${excerpt.take(previewLimit)}…'
        : snippet;
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(AppDimensions.spaceXS),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppDimensions.radiusSM),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: textTheme.labelMedium?.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
          Text(
            preview,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: textTheme.bodySmall
                ?.merge(style)
                .copyWith(color: AppColors.textPrimary),
          ),
        ],
      ),
    );
  }
}
