/*
 * ============================================================================
 * FILE: lib/core/widgets/state_views/empty_state_view.dart
 * OWNER: Developer 2 (UI/UX & Design Lead)
 * PHASE: Phase 1 — Core Services, DTOs, Utils, Shared Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Displays a clean, centered empty-state illustration card with icon, title,
 * descriptive subtitle, and optional CTA button whenever a course has no notes,
 * saved notes list is empty, search returns 0 matches, or no objections exist.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/constants/app_colors.dart`
 * - `lib/core/constants/app_dimensions.dart`
 * - `lib/core/widgets/rota_primary_button.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - UI Identity Constraint: Provides consistent rounded white card styling with
 *   Turquoise icon badge for empty lists across all 5 tabs.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class EmptyStateView extends StatelessWidget`:
 *    - Properties:
 *      - `final IconData icon;`
 *      - `final String title;`
 *      - `final String message;`
 *      - `final String? actionLabel;`
 *      - `final VoidCallback? onActionPressed;`
 * 2. Layout:
 *    - Centered `Padding` (`AppDimensions.spaceXL`) containing a circular
 *      `AppColors.accentTurquoiseSurface` avatar with `Icon(icon, size: 40, color: AppColors.accentTurquoise)`,
 *      bold Navy `title`, muted secondary `message`, and optional `RotaPrimaryButton`
 *      when `actionLabel != null && onActionPressed != null`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `EmptyStateView` widget with optional CTA button.
 * ============================================================================
 */
