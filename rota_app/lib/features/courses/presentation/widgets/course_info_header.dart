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

  static const Color _accentTeal = Color(0xFF007A91);

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final code = course.code.trim();
    final department = course.department.trim();
    final title = course.title.trim();
    final instructor = course.instructorName.trim();
    final noteLabel = actualNotesCount == 1 ? 'Note' : 'Notes';
    final inlineMetadata = [
      if (department.isNotEmpty) department,
      if (course.semester > 0) 'Semester ${course.semester}',
    ].join(' • ');

    return Card(
      color: AppColors.cardSurface,
      surfaceTintColor: Colors.transparent,
      margin: EdgeInsets.zero,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(AppDimensions.radiusMD)),
        side: BorderSide(color: AppColors.dividerBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (code.isNotEmpty || inlineMetadata.isNotEmpty) ...[
              Row(
                children: [
                  if (code.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 3.5,
                      ),
                      decoration: const BoxDecoration(
                        color: AppColors.accentTurquoiseSurface,
                        borderRadius: BorderRadius.all(Radius.circular(7)),
                      ),
                      child: Text(
                        code,
                        style: textTheme.labelSmall?.copyWith(
                          color: _accentTeal,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                  if (code.isNotEmpty && inlineMetadata.isNotEmpty)
                    const SizedBox(width: 10),
                  if (inlineMetadata.isNotEmpty)
                    Expanded(
                      child: Text(
                        inlineMetadata,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall?.copyWith(
                          color: AppColors.textMuted,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
            ],
            if (title.isNotEmpty) ...[
              Semantics(
                container: true,
                header: true,
                child: Text(
                  title,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleLarge?.copyWith(
                    fontSize: 18.5,
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.35,
                    height: 1.24,
                  ),
                ),
              ),
              const SizedBox(height: 5),
            ],
            if (instructor.isNotEmpty) ...[
              Row(
                children: [
                  const Icon(
                    Icons.person_outline_rounded,
                    size: 15,
                    color: AppColors.textMuted,
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      'Instructor: $instructor',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall?.copyWith(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
            ],
            const Divider(height: 1, color: AppColors.dividerBorder),
            const SizedBox(height: 10),
            Wrap(
              spacing: AppDimensions.spaceSM,
              runSpacing: AppDimensions.spaceXS,
              crossAxisAlignment: WrapCrossAlignment.center,
              alignment: WrapAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.description_outlined,
                      size: 16,
                      color: _accentTeal,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '$actualNotesCount Verified English $noteLabel',
                      style: textTheme.labelMedium?.copyWith(
                        color: AppColors.primaryNavy,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                FilledButton.icon(
                  onPressed: onUploadNoteTap,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primaryNavy,
                    foregroundColor: AppColors.textOnNavy,
                    minimumSize: const Size(0, 38),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 13,
                      vertical: 6,
                    ),
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.all(Radius.circular(10)),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  icon: const Icon(Icons.upload_rounded, size: 16),
                  label: const Text('Upload Note'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
