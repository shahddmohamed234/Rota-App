/*
 * ============================================================================
 * FILE: lib/features/note_upload/presentation/widgets/uploaded_note_summary_card.dart
 * OWNER: Developer 2 (UI/UX & Design Lead)
 * PHASE: Phase 2 — Local Data Layer, Cubits, Feature Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Displays a confirmation summary card of the newly published `NoteEntity` on
 * `UploadSuccessPage`, highlighting its course code, week label, file type,
 * file size, English verification badge, and searchable OCR character count.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/constants/app_colors.dart`
 * - `lib/core/constants/app_dimensions.dart`
 * - `lib/features/courses/domain/entities/note_entity.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rules 2, 3, 5: Confirms the published `NoteEntity` is persisted in Hive
 *   with verified English OCR text and ready for full-text search and peer
 *   review.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class UploadedNoteSummaryCard extends StatelessWidget`:
 *    - Property: `final NoteEntity note;`
 * 2. Layout:
 *    - Rounded white card with green `"Published & Indexed for Full-Text OCR Search"` header banner.
 *    - Key-value metadata rows: Course (`note.courseCode`), Title (`note.title`), Week (`note.weekLabel`), Source Format (`note.fileType.label`), File Size (`"${note.fileSizeMB.toStringAsFixed(2)} MB"`), Language Verdict (`"English (en) — Verified"`), and Owner (`note.ownerName`).
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [x] Implement `UploadedNoteSummaryCard` rendering all key `NoteEntity` confirmation details.
 * ============================================================================
 */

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

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ColoredBox(
            color: AppColors.successGreen,
            child: Padding(
              padding: const EdgeInsets.all(AppDimensions.spaceMD),
              child: Semantics(
                header: true,
                child: Text(
                  'Published & Indexed for Full-Text OCR Search',
                  style: textTheme.titleMedium?.copyWith(
                    color: AppColors.primaryNavy,
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppDimensions.spaceMD),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final textScale =
                    MediaQuery.textScalerOf(context).scale(14) / 14;
                final useColumns = constraints.maxWidth >= 360 * textScale;
                return DefaultTextStyle.merge(
                  style: textTheme.bodyMedium?.copyWith(
                    color: AppColors.textPrimary,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final (label, value) in details)
                        Padding(
                          padding: const EdgeInsets.only(
                            bottom: AppDimensions.spaceXS,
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
                                  width: useColumns ? 120 * textScale : null,
                                  child: Text(
                                    label,
                                    style: textTheme.labelLarge?.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ),
                                if (useColumns)
                                  Expanded(child: Text(value))
                                else
                                  Text(value),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
