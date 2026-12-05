/*
 * ============================================================================
 * FILE: lib/features/profile/presentation/pages/edit_profile_page.dart
 * OWNER: Developer 6 (Feature Screens & QA Lead)
 * PHASE: Phase 3 — Screens & App Wiring
 * ============================================================================
 *
 * PURPOSE:
 * Allows the authenticated student to edit their full name, university,
 * department, semester, and student number while keeping their verified `.edu`
 * email address read-only.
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
 * - Rule 1 (.edu Domain Gate): The verified `.edu` / `.edu.tr` email is shown
 *   as a read-only verified field so a user cannot change their email to a
 *   non-educational domain post-registration.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class EditProfilePage extends StatefulWidget`:
 *    - Pre-populates `_fullNameController`, `_emailController` (`readOnly: true`), `_universityController`, `_departmentController`, `_studentNumberController`, and `_selectedSemester` from `context.read<AuthCubit>().state.currentUser!`.
 * 2. Form & Submission:
 *    - Validates inputs and calls `context.read<ProfileCubit>().updateProfile(...)`.
 *    - `BlocListener<ProfileCubit, ProfileState>`: on `ProfileStatus.updateSuccess`, shows a green `SnackBar` and calls `context.pop()`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `EditProfilePage` with pre-populated controllers and `ProfileCubit.updateProfile` binding.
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

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _fullNameController;
  late final TextEditingController _emailController;
  late final TextEditingController _universityController;
  late final TextEditingController _departmentController;
  late final TextEditingController _studentNumberController;

  late final String? _formUserId;
  late int _selectedSemester;

  bool _isSaving = false;
  bool _hasNavigated = false;

  @override
  void initState() {
    super.initState();

    final user = context.read<AuthCubit>().state.currentUser;

    _formUserId = user?.id;

    _fullNameController = TextEditingController(text: user?.fullName ?? '');

    _emailController = TextEditingController(text: user?.email ?? '');

    _universityController = TextEditingController(text: user?.university ?? '');

    _departmentController = TextEditingController(text: user?.department ?? '');

    _studentNumberController = TextEditingController(
      text: user?.studentNumber ?? '',
    );

    _selectedSemester = user?.semester ?? 1;
  }

  String? _validateRequired(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'This field is required.';
    }

    return null;
  }

  bool _isProfileBusy(ProfileState state) {
    return state.status == ProfileStatus.updating ||
        state.status == ProfileStatus.loading;
  }

  Future<void> _saveProfile() async {
    if (!mounted || _isSaving || _hasNavigated) {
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

    setState(() => _isSaving = true);

    try {
      await cubit.updateProfile(
        userId: user.id,
        fullName: _fullNameController.text.trim(),
        university: _universityController.text.trim(),
        department: _departmentController.text.trim(),
        semester: _selectedSemester,
        studentNumber: _studentNumberController.text.trim(),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  void _handleState(ProfileState state) {
    if (!mounted ||
        !_isSaving ||
        _hasNavigated ||
        ModalRoute.of(context)?.isCurrent != true) {
      return;
    }

    final user = context.read<AuthCubit>().state.currentUser;

    if (user == null || user.id != _formUserId) {
      return;
    }

    if (state.status == ProfileStatus.updateSuccess) {
      _hasNavigated = true;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.successGreen,
          content: Text(
            state.successMessage ?? 'Profile updated successfully.',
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
          content: Text(state.errorMessage ?? 'Unable to update your profile.'),
        ),
      );
    }
  }

  Widget _buildForm(bool busy) {
    final semesters = <int>{
      ...List.generate(8, (index) => index + 1),
      _selectedSemester,
    }.toList()..sort();

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AuthTextField(
            controller: _fullNameController,
            label: 'Full Name',
            hintText: 'Enter your full name',
            prefixIcon: Icons.person_outline,
            validator: Validators.validateStudentName,
            readOnly: busy,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 16),
          AuthTextField(
            controller: _emailController,
            label: 'Verified University Email',
            hintText: 'University email address',
            prefixIcon: Icons.email_outlined,
            showEduBadge: true,
            readOnly: true,
            validator: Validators.validateEduEmail,
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 8),
          const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.lock_outline, size: 16, color: AppColors.successGreen),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Your verified university email '
                  'address cannot be changed.',
                  style: TextStyle(color: AppColors.successGreen, fontSize: 12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          AuthTextField(
            controller: _universityController,
            label: 'University',
            hintText: 'Enter your university',
            prefixIcon: Icons.school_outlined,
            validator: _validateRequired,
            readOnly: busy,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 16),
          AuthTextField(
            controller: _departmentController,
            label: 'Department',
            hintText: 'Enter your department',
            prefixIcon: Icons.account_balance_outlined,
            validator: _validateRequired,
            readOnly: busy,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<int>(
            initialValue: _selectedSemester,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: 'Current Semester',
              prefixIcon: const Icon(
                Icons.calendar_today_outlined,
                color: AppColors.primaryNavy,
              ),
              filled: true,
              fillColor: AppColors.cardSurface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            items: semesters.map((semester) {
              return DropdownMenuItem<int>(
                value: semester,
                child: Text('Semester $semester'),
              );
            }).toList(),
            onChanged: busy
                ? null
                : (value) {
                    if (value != null) {
                      setState(() {
                        _selectedSemester = value;
                      });
                    }
                  },
            validator: (value) {
              if (value == null || value < 1 || value > 8) {
                return 'Select a semester from 1 to 8.';
              }

              return null;
            },
          ),
          const SizedBox(height: 16),
          AuthTextField(
            controller: _studentNumberController,
            label: 'Student Number (Optional)',
            hintText: 'Enter your student number',
            prefixIcon: Icons.badge_outlined,
            readOnly: busy,
          ),
          const SizedBox(height: 24),
          RotaPrimaryButton(
            label: 'Save Changes',
            icon: Icons.save_outlined,
            isLoading: _isSaving,
            onPressed: busy ? null : _saveProfile,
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
        final busy = _isSaving || _isProfileBusy(state);

        final validAccount = user != null && user.id == _formUserId;

        return PopScope(
          canPop: !_isSaving && state.status != ProfileStatus.updating,
          child: Scaffold(
            backgroundColor: AppColors.scaffoldBackground,
            body: SafeArea(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    RotaWaveHeader(
                      title: 'Edit Student Profile',
                      subtitle: 'Update your academic information',
                      showBackButton: !busy,
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: validAccount
                          ? _buildForm(busy)
                          : EmptyStateView(
                              icon: Icons.person_outline,
                              title: 'Account Unavailable',
                              message:
                                  'The active account has '
                                  'changed. Reopen Edit '
                                  'Profile to continue.',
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
    _fullNameController.dispose();
    _emailController.dispose();
    _universityController.dispose();
    _departmentController.dispose();
    _studentNumberController.dispose();

    super.dispose();
  }
}
