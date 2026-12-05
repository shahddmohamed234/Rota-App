/*
 * ============================================================================
 * FILE: lib/features/profile/presentation/pages/change_password_page.dart
 * OWNER: Developer 6 (Feature Screens & QA Lead)
 * PHASE: Phase 3 — Screens & App Wiring
 * ============================================================================
 *
 * PURPOSE:
 * Form screen allowing the authenticated student to update their password by
 * verifying their current password against its stored SHA-256 hash and saving
 * the new SHA-256 password hash in Hive.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/constants/app_colors.dart`
 * - `lib/core/constants/app_dimensions.dart`
 * - `lib/core/utils/validators.dart`
 * - `lib/core/widgets/rota_primary_button.dart`
 * - `lib/core/widgets/rota_wave_header.dart`
 * - `lib/features/auth/presentation/cubit/auth_cubit.dart`
 * - `lib/features/auth/presentation/widgets/auth_text_field.dart`
 * - `lib/features/profile/presentation/cubit/profile_cubit.dart`
 * - `lib/features/profile/presentation/cubit/profile_state.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 1 (Local SHA-256 Password Hashing): Validates current password,
 *   8+ character new password, and confirmation match before persisting the
 *   new SHA-256 hash via `ProfileCubit.changePassword`.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class ChangePasswordPage extends StatefulWidget`:
 *    - Controllers: `_currentPasswordController`, `_newPasswordController`, `_confirmPasswordController`.
 * 2. UI Layout:
 *    - `RotaWaveHeader(title: 'Change Password', subtitle: 'Protected locally with SHA-256 hashing', showBackButton: true)`
 *    - 3 password `AuthTextField` widgets (`isPassword: true`).
 *    - `RotaPrimaryButton(label: 'Update Password', onPressed: _submitPasswordChange)`.
 * 3. `BlocListener<ProfileCubit, ProfileState>`:
 *    - On `ProfileStatus.passwordChangeSuccess`, shows success `SnackBar` and pops the route.
 *    - On `ProfileStatus.error`, shows error `SnackBar`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `ChangePasswordPage` wired to `ProfileCubit.changePassword`.
 * ============================================================================
 */

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/rota_primary_button.dart';
import '../../../../core/widgets/rota_wave_header.dart';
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

  Widget _buildSecurityNotice() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.accentTurquoiseSurface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.security_outlined, color: AppColors.primaryNavy),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'Your new password must contain at least '
              '8 characters. Password verification and '
              'local SHA-256 hashing are handled by '
              'the business logic layer.',
              style: TextStyle(color: AppColors.primaryNavy),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildForm(bool busy) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildSecurityNotice(),
          const SizedBox(height: 24),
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
          const SizedBox(height: 16),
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
          const SizedBox(height: 16),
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
          const SizedBox(height: 24),
          RotaPrimaryButton(
            label: 'Update Password',
            icon: Icons.lock_reset,
            isLoading: _isSubmitting,
            onPressed: busy ? null : _submitPasswordChange,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    RotaWaveHeader(
                      title: 'Change Password',
                      subtitle: 'Local SHA-256 password hashing',
                      showBackButton: !busy,
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: validAccount
                          ? _buildForm(busy)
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
                                  : () => context.go(RouteNames.profilePath),
                            ),
                    ),
                  ],
                ),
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
