/*
 * ============================================================================
 * FILE: lib/features/note_upload/presentation/widgets/ocr_progress_indicator_card.dart
 * OWNER: Developer 2 (UI/UX & Design Lead)
 * PHASE: Phase 2 — Local Data Layer, Cubits, Feature Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Renders the animated 3-stage pipeline progress card on `OcrProcessingPage`
 * visualizing:
 * 1) `pdfx` PDF-to-Image / Handwritten Image preparation,
 * 2) On-device Google ML Kit Text Recognition (OCR), and
 * 3) On-device Google ML Kit English Language Identification gate.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/constants/app_colors.dart`
 * - `lib/core/constants/app_dimensions.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rules 2 & 3 Pipeline Transparency: Visualizes each on-device AI stage and
 *   percentage progress.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class OcrProgressIndicatorCard extends StatelessWidget`:
 *    - Properties:
 *      - `final String stageLabel;`
 *      - `final double progress;` (0.0 to 1.0)
 *      - `final bool isPdfSource;`
 * 2. Layout:
 *    - Rounded white card with circular progress indicator (`progress`), bold
 *      percentage label (`"${(progress * 100).toInt()}%"`), `stageLabel`, and a
 *      3-stage list highlighting the estimated current stage at `0.30`, `0.70`, and `0.95`.
 *      - Step 1: `isPdfSource ? 'Rasterizing PDF pages to images (pdfx)' : 'Preparing handwritten image'`
 *      - Step 2: `'Extracting text with Google ML Kit OCR'`
 *      - Step 3: `'Verifying English language (ML Kit Language ID)'`
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [x] Implement `OcrProgressIndicatorCard` with a 3-stage pipeline list and progress indicator.
 * ============================================================================
 */

import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';

class OcrProgressIndicatorCard extends StatelessWidget {
  const OcrProgressIndicatorCard({
    super.key,
    required this.stageLabel,
    required this.progress,
    required this.isPdfSource,
  });

  final String stageLabel;
  final double progress;
  final bool isPdfSource;

  @override
  Widget build(BuildContext context) {
    final valid = progress.isFinite && progress >= 0 && progress <= 1;
    final finished = valid && progress == 1;
    final estimatedStage = switch (progress) {
      _ when !valid || finished => null,
      >= 0.95 => 2,
      >= 0.70 => 1,
      >= 0.30 => 0,
      _ => null,
    };
    final percent = valid ? '${(progress * 100).toInt()}%' : '—';
    final title = finished
        ? 'Processing complete'
        : stageLabel.trim().isEmpty
        ? 'Processing lecture note'
        : stageLabel;
    final stages = [
      isPdfSource
          ? 'Rasterizing PDF pages to images (pdfx)'
          : 'Preparing handwritten image',
      'Extracting text with Google ML Kit OCR',
      'Verifying English language (ML Kit Language ID)',
    ];
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.spaceMD),
        child: DefaultTextStyle.merge(
          style: const TextStyle(color: AppColors.textPrimary),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppDimensions.spaceMD,
            children: [
              Semantics(
                container: true,
                liveRegion: true,
                label: title,
                value: valid ? percent : 'Progress unavailable',
                excludeSemantics: true,
                child: Column(
                  spacing: AppDimensions.spaceXS,
                  children: [
                    SizedBox.square(
                      dimension: AppDimensions.iconHero,
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(end: valid ? progress : 0),
                        duration: MediaQuery.disableAnimationsOf(context)
                            ? Duration.zero
                            : const Duration(milliseconds: 250),
                        builder: (context, value, child) =>
                            CircularProgressIndicator(
                              value: valid ? value : 0,
                              color: AppColors.primaryNavy,
                              backgroundColor: AppColors.dividerBorder,
                            ),
                      ),
                    ),
                    Text(
                      percent,
                      style: textTheme.headlineSmall?.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: textTheme.titleMedium?.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                    if (!valid) const Text('Progress unavailable'),
                  ],
                ),
              ),
              for (final (index, label) in stages.indexed)
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: index == estimatedStage
                        ? AppColors.accentTurquoiseSurface
                        : AppColors.elevatedSurface,
                    borderRadius: BorderRadius.circular(AppDimensions.radiusSM),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(AppDimensions.spaceSM),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: AppDimensions.spaceXXS,
                      children: [
                        if (index == estimatedStage)
                          const Text('Estimated current stage'),
                        Text(label),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
