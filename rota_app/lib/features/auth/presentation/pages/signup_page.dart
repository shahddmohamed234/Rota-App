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

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/rota_primary_button.dart';
import '../../../../core/widgets/rota_wave_header.dart';
import '../widgets/auth_text_field.dart';
import '../widgets/terms_agreement_checkbox.dart';
import '../../../../core/router/route_names.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final _formKey = GlobalKey<FormState>();

  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _universityController = TextEditingController();
  final _departmentController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  int _selectedSemester = 3;
  bool _acceptedTerms = false;
  String? _termsError;

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  String? _validateRequired(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'This field is required.';
    }
    return null;
  }

  Future<void> _submitSignup() async {
    final authCubit = context.read<AuthCubit>();

    if (authCubit.state.status == AuthStatus.loading) return;

    final isFormValid = _formKey.currentState!.validate();

    setState(() {
      _termsError = _acceptedTerms
          ? null
          : 'Please accept the academic integrity policy.';
    });

    if (!isFormValid || !_acceptedTerms) return;

    FocusScope.of(context).unfocus();

    await authCubit.register(
      fullName: _fullNameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text,
      university: _universityController.text.trim(),
      department: _departmentController.text.trim(),
      semester: _selectedSemester,
      acceptedTerms: _acceptedTerms,
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required String? Function(String?) validator,
    String? hintText,
    TextInputType keyboardType = TextInputType.text,
    bool obscureText = false,
    VoidCallback? onToggleVisibility,
  }) {
    return AuthTextField(
      controller: controller,
      label: label,
      hintText: hintText ?? 'Enter $label',
      prefixIcon: icon,
      keyboardType: keyboardType,
      validator: validator,
      showEduBadge: controller == _emailController,
      isPassword: onToggleVisibility != null,
      obscureText: obscureText,
      onObscureTextChanged: onToggleVisibility == null
          ? null
          : (_) => onToggleVisibility(),
      textInputAction: TextInputAction.next,
    );
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _universityController.dispose();
    _departmentController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listener: (context, state) {
        if (ModalRoute.of(context)?.isCurrent != true) return;
        if (state.status == AuthStatus.authenticated) {
          context.go(RouteNames.homePath);
        } else if (state.status == AuthStatus.error) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage ?? 'Registration failed.'),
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
                    title: AppStrings.signupTitle,
                    subtitle: 'Join the verified university community',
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
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _buildField(
                                controller: _fullNameController,
                                label: 'Full Name',
                                icon: Icons.person_outline,
                                validator: Validators.validateStudentName,
                              ),
                              const SizedBox(height: 16),
                              _buildField(
                                controller: _emailController,
                                label: 'University Email',
                                hintText: AppStrings.eduEmailHint,
                                icon: Icons.email_outlined,
                                keyboardType: TextInputType.emailAddress,
                                validator: Validators.validateEduEmail,
                              ),
                              const SizedBox(height: 16),
                              _buildField(
                                controller: _universityController,
                                label: 'University Name',
                                icon: Icons.school_outlined,
                                validator: _validateRequired,
                              ),
                              const SizedBox(height: 16),
                              _buildField(
                                controller: _departmentController,
                                label: 'Department',
                                icon: Icons.business_outlined,
                                validator: _validateRequired,
                              ),
                              const SizedBox(height: 16),
                              DropdownButtonFormField<int>(
                                initialValue: _selectedSemester,
                                decoration: const InputDecoration(
                                  labelText: 'Semester',
                                  prefixIcon: Icon(
                                    Icons.calendar_month_outlined,
                                    color: AppColors.primaryNavy,
                                  ),
                                  border: OutlineInputBorder(),
                                ),
                                items: List.generate(
                                  8,
                                  (index) => DropdownMenuItem(
                                    value: index + 1,
                                    child: Text('Semester ${index + 1}'),
                                  ),
                                ),
                                onChanged: (value) {
                                  if (value != null) {
                                    setState(() {
                                      _selectedSemester = value;
                                    });
                                  }
                                },
                              ),
                              const SizedBox(height: 16),
                              _buildField(
                                controller: _passwordController,
                                label: 'Password',
                                icon: Icons.lock_outline,
                                obscureText: _obscurePassword,
                                validator: Validators.validatePassword,
                                onToggleVisibility: () {
                                  setState(() {
                                    _obscurePassword = !_obscurePassword;
                                  });
                                },
                              ),
                              const SizedBox(height: 16),
                              _buildField(
                                controller: _confirmPasswordController,
                                label: 'Confirm Password',
                                icon: Icons.lock_outline,
                                obscureText: _obscureConfirmPassword,
                                validator: (value) =>
                                    Validators.validateConfirmPassword(
                                      value,
                                      _passwordController.text,
                                    ),
                                onToggleVisibility: () {
                                  setState(() {
                                    _obscureConfirmPassword =
                                        !_obscureConfirmPassword;
                                  });
                                },
                              ),
                              const SizedBox(height: 20),

                              TermsAgreementCheckbox(
                                value: _acceptedTerms,
                                errorText: _termsError,
                                onChanged: (value) {
                                  setState(() {
                                    _acceptedTerms = value;
                                    if (_acceptedTerms) {
                                      _termsError = null;
                                    }
                                  });
                                },
                              ),
                              const SizedBox(height: 24),
                              RotaPrimaryButton(
                                label: 'Create .edu Account',
                                isLoading: state.status == AuthStatus.loading,
                                onPressed: state.status == AuthStatus.loading
                                    ? null
                                    : _submitSignup,
                              ),
                            ],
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
}
