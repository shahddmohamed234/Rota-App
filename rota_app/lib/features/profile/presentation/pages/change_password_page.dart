import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/rota_primary_button.dart';
import '../../../../core/widgets/state_views/empty_state_view.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../auth/presentation/widgets/auth_text_field.dart';
import '../cubit/profile_cubit.dart';
import '../cubit/profile_state.dart';

class ChangePasswordPage extends StatefulWidget {
  const ChangePasswordPage({super.key});

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  final _formKey = GlobalKey<FormState>();

  final _currentPasswordController = TextEditingController();

  final _newPasswordController = TextEditingController();

  final _confirmPasswordController = TextEditingController();

  late final String? _formUserId;

  bool _hideCurrentPassword = true;
  bool _hideNewPassword = true;
  bool _hideConfirmPassword = true;

  bool _isSubmitting = false;
  bool _hasNavigated = false;

  @override
  void initState() {
    super.initState();

    _formUserId = context.read<AuthCubit>().state.currentUser?.id;
  }

  bool _isProfileBusy(ProfileState state) {
    return state.status == ProfileStatus.updating ||
        state.status == ProfileStatus.loading;
  }

  Future<void> _submitPasswordChange() async {
    if (!mounted || _isSubmitting || _hasNavigated) {
      return;
    }

    final user = context.read<AuthCubit>().state.currentUser;

    final cubit = context.read<ProfileCubit>();

    if (user == null || user.id != _formUserId || _isProfileBusy(cubit.state)) {
      return;
    }

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      _isSubmitting = true;
      _hideCurrentPassword = true;
      _hideNewPassword = true;
      _hideConfirmPassword = true;
    });

    try {
      await cubit.changePassword(
        userId: user.id,
        currentPassword: _currentPasswordController.text,
        newPassword: _newPasswordController.text,
        confirmNewPassword: _confirmPasswordController.text,
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  void _clearPasswords() {
    _currentPasswordController.clear();
    _newPasswordController.clear();
    _confirmPasswordController.clear();
  }

  void _handleState(ProfileState state) {
    if (!mounted ||
        !_isSubmitting ||
        _hasNavigated ||
        ModalRoute.of(context)?.isCurrent != true) {
      return;
    }

    final user = context.read<AuthCubit>().state.currentUser;

    if (user == null || user.id != _formUserId) {
      return;
    }

    if (state.status == ProfileStatus.passwordChangeSuccess) {
      _hasNavigated = true;

      _clearPasswords();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.successGreen,
          content: Text(
            state.successMessage ?? 'Password changed successfully.',
          ),
        ),
      );

      if (context.canPop()) {
        context.pop();
      } else {
        context.go(RouteNames.profilePath);
      }
    } else if (state.status == ProfileStatus.error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.errorRed,
          content: Text(
            state.errorMessage ?? 'Unable to change your password.',
          ),
        ),
      );
    }
  }

  Widget _buildSecurityNotice(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return DecoratedBox(
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.all(Radius.circular(14)),
        boxShadow: AppColors.softCardShadows,
      ),
      child: Card(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: AppColors.cardSurface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(14)),
          side: BorderSide(color: AppColors.dividerBorder),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: const BoxDecoration(
                  color: AppColors.accentSkySurface,
                  borderRadius: BorderRadius.all(Radius.circular(9)),
                  border: Border.fromBorderSide(
                    BorderSide(color: Color(0xFFBAE6FD)),
                  ),
                ),
                child: const Icon(
                  Icons.security_outlined,
                  size: 18,
                  color: AppColors.accentSky,
                ),
              ),
              const SizedBox(width: AppDimensions.spaceSM),
              Expanded(
                child: Text(
                  'Your new password must contain at least 8 characters. '
                  'Password verification and local SHA-256 hashing are handled '
                  'by the business logic layer.',
                  style: textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                    height: 1.45,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildForm(BuildContext context, bool busy) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildSecurityNotice(context),
        const SizedBox(height: 14),
        DecoratedBox(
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
              padding: const EdgeInsets.all(AppDimensions.pageHorizontalPadding),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AuthTextField(
                      controller: _currentPasswordController,
                      label: 'Current Password',
                      hintText: 'Enter your current password',
                      prefixIcon: Icons.lock_outline,
                      isPassword: true,
                      obscureText: _hideCurrentPassword,
                      readOnly: busy,
                      validator: Validators.validatePassword,
                      textInputAction: TextInputAction.next,
                      onObscureTextChanged: busy
                          ? null
                          : (value) {
                              setState(() {
                                _hideCurrentPassword = value;
                              });
                            },
                    ),
                    const SizedBox(height: AppDimensions.spaceMD),
                    AuthTextField(
                      controller: _newPasswordController,
                      label: 'New Password',
                      hintText: 'Enter your new password',
                      prefixIcon: Icons.lock_outline,
                      isPassword: true,
                      obscureText: _hideNewPassword,
                      readOnly: busy,
                      validator: Validators.validatePassword,
                      textInputAction: TextInputAction.next,
                      onObscureTextChanged: busy
                          ? null
                          : (value) {
                              setState(() {
                                _hideNewPassword = value;
                              });
                            },
                    ),
                    const SizedBox(height: AppDimensions.spaceMD),
                    AuthTextField(
                      controller: _confirmPasswordController,
                      label: 'Confirm New Password',
                      hintText: 'Confirm your new password',
                      prefixIcon: Icons.lock_outline,
                      isPassword: true,
                      obscureText: _hideConfirmPassword,
                      readOnly: busy,
                      validator: (value) => Validators.validateConfirmPassword(
                        value,
                        _newPasswordController.text,
                      ),
                      onObscureTextChanged: busy
                          ? null
                          : (value) {
                              setState(() {
                                _hideConfirmPassword = value;
                              });
                            },
                    ),
                    const SizedBox(height: AppDimensions.spaceLG),
                    RotaPrimaryButton(
                      label: 'Update Password',
                      icon: Icons.lock_reset,
                      isLoading: _isSubmitting,
                      onPressed: busy ? null : _submitPasswordChange,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final navigator = Navigator.maybeOf(context);
    final canPop =
        ModalRoute.of(context)?.canPop ?? navigator?.canPop() ?? false;
    final user = context.watch<AuthCubit>().state.currentUser;

    return BlocConsumer<ProfileCubit, ProfileState>(
      listener: (context, state) => _handleState(state),
      builder: (context, state) {
        final busy = _isSubmitting || _isProfileBusy(state);

        final validAccount = user != null && user.id == _formUserId;

        return PopScope(
          canPop: !_isSubmitting && state.status != ProfileStatus.updating,
          child: Scaffold(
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
                        if (!busy) ...[
                          IconButton(
                            tooltip: MaterialLocalizations.of(
                              context,
                            ).backButtonTooltip,
                            onPressed: canPop
                                ? () => navigator?.maybePop()
                                : null,
                            style: IconButton.styleFrom(
                              backgroundColor: AppColors.cardSurface,
                              foregroundColor: AppColors.textPrimary,
                              side: const BorderSide(
                                color: AppColors.dividerBorder,
                              ),
                              shape: const RoundedRectangleBorder(
                                borderRadius: BorderRadius.all(
                                  Radius.circular(11),
                                ),
                              ),
                              minimumSize: const Size(40, 40),
                              tapTargetSize: MaterialTapTargetSize.padded,
                            ),
                            icon: const BackButtonIcon(),
                          ),
                          const SizedBox(width: AppDimensions.spaceSM),
                        ],
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Semantics(
                                header: true,
                                child: Text(
                                  'Change Password',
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
                                'Local SHA-256 password hashing',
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
                          constraints: const BoxConstraints(maxWidth: 520),
                          child: validAccount
                              ? _buildForm(context, busy)
                              : EmptyStateView(
                                  icon: Icons.lock_outline,
                                  title: 'Account Unavailable',
                                  message:
                                      'The active account has '
                                      'changed. Reopen Change '
                                      'Password to continue.',
                                  actionLabel: 'Back to Profile',
                                  onActionPressed: busy
                                      ? null
                                      : () =>
                                            context.go(RouteNames.profilePath),
                                ),
                        ),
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

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();

    super.dispose();
  }
}