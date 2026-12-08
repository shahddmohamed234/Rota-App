import 'dart:ui' show SemanticsRole;

import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../cubit/course_detail_state.dart';

class CourseTabSelector extends StatelessWidget {
  const CourseTabSelector({
    super.key,
    required this.activeTab,
    required this.notesCount,
    required this.discussionsCount,
    required this.onTabSelected,
  });

  final CourseDetailTab activeTab;
  final int notesCount;
  final int discussionsCount;
  final ValueChanged<CourseDetailTab> onTabSelected;

  @override
  Widget build(BuildContext context) {
    final textStyle = Theme.of(context).textTheme.labelMedium;
    final fontSize = textStyle?.fontSize ?? 12;
    final scaledFontSize = MediaQuery.textScalerOf(context).scale(fontSize);
    final tabs = [
      _segment(
        context,
        CourseDetailTab.lectureNotes,
        'Lecture Notes',
        notesCount,
        'note',
      ),
      _segment(context, CourseDetailTab.summary, 'Summary', null, null),
      _segment(
        context,
        CourseDetailTab.discussions,
        'Discussions',
        discussionsCount,
        'discussion',
      ),
    ];

    return Semantics(
      role: SemanticsRole.tabBar,
      container: true,
      explicitChildNodes: true,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          color: AppColors.elevatedSurface,
          borderRadius: BorderRadius.all(Radius.circular(12)),
          border: Border.fromBorderSide(
            BorderSide(color: AppColors.dividerBorder),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: FocusTraversalGroup(
            child: LayoutBuilder(
              builder: (context, constraints) {
                // Give each label and badge the full width when text needs it.
                final horizontal =
                    constraints.hasBoundedWidth &&
                    constraints.maxWidth >= 290 * scaledFontSize / fontSize;
                if (!horizontal) {
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: constraints.hasBoundedWidth
                        ? CrossAxisAlignment.stretch
                        : CrossAxisAlignment.center,
                    spacing: 4,
                    children: tabs,
                  );
                }
                return IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 4,
                    children: [for (final tab in tabs) Expanded(child: tab)],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _segment(
    BuildContext context,
    CourseDetailTab tab,
    String label,
    int? count,
    String? countNoun,
  ) {
    final selected = activeTab == tab;
    final textTheme = Theme.of(context).textTheme;
    final foreground = selected
        ? AppColors.primaryNavy
        : AppColors.textSecondary;
    const shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(9)),
    );

    return MergeSemantics(
      child: AnimatedContainer(
        duration: kThemeChangeDuration,
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          color: selected ? AppColors.cardSurface : Colors.transparent,
          borderRadius: const BorderRadius.all(Radius.circular(9)),
          border: Border.all(
            color: selected ? const Color(0xFFBAE6FD) : Colors.transparent,
          ),
          boxShadow: selected ? AppColors.softCardShadows : const <BoxShadow>[],
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            customBorder: shape,
            onTap: () => onTabSelected(tab),
            child: Semantics(
              role: SemanticsRole.tab,
              selected: selected,
              label: label,
              value: count == null
                  ? null
                  : '$count $countNoun${count == 1 ? '' : 's'}',
              child: ExcludeSemantics(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minWidth: kMinInteractiveDimension,
                    minHeight: 40,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimensions.spaceXS,
                      vertical: 7,
                    ),
                    child: Center(
                      child: Wrap(
                        spacing: 5,
                        runSpacing: 2,
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            label,
                            textAlign: TextAlign.center,
                            style: textTheme.labelMedium?.copyWith(
                              fontSize: 12.5,
                              color: foreground,
                              fontWeight: selected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                          ),
                          if (count != null)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 1.5,
                              ),
                              decoration: BoxDecoration(
                                color: selected
                                    ? AppColors.accentSkySurface
                                    : AppColors.dividerBorder.withValues(
                                        alpha: 0.7,
                                      ),
                                borderRadius: const BorderRadius.all(
                                  Radius.circular(AppDimensions.radiusPill),
                                ),
                                border: selected
                                    ? Border.all(
                                        color: const Color(0xFFBAE6FD),
                                      )
                                    : null,
                              ),
                              child: Text(
                                count > 999 ? '999+' : '$count',
                                textAlign: TextAlign.center,
                                style: textTheme.labelSmall?.copyWith(
                                  fontSize: 11,
                                  color: selected
                                      ? AppColors.accentSky
                                      : AppColors.textSecondary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}