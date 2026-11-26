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
