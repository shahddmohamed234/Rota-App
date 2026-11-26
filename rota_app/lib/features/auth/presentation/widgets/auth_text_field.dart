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
