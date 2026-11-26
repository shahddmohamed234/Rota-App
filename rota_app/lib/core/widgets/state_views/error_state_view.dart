/*
 * ============================================================================
 * FILE: lib/core/widgets/state_views/error_state_view.dart
 * OWNER: Developer 2 (UI/UX & Design Lead)
 * PHASE: Phase 1 — Core Services, DTOs, Utils, Shared Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Displays a user-friendly error card with a semantic red alert icon, failure
 * message, and a "Try Again" button whenever a Cubit emits an error state.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/constants/app_colors.dart`
 * - `lib/core/constants/app_dimensions.dart`
 * - `lib/core/widgets/rota_primary_button.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Clean Layer Isolation (Rule 5): Renders human-readable `Failure.message`
 *   strings from Cubit states with a retry callback.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class ErrorStateView extends StatelessWidget`:
 *    - Properties:
 *      - `final String title;` (defaults to `'Something Went Wrong'`)
 *      - `final String message;`
 *      - `final String retryLabel;` (defaults to `'Retry'`)
 *      - `final VoidCallback? onRetry;`
 * 2. Layout:
 *    - Centered container with `AppColors.errorSurface` circular icon header
 *      (`Icons.error_outline_rounded`, `AppColors.errorRed`), bold title,
 *      centered error message, and optional `RotaPrimaryButton` calling `onRetry`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `ErrorStateView` widget with retry action button.
 * ============================================================================
 */
