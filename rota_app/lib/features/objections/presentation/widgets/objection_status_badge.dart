/*
 * ============================================================================
 * FILE: lib/features/objections/presentation/widgets/objection_status_badge.dart
 * OWNER: Developer 2 (UI/UX & Design Lead)
 * PHASE: Phase 2 — Local Data Layer, Cubits, Feature Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Renders the semantic pill badge for an `ObjectionStatus`:
 * - `In Review` -> Amber warning surface & clock/review icon
 * - `Resolved` -> Green success surface & check/patch icon
 * - `Rejected` -> Red error surface & cancel icon
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/constants/app_colors.dart`
 * - `lib/core/constants/app_dimensions.dart`
 * - `lib/core/enums/objection_status.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 4 Visual Semantics: Consistently communicates the 3 lifecycle states
 *   of an OCR objection (`In Review`, `Resolved`, `Rejected`).
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class ObjectionStatusBadge extends StatelessWidget`:
 *    - Property: `final ObjectionStatus status;`
 * 2. Visual Mapping:
 *    - `ObjectionStatus.inReview`: bg `AppColors.warningSurface`, fg `AppColors.warningAmber`, icon `Icons.hourglass_top_rounded`, text `'In Review'`.
 *    - `ObjectionStatus.resolved`: bg `AppColors.successSurface`, fg `AppColors.successGreen`, icon `Icons.check_circle_rounded`, text `'Resolved (Patched)'`.
 *    - `ObjectionStatus.rejected`: bg `AppColors.errorSurface`, fg `AppColors.errorRed`, icon `Icons.cancel_rounded`, text `'Rejected'`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `ObjectionStatusBadge` for all 3 `ObjectionStatus` values.
 * ============================================================================
 */
