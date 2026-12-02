/*
 * ============================================================================
 * FILE: lib/features/home/presentation/widgets/course_showcase_card.dart
 * OWNER: Developer 2 (UI/UX & Design Lead)
 * PHASE: Phase 2 — Local Data Layer, Cubits, Feature Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Horizontal carousel card on `HomeDashboardPage` showcasing a university
 * `CourseEntity` with its course code pill, title, instructor, and verified
 * English note count.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/constants/app_colors.dart`
 * - `lib/core/constants/app_dimensions.dart`
 * - `lib/features/courses/domain/entities/course_entity.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - UI Identity Constraint & Rule 5: Uses Dark Navy Blue & Turquoise accent
 *   cards bound directly to `CourseEntity`.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class CourseShowcaseCard extends StatelessWidget`:
 *    - Properties:
 *      - `final CourseEntity course;`
 *      - `final VoidCallback onTap;`
 * 2. Layout:
 *    - Fixed-width (`220.0`) rounded white card with a top Dark Navy Blue banner
 *      strip containing `course.code` and `"Sem ${course.semester}"`, bold
 *      2-line `course.title`, muted `course.instructorName`, and bottom
 *      Turquoise badge `"${course.notesCount} English Notes"`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `CourseShowcaseCard` widget for the horizontal course list on Home.
 * ============================================================================
 */

import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../courses/domain/entities/course_entity.dart';

class CourseShowcaseCard extends StatelessWidget {
  const CourseShowcaseCard({
    super.key,
    required this.course,
    required this.onTap,
  });

  final CourseEntity course;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final headerStyle = textTheme.labelMedium?.copyWith(
      color: AppColors.textOnNavy,
    );
    final notesLabel = '${course.notesCount} English Notes';

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Ink(
          color: AppColors.primaryNavy,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.spaceMD,
              vertical: AppDimensions.spaceXS,
            ),
            child: Wrap(
              spacing: AppDimensions.spaceXS,
              runSpacing: AppDimensions.spaceXXS,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                DecoratedBox(
                  decoration: const BoxDecoration(
                    color: AppColors.accentTurquoiseSurface,
                    borderRadius: BorderRadius.all(
                      Radius.circular(AppDimensions.radiusPill),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimensions.spaceXS,
                      vertical: AppDimensions.spaceXXS,
                    ),
                    child: Text(
                      course.code,
                      style: textTheme.labelMedium?.copyWith(
                        color: AppColors.primaryNavy,
                      ),
                    ),
                  ),
                ),
                Text('Sem ${course.semester}', style: headerStyle),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(AppDimensions.spaceMD),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                course.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: textTheme.titleMedium?.copyWith(
                  color: AppColors.primaryNavy,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: AppDimensions.spaceXXS),
              Text(
                course.instructorName,
                style: textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: AppDimensions.spaceSM),
              DecoratedBox(
                decoration: const BoxDecoration(
                  color: AppColors.accentTurquoiseSurface,
                  borderRadius: BorderRadius.all(
                    Radius.circular(AppDimensions.radiusPill),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.spaceXS,
                    vertical: AppDimensions.spaceXXS,
                  ),
                  child: Text(
                    notesLabel,
                    style: textTheme.labelMedium?.copyWith(
                      color: AppColors.primaryNavy,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );

    return SizedBox(
      width: 220,
      child: Card(
        margin: EdgeInsets.zero,
        color: AppColors.cardSurface,
        surfaceTintColor: Colors.transparent,
        clipBehavior: Clip.antiAlias,
        semanticContainer: false,
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            primary: false,
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.minHeight),
              child: Material(
                type: MaterialType.transparency,
                child: MergeSemantics(
                  child: Semantics(
                    button: true,
                    child: InkWell(onTap: onTap, child: content),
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
