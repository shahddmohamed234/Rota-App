/*
 * ============================================================================
 * FILE: lib/features/auth/presentation/pages/login_page.dart
 * OWNER: Developer 6 (Feature Screens & QA Lead)
 * PHASE: Phase 3 — Screens & App Wiring
 * ============================================================================
 *
 * PURPOSE:
 * Renders the student sign-in screen enforcing `.edu` / `.edu.tr` email format
 * validation, SHA-256 credential authentication via `AuthCubit`, quick-fill
 * demo credentials helper for Student A and Student B, and navigation to
 * `ForgotPasswordPage` and `SignupPage`.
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
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 1 (.edu Domain Gate & No Guest Access):
 *   - Uses `Validators.validateEduEmail` on the email field.
 *   - Strictly NO "Continue as Guest" button and NO Google/Apple social login buttons.
 * - Rule 4 (Demo Account Evaluation Convenience): Includes a subtle offline
 *   evaluation quick-fill chip bar ("Fill Student A (Owner)" / "Fill Student B (Reviewer)")
 *   so evaluators can log in with 1 tap.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class LoginPage extends StatefulWidget`:
 *    - `_formKey = GlobalKey<FormState>()`
 *    - `_emailController = TextEditingController()`
 *    - `_passwordController = TextEditingController()`
 * 2. UI Layout:
 *    - `RotaWaveHeader(title: AppStrings.loginTitle, subtitle: 'Sign in with your university .edu email')`
 *    - `Form(key: _formKey)` inside a rounded white Card:
 *      - `AuthTextField` for `.edu` Email (`validator: Validators.validateEduEmail`)
 *      - `AuthTextField` for Password (`isPassword: true`, `validator: Validators.validatePassword`)
 *      - `"Forgot Password?"` `TextButton` pushing `RouteNames.forgotPasswordPath`
 *      - `RotaPrimaryButton(label: 'Sign In', isLoading: state.isLoading, onPressed: _submitLogin)`
 *    - Offline Demo Quick-Fill Card: two ActionChips (`Student A: student.a@rota.edu.tr`, `Student B: student.b@rota.edu.tr`, password `Rota2026!`).
 *    - Footer row: `"Don't have an account? Sign Up"` pushing `RouteNames.signupPath`.
 * 3. `BlocConsumer<AuthCubit, AuthState>`:
 *    - Listener: on `AuthStatus.authenticated`, calls `context.go(RouteNames.homePath)`.
 *      On `AuthStatus.error`, displays error `SnackBar`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `LoginPage` with `Form`, `.edu` email validator, and `AuthCubit.login` binding.
 * - [ ] Add quick-fill demo chips for Student A and Student B.
 * - [ ] Ensure zero social login buttons and zero guest access links exist.
 * ============================================================================
 */
