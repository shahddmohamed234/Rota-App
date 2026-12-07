/*
 * ============================================================================
 * FILE: lib/features/note_upload/presentation/widgets/english_filter_status_banner_card.dart
 * OWNER: Developer 2 (UI/UX & Design Lead)
 * PHASE: Phase 2 — Local Data Layer, Cubits, Feature Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Renders the prominent visual verdict card on `EnglishFilterResultPage`
 * displaying whether Google ML Kit Language ID passed (`English Valid` in
 * semantic green) or blocked (`Not Valid — Non-English Note` in semantic red)
 * the uploaded lecture note.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/constants/app_colors.dart`
 * - `lib/core/constants/app_dimensions.dart`
 * - `lib/core/constants/app_strings.dart`
 * - `lib/features/note_upload/domain/entities/ocr_pipeline_result_entity.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 3 (On-Device English Language Filter Gate): Clearly displays the
 *   detected ISO language code (e.g., `'en'` vs `'tr'`), confidence percentage,
 *   extracted OCR snippet preview, and why the note was approved or blocked.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class EnglishFilterStatusBannerCard extends StatelessWidget`:
 *    - Property: `final OcrPipelineResultEntity result;`
 * 2. Layout:
 *    - Rounded card with top colored status header (`AppColors.successGreen` when
 *      `result.isEnglishValid`, `AppColors.errorRed` when blocked).
 *    - Large status icon (`Icons.verified_rounded` vs `Icons.g_translate_rounded` / `Icons.block_rounded`).
 *    - Title: `result.isEnglishValid ? AppStrings.languageValidTitle : AppStrings.languageInvalidTitle`.
 *    - Metadata pills: `"Detected Language: ${result.detectedLanguageCode.toUpperCase()}"`,
 *      `"Confidence: ${(result.languageConfidence * 100).toStringAsFixed(0)}%"`,
 *      `"Pages Processed: ${result.totalPagesProcessed}"`.
 *    - Explanation message (`result.verdictReasonMessage`) and 4-line preview box of `result.extractedOcrText`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [x] Implement `EnglishFilterStatusBannerCard` for both `validEnglish` and `invalidNonEnglish` states.
 * ============================================================================
 */

import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/enums/language_filter_status.dart';
import '../../domain/entities/ocr_pipeline_result_entity.dart';

class EnglishFilterStatusBannerCard extends StatelessWidget {
  const EnglishFilterStatusBannerCard({super.key, required this.result});

  final OcrPipelineResultEntity result;

  static const _previewCharacterLimit = 240;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final (
      title,
      icon,
      headerSurface,
      accentColor,
      headerBorder,
    ) = switch (result.languageStatus) {
      LanguageFilterStatus.validEnglish when result.isEnglishValid => (
        AppStrings.languageValidTitle,
        Icons.verified_rounded,
        AppColors.successSurface,
        const Color(0xFF065F46),
        AppColors.successGreen.withValues(alpha: 0.25),
      ),
      LanguageFilterStatus.pending => (
        'Language Verification Pending',
        Icons.hourglass_top_rounded,
        AppColors.accentTurquoiseSurface,
        const Color(0xFF007A91),
        AppColors.accentTurquoise.withValues(alpha: 0.3),
      ),
      LanguageFilterStatus.insufficientText => (
        'Not Valid — Insufficient OCR Text',
        Icons.block_rounded,
        AppColors.errorSurface,
        const Color(0xFF991B1B),
        AppColors.errorRed.withValues(alpha: 0.25),
      ),
      LanguageFilterStatus.validEnglish ||
      LanguageFilterStatus.invalidNonEnglish => (
        AppStrings.languageInvalidTitle,
        Icons.g_translate_rounded,
        AppColors.errorSurface,
        const Color(0xFF991B1B),
        AppColors.errorRed.withValues(alpha: 0.25),
      ),
    };

    // The same bounded snippet is available to both visual and assistive readers.
    final excerpt = result.extractedOcrText.trim().characters.take(
      _previewCharacterLimit + 1,
    );
    final preview = excerpt.length > _previewCharacterLimit
        ? '${excerpt.take(_previewCharacterLimit)}…'
        : excerpt.isEmpty
        ? 'No OCR text available.'
        : excerpt.toString();

    return Card(
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      color: AppColors.cardSurface,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.dividerBorder),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: headerSurface,
              border: Border(bottom: BorderSide(color: headerBorder)),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
              child: Row(
                children: [
                  ExcludeSemantics(
                    child: Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: AppColors.cardSurface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: headerBorder),
                      ),
                      alignment: Alignment.center,
                      child: Icon(icon, size: 22, color: accentColor),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        title,
                        style: textTheme.titleMedium?.copyWith(
                          color: accentColor,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.25,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: AppDimensions.spaceXS,
                  runSpacing: AppDimensions.spaceXS,
                  children: [
                    for (final label in [
                      'Detected Language: ${result.detectedLanguageCode.toUpperCase()}',
                      'Confidence: ${(result.languageConfidence * 100).toStringAsFixed(0)}%',
                      'Pages Processed: ${result.totalPagesProcessed}',
                    ])
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: AppColors.scaffoldBackground,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.dividerBorder),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          child: Text(
                            label,
                            style: textTheme.labelMedium?.copyWith(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  result.verdictReasonMessage,
                  style: textTheme.bodyMedium?.copyWith(
                    color: AppColors.textPrimary,
                    height: 1.48,
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Divider(
                    height: 1,
                    thickness: 1,
                    color: AppColors.dividerBorder,
                  ),
                ),
                Text(
                  'OCR Text Preview',
                  style: textTheme.labelMedium?.copyWith(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.2,
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.scaffoldBackground,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.dividerBorder),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(
                        preview,
                        maxLines: 4,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodyMedium?.copyWith(
                          color: AppColors.textPrimary,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
