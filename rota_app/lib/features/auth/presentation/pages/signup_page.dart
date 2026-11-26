/*
 * ============================================================================
 * FILE: lib/features/auth/presentation/pages/signup_page.dart
 * OWNER: Developer 6 (Feature Screens & QA Lead)
 * PHASE: Phase 3 — Screens & App Wiring
 * ============================================================================
 *
 * PURPOSE:
 * Renders the student registration form enforcing the `.edu` / `.edu.tr` email
 * domain gate, university/department metadata, 8+ character password validation,
 * and academic integrity terms agreement.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/constants/app_colors.dart`
 * - `lib/core/constants/app_dimensions.dart`
 * - `lib/core/constants/app_strings.dart`
 * - `lib/core/router/route_names.dart`
 * - `lib/core/utils/validators.dart`
 * - `lib/core/widgets/rota_primary_button.dart`
 * - `lib/core/widgets/rota_wave_header.dart`
 * - `lib/features/auth/presentation/cubit/auth_cubit.dart`
 * - `lib/features/auth/presentation/cubit/auth_state.dart`
 * - `lib/features/auth/presentation/widgets/auth_text_field.dart`
 * - `lib/features/auth/presentation/widgets/terms_agreement_checkbox.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 1 (.edu Domain Gate & SHA-256 Hashing): Rejects non-`.edu` emails
 *   inline via `Validators.validateEduEmail` and in `RegisterStudentUseCase`.
 *   Strictly no Google/Apple social registration buttons.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class SignupPage extends StatefulWidget`:
 *    - Controllers: `_fullNameController`, `_emailController`, `_universityController`,
 *      `_departmentController`, `_passwordController`, `_confirmPasswordController`.
 *    - State fields: `int _selectedSemester = 3;`, `bool _acceptedTerms = false;`, `String? _termsError;`.
 * 2. Form Fields:
 *    - Full Name (`Validators.validateStudentName`)
 *    - University `.edu` Email (`Validators.validateEduEmail`)
 *    - University Name & Department (`AuthTextField`)
 *    - Semester Dropdown (`1..8`)
 *    - Password (`Validators.validatePassword`) & Confirm Password (`Validators.validateConfirmPassword`)
 *    - `TermsAgreementCheckbox`
 *    - `RotaPrimaryButton(label: 'Create .edu Account', onPressed: _submitSignup)`
 * 3. `BlocConsumer<AuthCubit, AuthState>`:
 *    - On `AuthStatus.authenticated`, navigates to `RouteNames.homePath`.
 *    - On `AuthStatus.error`, displays error `SnackBar`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `SignupPage` with all 6 controllers, semester selector, and `TermsAgreementCheckbox`.
 * - [ ] Wire submit action to `context.read<AuthCubit>().register(...)`.
 * ============================================================================
 */
