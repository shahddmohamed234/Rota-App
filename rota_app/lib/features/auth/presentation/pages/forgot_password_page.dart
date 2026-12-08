import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/rota_primary_button.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';
import '../widgets/auth_text_field.dart';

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

  Widget _buildStepIndicator(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final activeStep = _showOtpStep ? 2 : 1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'STEP $activeStep OF 2',
              style: textTheme.labelSmall?.copyWith(
                color: AppColors.accentSky,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.7,
              ),
            ),
            Text(
              _showOtpStep ? 'OTP & New Password' : 'Email Verification',
              style: textTheme.labelSmall?.copyWith(
                color: AppColors.textMuted,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppDimensions.spaceXS),
        Row(
          children: [
            Expanded(
              child: Container(
                height: 4,
                decoration: const BoxDecoration(
                  color: AppColors.primaryNavy,
                  borderRadius: BorderRadius.all(
                    Radius.circular(AppDimensions.radiusPill),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                height: 4,
                decoration: BoxDecoration(
                  color: _showOtpStep
                      ? AppColors.primaryNavy
                      : AppColors.dividerBorder,
                  borderRadius: const BorderRadius.all(
                    Radius.circular(AppDimensions.radiusPill),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildEmailStep(BuildContext context, AuthState state) {
    final textTheme = Theme.of(context).textTheme;
    final isLoading = state.status == AuthStatus.loading;

    return Form(
      key: _emailFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildStepIndicator(context),
          const SizedBox(height: AppDimensions.pageHorizontalPadding),
          Text(
            'Step 1: Verify University Email',
            style: textTheme.titleLarge?.copyWith(
              fontSize: 19,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.35,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Enter your registered university email address.',
            style: textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: AppDimensions.spaceLG),
          AuthTextField(
            controller: _emailController,
            label: 'University Email',
            hintText: AppStrings.eduEmailHint,
            prefixIcon: Icons.email_outlined,
            showEduBadge: true,
            keyboardType: TextInputType.emailAddress,
            validator: Validators.validateEduEmail,
          ),
          const SizedBox(height: AppDimensions.spaceLG),
          RotaPrimaryButton(
            label: 'Send 6-Digit Mock OTP',
            isLoading: isLoading,
            onPressed: isLoading ? null : _requestOtp,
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

  Widget _buildOtpStep(BuildContext context, AuthState state) {
    final textTheme = Theme.of(context).textTheme;
    final isLoading = state.status == AuthStatus.loading;

    return Form(
      key: _resetFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildStepIndicator(context),
          const SizedBox(height: AppDimensions.pageHorizontalPadding),
          Text(
            'Step 2: Reset Password',
            style: textTheme.titleLarge?.copyWith(
              fontSize: 19,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.35,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppDimensions.spaceMD),
          Container(
            padding: const EdgeInsets.all(AppDimensions.spaceMD),
            decoration: const BoxDecoration(
              color: AppColors.accentSkySurface,
              borderRadius: BorderRadius.all(Radius.circular(14)),
              border: Border.fromBorderSide(
                BorderSide(color: Color(0xFFBAE6FD)),
              ),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.key_outlined,
                      size: 16,
                      color: AppColors.accentSky,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        AppStrings.mockOtpBanner,
                        textAlign: TextAlign.center,
                        style: textTheme.bodySmall?.copyWith(
                          color: AppColors.primaryNavy,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.spaceMD,
                    vertical: AppDimensions.spaceXS,
                  ),
                  decoration: const BoxDecoration(
                    color: AppColors.cardSurface,
                    borderRadius: BorderRadius.all(Radius.circular(10)),
                    border: Border.fromBorderSide(
                      BorderSide(color: AppColors.dividerBorder),
                    ),
                  ),
                  child: Text(
                    state.activeMockOtp ?? '',
                    style: textTheme.headlineSmall?.copyWith(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 6,
                      color: AppColors.primaryNavy,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppDimensions.spaceLG),
          AuthTextField(
            controller: _otpController,
            label: '6-Digit OTP Code',
            hintText: 'Enter your 6-digit OTP',
            prefixIcon: Icons.pin_outlined,
            keyboardType: TextInputType.number,
            maxLength: 6,
            validator: Validators.validateOtpCode,
          ),
          const SizedBox(height: AppDimensions.spaceMD),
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
          const SizedBox(height: AppDimensions.spaceMD),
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
          const SizedBox(height: AppDimensions.spaceLG),
          RotaPrimaryButton(
            label: 'Verify OTP & Reset Password',
            isLoading: isLoading,
            onPressed: isLoading ? null : _resetPassword,
          ),
          const SizedBox(height: AppDimensions.spaceXS),
          TextButton(
            onPressed: isLoading
                ? null
                : () {
                    setState(() {
                      _showOtpStep = false;
                      _otpController.clear();
                      _newPasswordController.clear();
                      _confirmPasswordController.clear();
                    });
                  },
            style: TextButton.styleFrom(
              foregroundColor: AppColors.textSecondary,
            ),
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
    final textTheme = Theme.of(context).textTheme;
    final navigator = Navigator.maybeOf(context);
    final canPop =
        ModalRoute.of(context)?.canPop ?? navigator?.canPop() ?? false;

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
              backgroundColor: AppColors.successGreen,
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
            child: Column(
              children: [
                Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFFFFFFFF), Color(0xFFEAF4FC)],
                    ),
                    border: Border(
                      bottom: BorderSide(color: AppColors.dividerBorder),
                    ),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.pageHorizontalPadding,
                    vertical: AppDimensions.spaceSM,
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        tooltip: MaterialLocalizations.of(
                          context,
                        ).backButtonTooltip,
                        onPressed: canPop ? () => navigator?.maybePop() : null,
                        style: IconButton.styleFrom(
                          backgroundColor: AppColors.cardSurface,
                          foregroundColor: AppColors.textPrimary,
                          side: const BorderSide(
                            color: AppColors.dividerBorder,
                          ),
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.all(Radius.circular(11)),
                          ),
                          minimumSize: const Size(40, 40),
                          tapTargetSize: MaterialTapTargetSize.padded,
                        ),
                        icon: const BackButtonIcon(),
                      ),
                      const SizedBox(width: AppDimensions.spaceSM),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Semantics(
                              header: true,
                              child: Text(
                                'Forgot Password',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: -0.35,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                            Text(
                              'Recover your university account',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.bodySmall?.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimensions.pageHorizontalPadding,
                      vertical: AppDimensions.spaceLG,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 460),
                        child: DecoratedBox(
                          decoration: const BoxDecoration(
                            borderRadius: BorderRadius.all(
                              Radius.circular(AppDimensions.radiusMD),
                            ),
                            boxShadow: AppColors.softCardShadows,
                          ),
                          child: Card(
                            elevation: 0,
                            margin: EdgeInsets.zero,
                            color: AppColors.cardSurface,
                            surfaceTintColor: Colors.transparent,
                            shape: const RoundedRectangleBorder(
                              borderRadius: BorderRadius.all(
                                Radius.circular(AppDimensions.radiusMD),
                              ),
                              side: BorderSide(color: AppColors.dividerBorder),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(
                                AppDimensions.pageHorizontalPadding,
                              ),
                              child: _showOtpStep
                                  ? _buildOtpStep(context, state)
                                  : _buildEmailStep(context, state),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}