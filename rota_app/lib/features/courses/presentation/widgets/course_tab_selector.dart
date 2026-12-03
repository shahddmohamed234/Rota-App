/*
 * ============================================================================
 * FILE: lib/features/courses/presentation/widgets/course_tab_selector.dart
 * OWNER: Developer 2 (UI/UX & Design Lead)
 * PHASE: Phase 2 — Local Data Layer, Cubits, Feature Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Renders the 3-segment custom pill tab selector (`Lecture Notes`, `Summary`,
 * `Discussions`) on `CourseDetailPage`.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/constants/app_colors.dart`
 * - `lib/core/constants/app_dimensions.dart`
 * - `lib/features/courses/presentation/cubit/course_detail_state.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - UI Identity Constraint: Dark Navy Blue active tab pill with white text and
 *   Turquoise count badges.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class CourseTabSelector extends StatelessWidget`:
 *    - Properties:
 *      - `final CourseDetailTab activeTab;`
 *      - `final int notesCount;`
 *      - `final int discussionsCount;`
 *      - `final ValueChanged<CourseDetailTab> onTabSelected;`
 * 2. Layout:
 *    - Rounded `AppColors.elevatedSurface` container holding 3 equal-width
 *      animated segment buttons for `CourseDetailTab.lectureNotes`,
 *      `CourseDetailTab.summary`, and `CourseDetailTab.discussions`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [x] Implement `CourseTabSelector` switching between `CourseDetailTab` values.
 * ============================================================================
 */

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
    final textStyle = Theme.of(context).textTheme.labelLarge;
    final fontSize = textStyle?.fontSize ?? 14;
    final scaledFontSize = MediaQuery.textScalerOf(context).scale(fontSize);
    final tabs = [
      _segment(
        CourseDetailTab.lectureNotes,
        'Lecture Notes',
        notesCount,
        'note',
      ),
      _segment(CourseDetailTab.summary, 'Summary', null, null),
      _segment(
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
        decoration: BoxDecoration(
          color: AppColors.elevatedSurface,
          borderRadius: BorderRadius.circular(AppDimensions.radiusMD),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.spaceXXS),
          child: FocusTraversalGroup(
            child: LayoutBuilder(
              builder: (context, constraints) {
                // Give each label and badge the full width when text needs it.
                final horizontal =
                    constraints.hasBoundedWidth &&
                    constraints.maxWidth >= 300 * scaledFontSize / fontSize;
                if (!horizontal) {
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: constraints.hasBoundedWidth
                        ? CrossAxisAlignment.stretch
                        : CrossAxisAlignment.center,
                    spacing: AppDimensions.spaceXXS,
                    children: tabs,
                  );
                }
                return IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: AppDimensions.spaceXXS,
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
    CourseDetailTab tab,
    String label,
    int? count,
    String? countNoun,
  ) {
    final selected = activeTab == tab;
    final foreground = selected ? AppColors.textOnNavy : AppColors.primaryNavy;
    const shape = StadiumBorder();

    return MergeSemantics(
      child: AnimatedContainer(
        duration: kThemeChangeDuration,
        decoration: ShapeDecoration(
          color: selected ? AppColors.primaryNavy : Colors.transparent,
          shape: shape,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            customBorder: shape,
            focusColor: selected ? Colors.white24 : Colors.black12,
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
                    minHeight: kMinInteractiveDimension,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(AppDimensions.spaceXS),
                    child: Center(
                      child: Wrap(
                        spacing: AppDimensions.spaceXXS,
                        runSpacing: AppDimensions.spaceXXS,
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (selected)
                            Icon(
                              Icons.check_rounded,
                              size: AppDimensions.iconSM,
                              color: foreground,
                            ),
                          Text(
                            label,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: foreground,
                              fontWeight: selected
                                  ? FontWeight.bold
                                  : FontWeight.w500,
                            ),
                          ),
                          if (count != null)
                            DecoratedBox(
                              decoration: const ShapeDecoration(
                                color: AppColors.accentTurquoise,
                                shape: StadiumBorder(),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppDimensions.spaceXS,
                                  vertical: AppDimensions.spaceXXS,
                                ),
                                child: Text(
                                  count > 999 ? '999+' : '$count',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: AppColors.primaryNavy,
                                    fontWeight: FontWeight.bold,
                                  ),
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
