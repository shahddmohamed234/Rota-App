/*
 * ============================================================================
 * FILE: lib/core/widgets/rota_primary_button.dart
 * OWNER: Developer 2 (UI/UX & Design Lead)
 * PHASE: Phase 1 — Core Services, DTOs, Utils, Shared Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Reusable primary and secondary CTA button widget supporting loading spinners,
 * prefix icons, disabled states, and semantic color variants (Navy primary,
 * Turquoise accent, Green approve, Red reject/danger).
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/constants/app_colors.dart`
 * - `lib/core/constants/app_dimensions.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - UI Identity Constraint: Standardizes button typography, 52px height,
 *   rounded corners, and Dark Navy Blue / Turquoise colors across all forms,
 *   upload steps, and objection review actions.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class RotaPrimaryButton extends StatelessWidget`:
 *    - Properties:
 *      - `final String label;`
 *      - `final VoidCallback? onPressed;`
 *      - `final bool isLoading;`
 *      - `final bool isOutlined;`
 *      - `final IconData? icon;`
 *      - `final Color? backgroundColor;`
 *      - `final Color? foregroundColor;`
 *      - `final double? width;`
 *      - `final double height;` (defaults to `AppDimensions.primaryButtonHeight`)
 * 2. Behavior:
 *    - When `isLoading == true` or `onPressed == null`, button is disabled.
 *    - When `isLoading == true`, renders a 22x22 `CircularProgressIndicator(strokeWidth: 2.5)`
 *      instead of the text/icon to prevent duplicate form submissions.
 *    - When `isOutlined == true`, renders an `OutlinedButton` with a 1.5px border
 *      in `backgroundColor ?? AppColors.primaryNavy`; otherwise renders an
 *      `ElevatedButton` filled with `backgroundColor ?? AppColors.primaryNavy`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `RotaPrimaryButton` supporting filled, outlined, icon, and loading states.
 * ============================================================================
 */
