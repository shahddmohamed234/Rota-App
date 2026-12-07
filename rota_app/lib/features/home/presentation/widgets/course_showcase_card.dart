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

  _CoursePalette _paletteFor(CourseEntity course) {
    final String key = '${course.code} ${course.department}'.toUpperCase();
    if (key.contains('MATH')) {
      return const _CoursePalette(
        accent: Color(0xFFD97706),
        surface: Color(0xFFFEF3C7),
        border: Color(0xFFFDE68A),
      );
    }
    if (key.contains('AI') ||
        key.contains('COMP305') ||
        key.contains('MACHINE')) {
      return const _CoursePalette(
        accent: Color(0xFF059669),
        surface: Color(0xFFD1FAE5),
        border: Color(0xFFA7F3D0),
      );
    }
    if (key.contains('SOFTWARE') || key.contains('COMP301')) {
      return const _CoursePalette(
        accent: AppColors.accentSky,
        surface: AppColors.accentSkySurface,
        border: Color(0xFFBAE6FD),
      );
    }
    if (key.contains('COMP302') || key.contains('OPERATING')) {
      return const _CoursePalette(
        accent: Color(0xFF4F46E5),
        surface: Color(0xFFE0E7FF),
        border: Color(0xFFC7D2FE),
      );
    }

    const List<_CoursePalette> fallbackPalettes = <_CoursePalette>[
      _CoursePalette(
        accent: AppColors.accentSky,
        surface: AppColors.accentSkySurface,
        border: Color(0xFFBAE6FD),
      ),
      _CoursePalette(
        accent: Color(0xFF0F766E),
        surface: Color(0xFFCCFBF1),
        border: Color(0xFF99F6E4),
      ),
      _CoursePalette(
        accent: Color(0xFF4F46E5),
        surface: Color(0xFFE0E7FF),
        border: Color(0xFFC7D2FE),
      ),
      _CoursePalette(
        accent: Color(0xFFD97706),
        surface: Color(0xFFFEF3C7),
        border: Color(0xFFFDE68A),
      ),
    ];

    final int hash = course.code.codeUnits.fold<int>(0, (int a, int b) => a + b);
    return fallbackPalettes[hash % fallbackPalettes.length];
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final palette = _paletteFor(course);
    final notesLabel = course.notesCount == 1
        ? '1 English Note'
        : '${course.notesCount} English Notes';

    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          height: 4,
          color: palette.accent,
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppDimensions.spaceMD,
            14,
            AppDimensions.spaceMD,
            AppDimensions.spaceMD,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: palette.surface,
                      borderRadius: const BorderRadius.all(Radius.circular(8)),
                      border: Border.all(color: palette.border),
                    ),
                    child: Text(
                      course.code,
                      style: textTheme.labelMedium?.copyWith(
                        color: palette.accent,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppDimensions.spaceXS),
                  Expanded(
                    child: Text(
                      'Sem ${course.semester}',
                      textAlign: TextAlign.end,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.labelMedium?.copyWith(
                        color: AppColors.textMuted,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                course.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: textTheme.titleMedium?.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.25,
                  height: 1.28,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                course.instructorName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 12),
              const Divider(height: 1, color: AppColors.dividerBorder),
              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(
                    Icons.description_outlined,
                    size: 15,
                    color: palette.accent,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      notesLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.labelMedium?.copyWith(
                        color: AppColors.primaryNavy,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppDimensions.spaceXXS),
                  Icon(
                    Icons.arrow_forward_rounded,
                    size: 15,
                    color: palette.accent,
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );

    return SizedBox(
      width: 236,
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

class _CoursePalette {
  const _CoursePalette({
    required this.accent,
    required this.surface,
    required this.border,
  });

  final Color accent;
  final Color surface;
  final Color border;
}