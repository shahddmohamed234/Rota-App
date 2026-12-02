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

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Material(
          type: MaterialType.transparency,
          child: CheckboxListTile(
            value: value,
            onChanged: (nextValue) => onChanged(nextValue ?? false),
            activeColor: AppColors.accentTurquoise,
            checkColor: AppColors.primaryNavy,
            side: WidgetStateBorderSide.resolveWith(
              (_) => const BorderSide(color: AppColors.primaryNavy, width: 2),
            ),
            controlAffinity: ListTileControlAffinity.leading,
            titleAlignment: ListTileTitleAlignment.top,
            contentPadding: EdgeInsets.zero,
            minTileHeight: AppDimensions.spaceXXL,
            minVerticalPadding: AppDimensions.spaceXS,
            horizontalTitleGap: AppDimensions.spaceXS,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(
                Radius.circular(AppDimensions.radiusSM),
              ),
            ),
            title: Text(
              _agreement,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ),
        if (error != null && error.isNotEmpty)
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              AppDimensions.spaceSM,
              AppDimensions.spaceXXS,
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
                ),
              ),
            ),
          ),
      ],
    );
  }
}
