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
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      color: AppColors.cardSurface,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.dividerBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: DefaultTextStyle.merge(
          style: const TextStyle(color: AppColors.textPrimary),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                container: true,
                liveRegion: true,
                label: title,
                value: valid ? percent : 'Progress unavailable',
                excludeSemantics: true,
                child: Column(
                  children: [
                    SizedBox.square(
                      dimension: 84,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Positioned.fill(
                            child: TweenAnimationBuilder<double>(
                              tween: Tween(end: valid ? progress : 0),
                              duration: MediaQuery.disableAnimationsOf(context)
                                  ? Duration.zero
                                  : const Duration(milliseconds: 250),
                              builder: (context, value, child) =>
                                  CircularProgressIndicator(
                                    value: valid ? value : 0,
                                    strokeWidth: 5.5,
                                    strokeCap: StrokeCap.round,
                                    color: finished
                                        ? AppColors.successGreen
                                        : const Color(0xFF007A91),
                                    backgroundColor: AppColors.elevatedSurface,
                                  ),
                            ),
                          ),
                          Text(
                            percent,
                            style: textTheme.titleLarge?.copyWith(
                              color: AppColors.primaryNavy,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: textTheme.titleMedium?.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.25,
                      ),
                    ),
                    if (!valid) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Progress unavailable',
                        style: textTheme.bodySmall?.copyWith(
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const Divider(
                height: 1,
                thickness: 1,
                color: AppColors.dividerBorder,
              ),
              const SizedBox(height: 16),
              for (final (index, label) in stages.indexed) ...[
                if (index > 0) const SizedBox(height: 10),
                _StageTile(
                  stepNumber: index + 1,
                  label: label,
                  isActive: index == estimatedStage,
                  isCompleted:
                      finished ||
                      (estimatedStage != null && index < estimatedStage),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _StageTile extends StatelessWidget {
  const _StageTile({
    required this.stepNumber,
    required this.label,
    required this.isActive,
    required this.isCompleted,
  });

  final int stepNumber;
  final String label;
  final bool isActive;
  final bool isCompleted;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: isActive
            ? AppColors.accentTurquoiseSurface.withValues(alpha: 0.45)
            : AppColors.scaffoldBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isActive
              ? const Color(0xFF007A91).withValues(alpha: 0.3)
              : AppColors.dividerBorder,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.spaceSM,
          vertical: 11,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ExcludeSemantics(
              child: Container(
                width: 24,
                height: 24,
                margin: const EdgeInsets.only(top: 1),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isCompleted
                      ? AppColors.successSurface
                      : isActive
                      ? const Color(0xFF007A91)
                      : AppColors.cardSurface,
                  border: Border.all(
                    color: isCompleted
                        ? AppColors.successGreen.withValues(alpha: 0.4)
                        : isActive
                        ? const Color(0xFF007A91)
                        : AppColors.dividerBorder,
                  ),
                ),
                alignment: Alignment.center,
                child: isCompleted
                    ? const Icon(
                        Icons.check_rounded,
                        size: 14,
                        color: Color(0xFF065F46),
                      )
                    : Text(
                        '$stepNumber',
                        style: textTheme.labelSmall?.copyWith(
                          color: isActive
                              ? Colors.white
                              : AppColors.textMuted,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (isActive) ...[
                    Text(
                      'Estimated current stage',
                      style: textTheme.labelSmall?.copyWith(
                        color: const Color(0xFF007A91),
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.2,
                      ),
                    ),
                    const SizedBox(height: 2),
                  ],
                  Text(
                    label,
                    style: textTheme.bodyMedium?.copyWith(
                      color: isActive || isCompleted
                          ? AppColors.textPrimary
                          : AppColors.textSecondary,
                      fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
