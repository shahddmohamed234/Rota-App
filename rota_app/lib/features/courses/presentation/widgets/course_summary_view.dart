/*
 * ============================================================================
 * FILE: lib/features/courses/presentation/widgets/course_summary_view.dart
 * OWNER: Developer 2 (UI/UX & Design Lead)
 * PHASE: Phase 2 — Local Data Layer, Cubits, Feature Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Renders the "Course Summary" tab inside `CourseDetailPage`, displaying the
 * course syllabus overview, key academic topics, and aggregate OCR statistics
 * across all verified English lecture notes for that course.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/constants/app_colors.dart`
 * - `lib/core/constants/app_dimensions.dart`
 * - `lib/features/courses/domain/entities/course_entity.dart`
 * - `lib/features/courses/domain/entities/note_entity.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 3 & Rule 5: Summarizes `CourseEntity.summaryDescription`, `keyTopics`,
 *   and verified English note count from `List<NoteEntity>`.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class CourseSummaryView extends StatelessWidget`:
 *    - Properties:
 *      - `final CourseEntity course;`
 *      - `final List<NoteEntity> notes;`
 * 2. Layout:
 *    - Card 1 ("Course Syllabus Overview"): displays `course.summaryDescription`.
 *    - Card 2 ("Key Topics Covered"): `Wrap` of Turquoise-bordered chips for each item in `course.keyTopics`.
 *    - Card 3 ("ROTA Library Coverage"): displays total English notes, total handwritten image notes vs PDF notes, and total applied OCR objection patches.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [x] Implement `CourseSummaryView` displaying syllabus description, topic chips, and note format breakdown.
 * ============================================================================
 */

import 'package:flutter/material.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/enums/note_file_type.dart';
import '../../domain/entities/course_entity.dart';
import '../../domain/entities/note_entity.dart';

class CourseSummaryView extends StatelessWidget {
  const CourseSummaryView({
    super.key,
    required this.course,
    required this.notes,
  });

  static final RegExp _whitespace = RegExp(r'\s+');

  final CourseEntity course;

  /// The complete verified course-note list, before any search filtering.
  final List<NoteEntity> notes;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final bodyStyle = textTheme.bodyMedium?.copyWith(
      color: AppColors.textSecondary,
    );
    final summary = course.summaryDescription.trim();
    final topics = course.keyTopics
        .map((topic) => topic.trim())
        .where((topic) => topic.isNotEmpty)
        .toList();

    final weeks = <String>{};
    var verifiedNotes = 0;
    var handwrittenNotes = 0;
    var pdfNotes = 0;
    var patchedNotes = 0;
    var totalPatches = BigInt.zero;

    for (final note in notes) {
      if (note.courseId != course.id ||
          !note.languageStatus.isAllowedToPublish ||
          note.detectedLanguageCode != AppConfig.requiredLanguageCode) {
        continue;
      }
      verifiedNotes++;
      switch (note.fileType) {
        case NoteFileType.handwrittenImage:
          handwrittenNotes++;
        case NoteFileType.pdfDocument:
          pdfNotes++;
      }

      // Week labels are free text. Count distinct supplied labels without
      // inferring a calendar from them.
      final week = note.weekLabel.trim();
      if (week.isNotEmpty) {
        weeks.add(week.toLowerCase().replaceAll(_whitespace, ' '));
      }
      final patches = note.appliedObjectionPatchesCount;
      if (patches > 0) {
        patchedNotes++;
        totalPatches += BigInt.from(patches);
      }
    }

    final statistics = [
      ('Verified English notes', verifiedNotes),
      ('Distinct lecture-week labels', weeks.length),
      ('Handwritten image notes', handwrittenNotes),
      ('PDF notes', pdfNotes),
      ('Notes with OCR patches', patchedNotes),
      ('Applied OCR objection patches', totalPatches),
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppDimensions.spaceSM,
      children: [
        _section(
          context,
          'Course Syllabus Overview',
          Text(
            summary.isEmpty ? 'No syllabus overview available.' : summary,
            style: bodyStyle,
          ),
        ),
        _section(
          context,
          'Key Topics Covered',
          topics.isEmpty
              ? Text('No key topics listed.', style: bodyStyle)
              : Wrap(
                  spacing: AppDimensions.spaceXS,
                  runSpacing: AppDimensions.spaceXS,
                  children: [
                    for (final topic in topics)
                      DecoratedBox(
                        decoration: const ShapeDecoration(
                          color: AppColors.accentTurquoiseSurface,
                          shape: StadiumBorder(
                            side: BorderSide(color: AppColors.accentTurquoise),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppDimensions.spaceSM,
                            vertical: AppDimensions.spaceXXS,
                          ),
                          child: Text(
                            topic,
                            style: textTheme.labelLarge?.copyWith(
                              color: AppColors.primaryNavy,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
        ),
        _section(
          context,
          'ROTA Library Coverage',
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppDimensions.spaceXS,
            children: [
              for (final (label, count) in statistics)
                Text.rich(
                  TextSpan(
                    text: '$label: ',
                    children: [
                      TextSpan(
                        text: '$count',
                        style: const TextStyle(
                          color: AppColors.primaryNavy,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  style: bodyStyle,
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _section(BuildContext context, String title, Widget content) {
    return Card(
      color: AppColors.cardSurface,
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.spaceMD),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppDimensions.spaceXS,
          children: [
            Semantics(
              container: true,
              header: true,
              child: Text(
                title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.primaryNavy,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            content,
          ],
        ),
      ),
    );
  }
}
