/*
 * ============================================================================
 * FILE: lib/core/widgets/rota_wave_header.dart
 * OWNER: Developer 2 (UI/UX & Design Lead)
 * PHASE: Phase 1 — Core Services, DTOs, Utils, Shared Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Renders ROTA's signature curved Dark Navy Blue & Turquoise wave header at the
 * top of authentication screens, feature hubs, and detail pages.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/constants/app_colors.dart`
 * - `lib/core/constants/app_dimensions.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - UI Identity Constraint: Establishes the Dark Navy Blue and Turquoise brand
 *   identity with a custom bezier wave clipper (`ClipPath`).
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class RotaWaveHeader extends StatelessWidget`:
 *    - Properties:
 *      - `final String title;`
 *      - `final String? subtitle;`
 *      - `final Widget? trailing;`
 *      - `final bool showBackButton;`
 *      - `final VoidCallback? onBackPressed;`
 *      - `final double height;` (defaults to `AppDimensions.waveHeaderHeight`)
 *      - `final Widget? bottomChild;` (e.g., embedded search bar on Home/Courses)
 * 2. Create `class _RotaWaveClipper extends CustomClipper<Path>`:
 *    - Draws a smooth quadratic bezier curve along the bottom edge of the Navy
 *      gradient container with a Turquoise accent wave overlay.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `_RotaWaveClipper` extending `CustomClipper<Path>`.
 * - [ ] Implement `RotaWaveHeader` with optional back button, title, subtitle, trailing action, and `bottomChild`.
 * ============================================================================
 */
