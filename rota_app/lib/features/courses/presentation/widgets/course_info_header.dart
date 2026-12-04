/*
 * ============================================================================
 * FILE: lib/features/courses/presentation/widgets/course_info_header.dart
 * OWNER: Developer 2 (UI/UX & Design Lead)
 * PHASE: Phase 2 — Local Data Layer, Cubits, Feature Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Renders the hero course metadata card at the top of `CourseDetailPage`,
 * displaying the course code badge, title, instructor name, department,
 * semester, total verified English notes count, and quick "Upload Note" CTA.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/constants/app_colors.dart`
 * - `lib/core/constants/app_dimensions.dart`
 * - `lib/features/courses/domain/entities/course_entity.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - UI Identity Constraint: Dark Navy Blue & Turquoise pill tags inside a
 *   rounded elevated card.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class CourseInfoHeader extends StatelessWidget`:
 *    - Properties:
 *      - `final CourseEntity course;`
 *      - `final int actualNotesCount;`
 *      - `final VoidCallback onUploadNoteTap;`
 * 2. Layout:
 *    - Top row: Turquoise pill badge with `course.code`, department label, and
 *      `"Semester ${course.semester}"` chip.
 *    - Title: Bold Navy `course.title` and subtitle `"Instructor: ${course.instructorName}"`.
 *    - Bottom stats & action bar: `"$actualNotesCount Verified English Notes"` badge
 *      and compact `"Upload Note"` button invoking `onUploadNoteTap`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [x] Implement `CourseInfoHeader` widget displaying `CourseEntity` metadata and upload shortcut.
 * ============================================================================
 */

import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/widgets/rota_primary_button.dart';
import '../../domain/entities/course_entity.dart';

class CourseInfoHeader extends StatelessWidget {
  const CourseInfoHeader({
    super.key,
    required this.course,
    required this.actualNotesCount,
    required this.onUploadNoteTap,
  });

  final CourseEntity course;
  final int actualNotesCount;
  final VoidCallback onUploadNoteTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final code = course.code.trim();
    final department = course.department.trim();
    final title = course.title.trim();
    final instructor = course.instructorName.trim();
    final noteLabel = actualNotesCount == 1 ? 'Note' : 'Notes';
    final badgeStyle = textTheme.labelLarge?.copyWith(
      color: AppColors.primaryNavy,
      fontWeight: FontWeight.w600,
    );
    final metadata = [
      if (code.isNotEmpty) _badge(code, badgeStyle, AppColors.accentTurquoise),
      if (department.isNotEmpty)
        _badge(department, badgeStyle, AppColors.elevatedSurface),
      if (course.semester > 0)
        _badge(
          'Semester ${course.semester}',
          badgeStyle,
          AppColors.elevatedSurface,
        ),
    ];

    return Card(
      color: AppColors.cardSurface,
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.spaceMD),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (metadata.isNotEmpty) ...[
              Wrap(
                spacing: AppDimensions.spaceXS,
                runSpacing: AppDimensions.spaceXS,
                children: metadata,
              ),
              const SizedBox(height: AppDimensions.spaceSM),
            ],
            if (title.isNotEmpty) ...[
              Semantics(
                container: true,
                header: true,
                child: Text(
                  title,
                  style: textTheme.titleLarge?.copyWith(
                    color: AppColors.primaryNavy,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: AppDimensions.spaceXS),
            ],
            if (instructor.isNotEmpty) ...[
              Text(
                'Instructor: $instructor',
                style: textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: AppDimensions.spaceSM),
            ],
            Wrap(
              spacing: AppDimensions.spaceSM,
              runSpacing: AppDimensions.spaceXS,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                _badge(
                  '$actualNotesCount Verified English $noteLabel',
                  badgeStyle,
                  AppColors.accentTurquoiseSurface,
                ),
                IntrinsicWidth(
                  child: RotaPrimaryButton(
                    label: 'Upload Note',
                    icon: Icons.upload_rounded,
                    onPressed: onUploadNoteTap,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _badge(String label, TextStyle? style, Color backgroundColor) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMD),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.spaceSM,
          vertical: AppDimensions.spaceXXS,
        ),
        child: Text(label, style: style),
      ),
    );
  }
}
