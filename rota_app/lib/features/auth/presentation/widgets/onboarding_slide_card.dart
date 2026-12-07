import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';

@immutable
final class OnboardingSlideData {
  const OnboardingSlideData({
    required this.icon,
    required this.badgeText,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String badgeText;
  final String title;
  final String description;
}

class OnboardingSlideCard extends StatelessWidget {
  const OnboardingSlideCard({super.key, required this.slide});

  final OnboardingSlideData slide;

  _SlidePalette _paletteFor(OnboardingSlideData slide) {
    final String key = '${slide.badgeText} ${slide.title}'.toLowerCase();
    if (key.contains('ocr') || key.contains('english')) {
      return const _SlidePalette(
        accent: Color(0xFF0F766E),
        surface: Color(0xFFCCFBF1),
        outerRing: Color(0xFFF0FDFA),
        border: Color(0xFF99F6E4),
      );
    }
    if (key.contains('objection') || key.contains('collaborative')) {
      return const _SlidePalette(
        accent: Color(0xFF4F46E5),
        surface: Color(0xFFE0E7FF),
        outerRing: Color(0xFFEEF2FF),
        border: Color(0xFFC7D2FE),
      );
    }
    return const _SlidePalette(
      accent: AppColors.accentSky,
      surface: AppColors.accentSkySurface,
      outerRing: Color(0xFFF0F9FF),
      border: Color(0xFFBAE6FD),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final palette = _paletteFor(slide);

    return DecoratedBox(
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.all(Radius.circular(22)),
        boxShadow: AppColors.softCardShadows,
      ),
      child: Card(
        color: AppColors.cardSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(22)),
          side: BorderSide(color: AppColors.dividerBorder),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(height: 5, color: palette.accent),
            Flexible(
              child: SingleChildScrollView(
                primary: false,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.spaceLG,
                  vertical: AppDimensions.spaceXL,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: ExcludeSemantics(
                        child: Container(
                          width: 124,
                          height: 124,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: palette.outerRing,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: palette.border.withValues(alpha: 0.65),
                            ),
                          ),
                          child: Container(
                            width: 86,
                            height: 86,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: palette.surface,
                              borderRadius: const BorderRadius.all(
                                Radius.circular(24),
                              ),
                              border: Border.all(color: palette.border),
                            ),
                            child: Icon(
                              slide.icon,
                              color: palette.accent,
                              size: 40,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppDimensions.spaceLG),
                    Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: palette.surface,
                          borderRadius: const BorderRadius.all(
                            Radius.circular(AppDimensions.radiusPill),
                          ),
                          border: Border.all(color: palette.border),
                        ),
                        child: Text(
                          slide.badgeText,
                          textAlign: TextAlign.center,
                          style: textTheme.labelMedium?.copyWith(
                            color: palette.accent,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.25,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppDimensions.spaceMD),
                    Semantics(
                      header: true,
                      child: Text(
                        slide.title,
                        textAlign: TextAlign.center,
                        style: textTheme.headlineSmall?.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.4,
                          height: 1.24,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppDimensions.spaceSM),
                    Text(
                      slide.description,
                      textAlign: TextAlign.center,
                      style: textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                        fontSize: 14.5,
                        height: 1.55,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SlidePalette {
  const _SlidePalette({
    required this.accent,
    required this.surface,
    required this.outerRing,
    required this.border,
  });

  final Color accent;
  final Color surface;
  final Color outerRing;
  final Color border;
}