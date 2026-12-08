import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/enums/language_filter_status.dart';
import '../../../courses/domain/entities/note_entity.dart';

/// Summarizes a note after successful publication and full-text indexing.
///
/// The caller must supply a genuinely published and indexed [NoteEntity].
class UploadedNoteSummaryCard extends StatelessWidget {
  const UploadedNoteSummaryCard({super.key, required this.note});

  final NoteEntity note;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final languageCode = note.detectedLanguageCode;
    final isVerifiedEnglish =
        note.languageStatus == LanguageFilterStatus.validEnglish &&
        languageCode == 'en';
    final languageVerdict = switch (note.languageStatus) {
      LanguageFilterStatus.validEnglish when languageCode == 'en' =>
        'English ($languageCode) — Verified',
      LanguageFilterStatus.validEnglish => 'Unverified ($languageCode)',
      LanguageFilterStatus.invalidNonEnglish => 'Blocked ($languageCode)',
      LanguageFilterStatus.insufficientText => 'Insufficient OCR text',
      LanguageFilterStatus.pending => 'Verification pending',
    };
    final details = [
      ('Course', note.courseCode),
      ('Title', note.title),
      ('Week', note.weekLabel),
      ('Source Format', note.fileType.label),
      ('File Size', '${note.fileSizeMB.toStringAsFixed(2)} MB'),
      ('Language Verdict', languageVerdict),
      ('Owner', note.ownerName),
      ('OCR Characters', note.ocrText.characters.length.toString()),
    ];

    return DecoratedBox(
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.all(Radius.circular(16)),
        boxShadow: AppColors.softCardShadows,
      ),
      child: Card(
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        color: AppColors.cardSurface,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
          side: BorderSide(color: AppColors.dividerBorder),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.successSurface,
                border: Border(
                  bottom: BorderSide(
                    color: AppColors.successGreen.withValues(alpha: 0.25),
                  ),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 14,
                ),
                child: Row(
                  children: [
                    const ExcludeSemantics(
                      child: Icon(
                        Icons.verified_rounded,
                        size: 20,
                        color: Color(0xFF065F46),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: Text(
                          'Published & Indexed for Full-Text OCR Search',
                          style: textTheme.titleSmall?.copyWith(
                            color: const Color(0xFF065F46),
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.15,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 6,
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final textScale =
                      MediaQuery.textScalerOf(context).scale(14) / 14;
                  final useColumns = constraints.maxWidth >= 340 * textScale;
                  return DefaultTextStyle.merge(
                    style: textTheme.bodyMedium?.copyWith(
                      color: AppColors.textPrimary,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (var i = 0; i < details.length; i++) ...[
                          if (i > 0)
                            const Divider(
                              height: 1,
                              thickness: 1,
                              color: AppColors.dividerBorder,
                            ),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: 11,
                            ),
                            child: MergeSemantics(
                              child: Flex(
                                direction: useColumns
                                    ? Axis.horizontal
                                    : Axis.vertical,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                spacing: useColumns
                                    ? AppDimensions.spaceSM
                                    : AppDimensions.spaceXXS,
                                children: [
                                  SizedBox(
                                    width: useColumns
                                        ? 124 * textScale
                                        : null,
                                    child: Text(
                                      details[i].$1,
                                      style: textTheme.labelLarge?.copyWith(
                                        color: AppColors.textSecondary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  Builder(
                                    builder: (context) {
                                      final isVerdictRow =
                                          details[i].$1 ==
                                          'Language Verdict';
                                      final isOcrCountRow =
                                          details[i].$1 ==
                                          'OCR Characters';
                                      final valueColor = isVerdictRow
                                          ? (isVerifiedEnglish
                                                ? const Color(0xFF065F46)
                                                : const Color(0xFF991B1B))
                                          : isOcrCountRow
                                          ? AppColors.accentSky
                                          : AppColors.textPrimary;
                                      final valueWidget = Text(
                                        details[i].$2,
                                        style: textTheme.bodyMedium
                                            ?.copyWith(
                                              color: valueColor,
                                              fontWeight:
                                                  (isVerdictRow ||
                                                      isOcrCountRow)
                                                  ? FontWeight.w700
                                                  : FontWeight.w500,
                                            ),
                                      );
                                      return useColumns
                                          ? Expanded(child: valueWidget)
                                          : valueWidget;
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}