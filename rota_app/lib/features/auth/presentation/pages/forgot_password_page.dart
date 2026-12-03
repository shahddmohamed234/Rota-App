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

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/rota_primary_button.dart';
import '../../../../core/widgets/rota_wave_header.dart';
import '../widgets/auth_text_field.dart';

import '../../../../core/router/route_names.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final _emailFormKey = GlobalKey<FormState>();
  final _resetFormKey = GlobalKey<FormState>();

  final _emailController = TextEditingController();
  final _otpController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _showOtpStep = false;
  bool _obscureNewPassword = true;
  bool _obscureConfirmPassword = true;

  Future<void> _requestOtp() async {
    final authCubit = context.read<AuthCubit>();

    if (authCubit.state.status == AuthStatus.loading) return;

    if (!_emailFormKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();

    await authCubit.requestPasswordResetOtp(_emailController.text.trim());
  }

  Future<void> _resetPassword() async {
    final authCubit = context.read<AuthCubit>();

    if (authCubit.state.status == AuthStatus.loading) return;

    if (!_resetFormKey.currentState!.validate()) return;

    final email = authCubit.state.resetTargetEmail;

    if (email == null) return;

    FocusScope.of(context).unfocus();

    await authCubit.confirmOtpAndResetPassword(
      email: email,
      otpCode: _otpController.text.trim(),
      newPassword: _newPasswordController.text,
    );
  }

  Widget _buildEmailStep(AuthState state) {
    return Form(
      key: _emailFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Step 1: Verify University Email',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.primaryNavy,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Enter your registered university email address.',
            style: TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 24),
          AuthTextField(
            controller: _emailController,
            label: 'University Email',
            hintText: AppStrings.eduEmailHint,
            prefixIcon: Icons.email_outlined,
            showEduBadge: true,
            keyboardType: TextInputType.emailAddress,
            validator: Validators.validateEduEmail,
          ),
          const SizedBox(height: 24),
          RotaPrimaryButton(
            label: 'Send 6-Digit Mock OTP',
            isLoading: state.status == AuthStatus.loading,
            onPressed: state.status == AuthStatus.loading ? null : _requestOtp,
          ),
        ],
      ),
    );
  }

  Widget _buildPasswordField({
    required TextEditingController controller,
    required String label,
    required bool obscureText,
    required VoidCallback onToggleVisibility,
    required String? Function(String?) validator,
  }) {
    return AuthTextField(
      controller: controller,
      label: label,
      hintText: 'Enter $label',
      prefixIcon: Icons.lock_outline,
      isPassword: true,
      obscureText: obscureText,
      validator: validator,
      onObscureTextChanged: (_) => onToggleVisibility(),
    );
  }

  Widget _buildOtpStep(AuthState state) {
    return Form(
      key: _resetFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Step 2: Reset Password',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.primaryNavy,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.accentTurquoiseSurface,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                const Icon(Icons.info_outline, color: AppColors.primaryNavy),
                const SizedBox(height: 8),
                const Text(
                  AppStrings.mockOtpBanner,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.primaryNavy),
                ),
                const SizedBox(height: 8),
                Text(
                  state.activeMockOtp ?? '',
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 4,
                    color: AppColors.primaryNavy,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          AuthTextField(
            controller: _otpController,
            label: '6-Digit OTP Code',
            hintText: 'Enter your 6-digit OTP',
            prefixIcon: Icons.pin_outlined,
            keyboardType: TextInputType.number,
            maxLength: 6,
            validator: Validators.validateOtpCode,
          ),
          const SizedBox(height: 16),
          _buildPasswordField(
            controller: _newPasswordController,
            label: 'New Password',
            obscureText: _obscureNewPassword,
            validator: Validators.validatePassword,
            onToggleVisibility: () {
              setState(() {
                _obscureNewPassword = !_obscureNewPassword;
              });
            },
          ),
          const SizedBox(height: 16),
          _buildPasswordField(
            controller: _confirmPasswordController,
            label: 'Confirm Password',
            obscureText: _obscureConfirmPassword,
            validator: (value) => Validators.validateConfirmPassword(
              value,
              _newPasswordController.text,
            ),
            onToggleVisibility: () {
              setState(() {
                _obscureConfirmPassword = !_obscureConfirmPassword;
              });
            },
          ),
          const SizedBox(height: 24),
          RotaPrimaryButton(
            label: 'Verify OTP & Reset Password',
            isLoading: state.status == AuthStatus.loading,
            onPressed: state.status == AuthStatus.loading
                ? null
                : _resetPassword,
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: state.status == AuthStatus.loading
                ? null
                : () {
                    setState(() {
                      _showOtpStep = false;
                      _otpController.clear();
                      _newPasswordController.clear();
                      _confirmPasswordController.clear();
                    });
                  },
            child: const Text('Change Email'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _otpController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listener: (context, state) {
        if (ModalRoute.of(context)?.isCurrent != true) return;

        if (state.status == AuthStatus.otpSent) {
          setState(() {
            _showOtpStep = true;
          });
        } else if (state.status == AuthStatus.passwordResetSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Password reset successfully.'),
              backgroundColor: Colors.green,
            ),
          );

          context.go(RouteNames.loginPath);
        } else if (state.status == AuthStatus.error) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage ?? 'Password reset failed.'),
            ),
          );
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColors.scaffoldBackground,
          body: SafeArea(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  const RotaWaveHeader(
                    title: 'Forgot Password',
                    subtitle: 'Recover your university account',
                    showBackButton: true,
                  ),
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Card(
                      color: AppColors.cardSurface,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: _showOtpStep
                            ? _buildOtpStep(state)
                            : _buildEmailStep(state),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
