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

import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';

class TermsAgreementCheckbox extends StatelessWidget {
  const TermsAgreementCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    this.errorText,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final String? errorText;

  static const String _agreement =
      "I confirm my university .edu status and agree to ROTA's English-only "
      'Lecture Note & Academic Integrity Policy.';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final error = errorText;
    final hasError = error != null && error.isNotEmpty;
    final borderColor = hasError
        ? AppColors.errorRed
        : value
        ? AppColors.primaryNavy.withValues(alpha: 0.35)
        : AppColors.dividerBorder;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Material(
          color: AppColors.scaffoldBackground,
          shape: RoundedRectangleBorder(
            borderRadius: const BorderRadius.all(Radius.circular(12)),
            side: BorderSide(color: borderColor),
          ),
          clipBehavior: Clip.antiAlias,
          child: CheckboxListTile(
            value: value,
            onChanged: (nextValue) => onChanged(nextValue ?? false),
            activeColor: AppColors.primaryNavy,
            checkColor: AppColors.textOnNavy,
            side: WidgetStateBorderSide.resolveWith(
              (states) => BorderSide(
                color: states.contains(WidgetState.selected)
                    ? AppColors.primaryNavy
                    : AppColors.textSecondary,
                width: 1.5,
              ),
            ),
            checkboxShape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(5)),
            ),
            controlAffinity: ListTileControlAffinity.leading,
            titleAlignment: ListTileTitleAlignment.top,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.spaceSM,
              vertical: AppDimensions.spaceXXS,
            ),
            minTileHeight: AppDimensions.spaceXXL,
            minVerticalPadding: AppDimensions.spaceXS,
            horizontalTitleGap: AppDimensions.spaceXS,
            title: Text(
              _agreement,
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: 13,
                height: 1.42,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ),
        if (hasError)
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              AppDimensions.spaceSM,
              6,
              AppDimensions.spaceSM,
              0,
            ),
            child: Semantics(
              container: true,
              liveRegion: true,
              child: Text(
                error,
                style: theme.textTheme.bodySmall?.copyWith(
                  color:
                      theme.inputDecorationTheme.errorStyle?.color ??
                      theme.colorScheme.onErrorContainer,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
