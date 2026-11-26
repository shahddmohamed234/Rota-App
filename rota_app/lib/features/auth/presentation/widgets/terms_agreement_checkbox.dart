/*
 * ============================================================================
 * FILE: lib/features/auth/presentation/widgets/terms_agreement_checkbox.dart
 * OWNER: Developer 2 (UI/UX & Design Lead)
 * PHASE: Phase 2 — Local Data Layer, Cubits, Feature Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Renders the Academic Integrity & English Note Policy agreement checkbox on
 * `SignupPage` required before a student can create a `.edu` account.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/constants/app_colors.dart`
 * - `lib/core/constants/app_dimensions.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 1 & Rule 3 Awareness: Confirms the registering student agrees to use
 *   a valid `.edu` email and upload only English lecture notes.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class TermsAgreementCheckbox extends StatelessWidget`:
 *    - Properties:
 *      - `final bool value;`
 *      - `final ValueChanged<bool> onChanged;`
 *      - `final String? errorText;`
 * 2. Layout:
 *    - `InkWell` row wrapping a `Checkbox(value: value, activeColor: AppColors.accentTurquoise, onChanged: (v) => onChanged(v ?? false))`
 *      and `Expanded` rich text: `"I confirm my university .edu status and agree to ROTA's English-only Lecture Note & Academic Integrity Policy."`.
 *    - Displays `errorText` in `AppColors.errorRed` below the row if unchecked on submit.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `TermsAgreementCheckbox` with active Turquoise checkbox and validation error subtitle.
 * ============================================================================
 */
