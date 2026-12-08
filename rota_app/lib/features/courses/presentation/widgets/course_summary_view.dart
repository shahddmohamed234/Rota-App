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
          Icons.menu_book_outlined,
          Text(
            summary.isEmpty ? 'No syllabus overview available.' : summary,
            style: bodyStyle?.copyWith(height: 1.5),
          ),
        ),
        _section(
          context,
          'Key Topics Covered',
          Icons.label_outline_rounded,
          topics.isEmpty
              ? Text('No key topics listed.', style: bodyStyle)
              : Wrap(
                  spacing: AppDimensions.spaceXS,
                  runSpacing: AppDimensions.spaceXS,
                  children: [
                    for (final topic in topics)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 6,
                        ),
                        decoration: const BoxDecoration(
                          color: AppColors.accentSkySurface,
                          borderRadius: BorderRadius.all(Radius.circular(8)),
                          border: Border.fromBorderSide(
                            BorderSide(color: Color(0xFFBAE6FD)),
                          ),
                        ),
                        child: Text(
                          topic,
                          style: textTheme.labelMedium?.copyWith(
                            color: AppColors.primaryNavy,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
        ),
        _section(
          context,
          'ROTA Library Coverage',
          Icons.analytics_outlined,
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < statistics.length; i++) ...[
                if (i > 0)
                  const Divider(height: 1, color: AppColors.dividerBorder),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          statistics[i].$1,
                          style: bodyStyle?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppDimensions.spaceSM),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 3,
                        ),
                        decoration: const BoxDecoration(
                          color: AppColors.accentSkySurface,
                          borderRadius: BorderRadius.all(Radius.circular(7)),
                          border: Border.fromBorderSide(
                            BorderSide(color: Color(0xFFBAE6FD)),
                          ),
                        ),
                        child: Text(
                          '${statistics[i].$2}',
                          style: textTheme.labelMedium?.copyWith(
                            color: AppColors.accentSky,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _section(
    BuildContext context,
    String title,
    IconData icon,
    Widget content,
  ) {
    final textTheme = Theme.of(context).textTheme;

    return DecoratedBox(
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.all(Radius.circular(AppDimensions.radiusMD)),
        boxShadow: AppColors.softCardShadows,
      ),
      child: Card(
        elevation: 0,
        color: AppColors.cardSurface,
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(
            Radius.circular(AppDimensions.radiusMD),
          ),
          side: BorderSide(color: AppColors.dividerBorder),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.spaceMD),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, size: 17, color: AppColors.accentSky),
                  const SizedBox(width: AppDimensions.spaceXS),
                  Expanded(
                    child: Semantics(
                      container: true,
                      header: true,
                      child: Text(
                        title,
                        style: textTheme.titleMedium?.copyWith(
                          fontSize: 15.5,
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.25,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppDimensions.spaceSM),
              content,
            ],
          ),
        ),
      ),
    );
  }
}