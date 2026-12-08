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
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
          side: BorderSide(color: AppColors.dividerBorder),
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
                                duration:
                                    MediaQuery.disableAnimationsOf(context)
                                    ? Duration.zero
                                    : const Duration(milliseconds: 250),
                                builder: (context, value, child) =>
                                    CircularProgressIndicator(
                                      value: valid ? value : 0,
                                      strokeWidth: 5.5,
                                      strokeCap: StrokeCap.round,
                                      color: finished
                                          ? AppColors.successGreen
                                          : AppColors.accentSky,
                                      backgroundColor:
                                          AppColors.elevatedSurface,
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
            ? AppColors.accentSkySurface
            : AppColors.scaffoldBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isActive ? const Color(0xFFBAE6FD) : AppColors.dividerBorder,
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
                      ? AppColors.accentSky
                      : AppColors.cardSurface,
                  border: Border.all(
                    color: isCompleted
                        ? AppColors.successGreen.withValues(alpha: 0.4)
                        : isActive
                        ? AppColors.accentSky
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
                          color: isActive ? Colors.white : AppColors.textMuted,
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
                        color: AppColors.accentSky,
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