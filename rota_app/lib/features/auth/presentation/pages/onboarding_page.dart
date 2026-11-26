/*
 * ============================================================================
 * FILE: lib/features/auth/presentation/pages/onboarding_page.dart
 * OWNER: Developer 6 (Feature Screens & QA Lead)
 * PHASE: Phase 3 — Screens & App Wiring
 * ============================================================================
 *
 * PURPOSE:
 * 3-slide interactive onboarding carousel introducing first-time students to
 * ROTA's `.edu` community gate, On-Device ML Kit OCR + English Filter, and
 * Human-in-the-Loop OCR Objections before directing them to `LoginPage` or
 * `SignupPage`.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/constants/app_colors.dart`
 * - `lib/core/constants/app_dimensions.dart`
 * - `lib/core/router/route_names.dart`
 * - `lib/core/services/local_perferences_service.dart`
 * - `lib/core/widgets/rota_primary_button.dart`
 * - `lib/core/widgets/rota_wave_header.dart`
 * - `lib/features/auth/presentation/widgets/onboarding_slide_card.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 1 (No Guest Access): Does NOT provide any "Continue as Guest" button.
 *   Completing onboarding marks `isOnboarded = true` and navigates strictly to
 *   `LoginPage` or `SignupPage`.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class OnboardingPage extends StatefulWidget`:
 *    - Uses `PageController _pageController` and `int _currentIndex = 0`.
 *    - Defines 3 `OnboardingSlideData` items:
 *      1. `"Verified .edu Campus Network"` (Rule 1)
 *      2. `"On-Device OCR & English Filter Gate"` (Rules 2 & 3)
 *      3. `"Collaborative OCR Objections"` (Rule 4)
 * 2. Actions:
 *    - `"Next"` / `"Get Started with .edu Email"` (`RotaPrimaryButton`): advances
 *      slide or sets `await sl<LocalPreferencesService>().setOnboarded(true)`
 *      and calls `context.go(RouteNames.loginPath)`.
 *    - `"Skip"` button in header: marks onboarded and navigates to `RouteNames.loginPath`.
 *    - Dispose `_pageController` in `dispose()`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement 3-slide `PageView` using `OnboardingSlideCard` and dot indicators.
 * - [ ] Persist `isOnboarded = true` and navigate to `RouteNames.loginPath` with zero guest bypass option.
 * ============================================================================
 */
