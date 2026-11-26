/*
 * ============================================================================
 * FILE: lib/core/widgets/state_views/loading_state_view.dart
 * OWNER: Developer 2 (UI/UX & Design Lead)
 * PHASE: Phase 1 — Core Services, DTOs, Utils, Shared Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Displays a consistent centered loading indicator with an optional status
 * subtitle while local Hive queries, `pdfx` conversions, or ML Kit OCR operations
 * are in progress.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/constants/app_colors.dart`
 * - `lib/core/constants/app_dimensions.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - UI Identity Constraint: Uses Turquoise (`AppColors.accentTurquoise`) spinner
 *   and Navy typography on clean light surfaces.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class LoadingStateView extends StatelessWidget`:
 *    - Properties:
 *      - `final String? message;`
 * 2. Layout:
 *    - `Center` widget containing a `Column(mainAxisSize: MainAxisSize.min)` with
 *      `CircularProgressIndicator(color: AppColors.accentTurquoise)` and, if
 *      `message != null`, a `Text(message!)` styled in `AppColors.textSecondary`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `LoadingStateView` with optional descriptive message.
 * ============================================================================
 */
