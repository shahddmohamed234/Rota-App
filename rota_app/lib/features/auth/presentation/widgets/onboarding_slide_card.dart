/*
 * ============================================================================
 * FILE: lib/features/auth/presentation/widgets/onboarding_slide_card.dart
 * OWNER: Developer 2 (UI/UX & Design Lead)
 * PHASE: Phase 2 — Local Data Layer, Cubits, Feature Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Renders an individual onboarding carousel slide card explaining ROTA's core
 * value propositions: `.edu` Verified Student Community, On-Device ML Kit OCR &
 * English Gate, and Human-in-the-Loop OCR Objections.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/constants/app_colors.dart`
 * - `lib/core/constants/app_dimensions.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - UI Identity Constraint: Introduces Rules 1, 2, 3, and 4 using Dark Navy Blue,
 *   Turquoise, and White rounded cards.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Define data model `class OnboardingSlideData`:
 *    - `final IconData icon;`
 *    - `final String badgeText;`
 *    - `final String title;`
 *    - `final String description;`
 * 2. Create `class OnboardingSlideCard extends StatelessWidget`:
 *    - Property: `final OnboardingSlideData slide;`
 *    - Layout: Rounded white card with a large Turquoise/Navy icon badge, pill
 *      tag (`badgeText`), bold Navy title, and centered secondary body text.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Define `OnboardingSlideData` and `OnboardingSlideCard`.
 * ============================================================================
 */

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

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      color: AppColors.cardSurface,
      surfaceTintColor: Colors.transparent,
      elevation: AppDimensions.cardElevation,
      margin: EdgeInsets.zero,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(AppDimensions.radiusMD)),
      ),
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
        primary: false,
        padding: const EdgeInsets.all(AppDimensions.spaceLG),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: ExcludeSemantics(
                child: DecoratedBox(
                  decoration: const BoxDecoration(
                    color: AppColors.accentTurquoiseSurface,
                    shape: BoxShape.circle,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(AppDimensions.spaceMD),
                    child: Icon(
                      slide.icon,
                      color: AppColors.primaryNavy,
                      size: AppDimensions.iconHero,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppDimensions.spaceMD),
            Center(
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  color: AppColors.accentTurquoiseSurface,
                  borderRadius: BorderRadius.all(
                    Radius.circular(AppDimensions.radiusPill),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.spaceSM,
                    vertical: AppDimensions.spaceXS,
                  ),
                  child: Text(
                    slide.badgeText,
                    textAlign: TextAlign.center,
                    style: textTheme.labelMedium?.copyWith(
                      color: AppColors.primaryNavy,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppDimensions.spaceSM),
            Semantics(
              header: true,
              child: Text(
                slide.title,
                textAlign: TextAlign.center,
                style: textTheme.headlineSmall?.copyWith(
                  color: AppColors.primaryNavy,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: AppDimensions.spaceXS),
            Text(
              slide.description,
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
