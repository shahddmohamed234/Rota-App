/*
 * ============================================================================
 * FILE: lib/core/constants/app_dimensions.dart
 * OWNER: Developer 2 (UI/UX & Design Lead)
 * PHASE: Phase 0 — Foundation
 * ============================================================================
 *
 * PURPOSE:
 * Centralizes all spacing tokens, border radii, card elevations, icon sizes,
 * button heights, and layout breakpoints to ensure visual consistency across
 * all 5 bottom navigation tabs and feature screens.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - None (Pure Dart constants)
 *
 * BUSINESS RULES ENFORCED:
 * - UI Identity Constraint: Enforces consistent rounded cards, wave header
 *   proportions, split-view comparator heights, and 5-tab bottom navigation bar
 *   sizing across the entire app.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `abstract final class AppDimensions` with private constructor `AppDimensions._()`.
 * 2. Spacing & Padding Scale (8pt Grid System):
 *    - `static const double spaceXXS = 4.0;`
 *    - `static const double spaceXS = 8.0;`
 *    - `static const double spaceSM = 12.0;`
 *    - `static const double spaceMD = 16.0;`
 *    - `static const double spaceLG = 24.0;`
 *    - `static const double spaceXL = 32.0;`
 *    - `static const double spaceXXL = 48.0;`
 *    - `static const double pageHorizontalPadding = 20.0;`
 *    - `static const double pageVerticalPadding = 16.0;`
 * 3. Border Radii (Rounded Cards & Controls):
 *    - `static const double radiusXS = 6.0;`
 *    - `static const double radiusSM = 10.0;`
 *    - `static const double radiusMD = 16.0;` (Standard rounded card radius)
 *    - `static const double radiusLG = 24.0;` (Modals, dropzones, wave headers)
 *    - `static const double radiusPill = 999.0;` (Status badges & filter chips)
 * 4. Component Heights & Sizes:
 *    - `static const double primaryButtonHeight = 52.0;`
 *    - `static const double inputFieldHeight = 54.0;`
 *    - `static const double bottomNavBarHeight = 68.0;`
 *    - `static const double waveHeaderHeight = 160.0;`
 *    - `static const double dropzoneHeight = 200.0;`
 *    - `static const double splitViewPaneMinHeight = 260.0;`
 *    - `static const double cardElevation = 2.0;`
 * 5. Icon Sizes:
 *    - `static const double iconSM = 18.0;`
 *    - `static const double iconMD = 24.0;`
 *    - `static const double iconLG = 32.0;`
 *    - `static const double iconHero = 64.0;`
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Define `AppDimensions` class with spacing, radius, height, and icon tokens.
 * - [ ] Ensure every shared and feature widget references `AppDimensions` instead of magic numbers.
 * ============================================================================
 */

abstract final class AppDimensions {
  AppDimensions._();

  static const double spaceXXS = 4.0;
  static const double spaceXS = 8.0;
  static const double spaceSM = 12.0;
  static const double spaceMD = 16.0;
  static const double spaceLG = 24.0;
  static const double spaceXL = 32.0;
  static const double spaceXXL = 48.0;
  static const double pageHorizontalPadding = 20.0;
  static const double pageVerticalPadding = 16.0;

  static const double radiusXS = 6.0;
  static const double radiusSM = 10.0;
  static const double radiusMD = 16.0;
  static const double radiusLG = 24.0;
  static const double radiusPill = 999.0;

  static const double primaryButtonHeight = 52.0;
  static const double inputFieldHeight = 54.0;
  static const double bottomNavBarHeight = 68.0;
  static const double waveHeaderHeight = 160.0;
  static const double dropzoneHeight = 200.0;
  static const double splitViewPaneMinHeight = 260.0;
  static const double cardElevation = 2.0;

  static const double iconSM = 18.0;
  static const double iconMD = 24.0;
  static const double iconLG = 32.0;
  static const double iconHero = 64.0;
}
