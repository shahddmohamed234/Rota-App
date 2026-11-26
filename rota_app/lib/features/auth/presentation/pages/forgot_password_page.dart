/*
 * ============================================================================
 * FILE: lib/features/auth/presentation/pages/forgot_password_page.dart
 * OWNER: Developer 6 (Feature Screens & QA Lead)
 * PHASE: Phase 3 — Screens & App Wiring
 * ============================================================================
 *
 * PURPOSE:
 * Implements the 2-step offline password reset screen using ROTA's local Mock
 * 6-digit OTP verification flow for `.edu` / `.edu.tr` accounts.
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
 * - Rule 1 (.edu Domain Gate & Local Mock 6-Digit OTP Flow):
 *   - Step 1: Student enters their registered `.edu` / `.edu.tr` email and taps
 *     "Send 6-Digit OTP".
 *   - Step 2: Displays an offline demo info banner showing the generated 6-digit
 *     mock OTP (`123456`), plus inputs for the 6-digit OTP code and new password
 *     (which is SHA-256 hashed and saved to Hive upon confirmation).
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class ForgotPasswordPage extends StatefulWidget`:
 *    - Controllers: `_emailController`, `_otpController`, `_newPasswordController`, `_confirmPasswordController`.
 * 2. Step-Based UI driven by `AuthState`:
 *    - When `state.status != AuthStatus.otpSent`:
 *      - Renders Step 1 card: `.edu` Email input (`Validators.validateEduEmail`) and `"Send 6-Digit Mock OTP"` button calling `authCubit.requestPasswordResetOtp(email)`.
 *    - When `state.status == AuthStatus.otpSent`:
 *      - Renders Step 2 card:
 *        - Turquoise info banner displaying `AppStrings.mockOtpBanner` and `state.activeMockOtp` (`123456`).
 *        - 6-Digit OTP `AuthTextField` (`maxLength: 6`, `Validators.validateOtpCode`).
 *        - New Password & Confirm Password `AuthTextField`s.
 *        - `"Verify OTP & Reset Password"` `RotaPrimaryButton` calling `authCubit.confirmOtpAndResetPassword(...)`.
 * 3. `BlocListener<AuthCubit, AuthState>`:
 *    - On `AuthStatus.passwordResetSuccess`, shows a green success `SnackBar` and navigates back to `RouteNames.loginPath`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement 2-step `ForgotPasswordPage` for requesting and verifying the 6-digit Mock OTP.
 * - [ ] Dispose all `TextEditingController` instances on page disposal.
 * ============================================================================
 */
