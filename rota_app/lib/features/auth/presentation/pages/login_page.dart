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

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;

  Future<void> _fillDemoAccount(String email) async {
    final authCubit = context.read<AuthCubit>();
    if (authCubit.state.status == AuthStatus.loading) return;

    setState(() {
      _emailController.text = email;
      _passwordController.text = 'Rota2026!';
    });

    await _submitLogin();
  }

  Future<void> _submitLogin() async {
    if (!_formKey.currentState!.validate()) return;

    final authCubit = context.read<AuthCubit>();

    if (authCubit.state.status == AuthStatus.loading) return;

    FocusScope.of(context).unfocus();

    await authCubit.login(
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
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
            SnackBar(content: Text(state.errorMessage ?? 'Login failed.')),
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
                    title: AppStrings.loginTitle,
                    subtitle: 'Sign in with your university .edu email',
                  ),
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Card(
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
                                  AuthTextField(
                                    controller: _emailController,
                                    label: 'University Email',
                                    hintText: AppStrings.eduEmailHint,
                                    prefixIcon: Icons.email_outlined,
                                    showEduBadge: true,
                                    keyboardType: TextInputType.emailAddress,
                                    textInputAction: TextInputAction.next,
                                    validator: Validators.validateEduEmail,
                                  ),
                                  const SizedBox(height: 20),
                                  AuthTextField(
                                    controller: _passwordController,
                                    label: 'Password',
                                    hintText: 'Enter your password',
                                    prefixIcon: Icons.lock_outline,
                                    isPassword: true,
                                    obscureText: _obscurePassword,
                                    onObscureTextChanged: (value) {
                                      setState(() {
                                        _obscurePassword = value;
                                      });
                                    },
                                    validator: Validators.validatePassword,
                                    textInputAction: TextInputAction.done,
                                  ),
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: TextButton(
                                      onPressed:
                                          state.status == AuthStatus.loading
                                          ? null
                                          : () => context.push(
                                              RouteNames.forgotPasswordPath,
                                            ),
                                      child: const Text('Forgot Password?'),
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  RotaPrimaryButton(
                                    label: 'Sign In',
                                    isLoading:
                                        state.status == AuthStatus.loading,
                                    onPressed:
                                        state.status == AuthStatus.loading
                                        ? null
                                        : _submitLogin,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        Card(
                          color: AppColors.accentTurquoiseSurface,
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Offline Demo Quick-Fill',
                                  style: TextStyle(
                                    color: AppColors.primaryNavy,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    ActionChip(
                                      label: const Text(
                                        'Fill Student A (Owner)',
                                      ),
                                      onPressed:
                                          state.status == AuthStatus.loading
                                          ? null
                                          : () {
                                              _fillDemoAccount(
                                                'student.a@rota.edu.tr',
                                              );
                                            },
                                    ),
                                    ActionChip(
                                      label: const Text(
                                        'Fill Student B (Reviewer)',
                                      ),
                                      onPressed:
                                          state.status == AuthStatus.loading
                                          ? null
                                          : () {
                                              _fillDemoAccount(
                                                'student.b@rota.edu.tr',
                                              );
                                            },
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Wrap(
                          alignment: WrapAlignment.center,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            const Text("Don't have an account?"),
                            TextButton(
                              onPressed: state.status == AuthStatus.loading
                                  ? null
                                  : () => context.push(RouteNames.signupPath),
                              child: const Text('Sign Up'),
                            ),
                          ],
                        ),
                      ],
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
