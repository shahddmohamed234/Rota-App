/*
 * ============================================================================
 * FILE: lib/features/auth/presentation/widgets/auth_text_field.dart
 * OWNER: Developer 2 (UI/UX & Design Lead)
 * PHASE: Phase 2 — Local Data Layer, Cubits, Feature Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Reusable styled `TextFormField` for authentication and profile forms with
 * prefix icon, optional password visibility toggle, `.edu` domain badge hint,
 * and clean Navy/Turquoise focus borders.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/constants/app_colors.dart`
 * - `lib/core/constants/app_dimensions.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 1 (.edu Domain Gate) & UI Identity: Highlights validation errors
 *   inline (e.g., non-`.edu` email addresses) and provides password visibility
 *   toggling without any social login coupling.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class AuthTextField extends StatefulWidget`:
 *    - Properties:
 *      - `final TextEditingController controller;`
 *      - `final String label;`
 *      - `final String hintText;`
 *      - `final IconData prefixIcon;`
 *      - `final bool isPassword;`
 *      - `final TextInputType keyboardType;`
 *      - `final String? Function(String?)? validator;`
 *      - `final ValueChanged<String>? onChanged;`
 *      - `final TextInputAction textInputAction;`
 *      - `final int? maxLength;`
 *      - `final bool readOnly;`
 * 2. State (`_AuthTextFieldState`):
 *    - Manages `bool _obscureText = true;` when `widget.isPassword == true`.
 *    - Renders label above a `TextFormField` with `prefixIcon: Icon(widget.prefixIcon, color: AppColors.primaryNavy)` and suffix `IconButton` toggling `_obscureText` (`Icons.visibility_off_outlined` / `Icons.visibility_outlined`).
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `AuthTextField` widget with obscure-text toggle and validator hookup.
 * ============================================================================
 */

import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';

class AuthTextField extends StatelessWidget {
  const AuthTextField({
    super.key,
    required this.controller,
    required this.label,
    required this.hintText,
    required this.prefixIcon,
    this.isPassword = false,
    this.obscureText = true,
    this.onObscureTextChanged,
    this.showEduBadge = false,
    this.keyboardType = TextInputType.text,
    this.validator,
    this.onChanged,
    this.textInputAction = TextInputAction.done,
    this.maxLength,
    this.readOnly = false,
  });

  final TextEditingController controller;
  final String label;
  final String hintText;
  final IconData prefixIcon;
  final bool isPassword;
  final bool obscureText;
  final ValueChanged<bool>? onObscureTextChanged;
  final bool showEduBadge;
  final TextInputType keyboardType;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;
  final TextInputAction textInputAction;
  final int? maxLength;
  final bool readOnly;

  static const Color _accentTeal = Color(0xFF007A91);
  static const Color _errorText = Color(0xFFB91C1C);

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final visibilityChanged = onObscureTextChanged;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: AppDimensions.spaceXS,
          runSpacing: AppDimensions.spaceXXS,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            ExcludeSemantics(
              child: Text(
                label,
                style: textTheme.labelLarge?.copyWith(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            if (showEduBadge)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: const BoxDecoration(
                  color: AppColors.accentTurquoiseSurface,
                  borderRadius: BorderRadius.all(Radius.circular(6)),
                ),
                child: Text(
                  '.edu / .edu.tr',
                  semanticsLabel: 'Use a university .edu or .edu.tr address',
                  style: textTheme.labelSmall?.copyWith(
                    color: _accentTeal,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 7),
        Semantics(
          label: label,
          child: TextFormField(
            controller: controller,
            obscureText: isPassword && obscureText,
            keyboardType: keyboardType,
            textInputAction: textInputAction,
            maxLength: maxLength,
            readOnly: readOnly,
            validator: validator,
            style: textTheme.bodyMedium?.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w500,
            ),
            errorBuilder: (context, error) => Text(
              error,
              softWrap: true,
              overflow: TextOverflow.clip,
              style: const TextStyle(
                color: _errorText,
                fontSize: 12,
                fontWeight: FontWeight.w500,
                height: 1.35,
              ),
            ),
            onChanged: onChanged,
            autocorrect: !isPassword,
            enableSuggestions: !isPassword,
            enableIMEPersonalizedLearning: !isPassword,
            smartDashesType: isPassword ? SmartDashesType.disabled : null,
            smartQuotesType: isPassword ? SmartQuotesType.disabled : null,
            decoration: InputDecoration(
              hintText: hintText,
              hintMaxLines: 2,
              maintainHintSize: false,
              prefixIcon: Icon(
                prefixIcon,
                size: 19,
                color: AppColors.textSecondary,
              ),
              suffixIcon: isPassword && visibilityChanged != null
                  ? IconButton(
                      tooltip: obscureText ? 'Show password' : 'Hide password',
                      onPressed: () => visibilityChanged(!obscureText),
                      icon: Icon(
                        obscureText
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        size: 19,
                        color: AppColors.textSecondary,
                      ),
                    )
                  : null,
            ),
          ),
        ),
      ],
    );
  }
}
