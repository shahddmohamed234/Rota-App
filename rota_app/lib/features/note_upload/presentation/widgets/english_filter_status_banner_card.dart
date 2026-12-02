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
    final (title, icon, headerColor) = switch (result.languageStatus) {
      LanguageFilterStatus.validEnglish when result.isEnglishValid => (
        AppStrings.languageValidTitle,
        Icons.verified_rounded,
        AppColors.successGreen,
      ),
      LanguageFilterStatus.pending => (
        'Language Verification Pending',
        Icons.hourglass_top_rounded,
        AppColors.accentTurquoiseSurface,
      ),
      LanguageFilterStatus.insufficientText => (
        'Not Valid — Insufficient OCR Text',
        Icons.block_rounded,
        AppColors.errorRed,
      ),
      LanguageFilterStatus.validEnglish ||
      LanguageFilterStatus.invalidNonEnglish => (
        AppStrings.languageInvalidTitle,
        Icons.g_translate_rounded,
        AppColors.errorRed,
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
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ColoredBox(
            color: headerColor,
            child: Padding(
              padding: const EdgeInsets.all(AppDimensions.spaceMD),
              child: Wrap(
                spacing: AppDimensions.spaceSM,
                runSpacing: AppDimensions.spaceXS,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  ExcludeSemantics(
                    child: Icon(
                      icon,
                      size: AppDimensions.iconLG,
                      color: AppColors.primaryNavy,
                    ),
                  ),
                  Semantics(
                    header: true,
                    child: Text(
                      title,
                      style: textTheme.titleLarge?.copyWith(
                        color: AppColors.primaryNavy,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppDimensions.spaceMD),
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
                          color: AppColors.elevatedSurface,
                          borderRadius: BorderRadius.circular(
                            AppDimensions.radiusPill,
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppDimensions.spaceSM,
                            vertical: AppDimensions.spaceXXS,
                          ),
                          child: Text(
                            label,
                            style: textTheme.labelMedium?.copyWith(
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: AppDimensions.spaceSM),
                Text(
                  result.verdictReasonMessage,
                  style: textTheme.bodyMedium?.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: AppDimensions.spaceMD),
                Text(
                  'OCR Text Preview',
                  style: textTheme.titleSmall?.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: AppDimensions.spaceXS),
                SizedBox(
                  width: double.infinity,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.elevatedSurface,
                      borderRadius: BorderRadius.circular(
                        AppDimensions.radiusSM,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(AppDimensions.spaceSM),
                      child: Text(
                        preview,
                        maxLines: 4,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodyMedium?.copyWith(
                          color: AppColors.textPrimary,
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
