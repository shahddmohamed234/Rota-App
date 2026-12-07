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
    final textTheme = Theme.of(context).textTheme;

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
        final isLoading = state.status == AuthStatus.loading;

        return Scaffold(
          backgroundColor: AppColors.scaffoldBackground,
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.pageHorizontalPadding,
                  vertical: AppDimensions.spaceLG,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: AppColors.primaryNavy,
                              borderRadius: const BorderRadius.all(
                                Radius.circular(12),
                              ),
                              border: Border.all(
                                color: AppColors.accentSky.withValues(
                                  alpha: 0.45,
                                ),
                                width: 1.5,
                              ),
                              boxShadow: AppColors.softCardShadows,
                            ),
                            child: const Icon(
                              Icons.explore_outlined,
                              size: 20,
                              color: AppColors.accentTurquoiseLight,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            'ROTA',
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              letterSpacing: 2.2,
                              color: AppColors.primaryNavy,
                            ),
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4.5,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.accentSkySurface,
                              borderRadius: const BorderRadius.all(
                                Radius.circular(AppDimensions.radiusPill),
                              ),
                              border: Border.all(
                                color: const Color(0xFFBAE6FD),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.verified_rounded,
                                  size: 13,
                                  color: AppColors.accentSky,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '.edu Verified',
                                  style: textTheme.labelSmall?.copyWith(
                                    color: AppColors.accentSky,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.2,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppDimensions.spaceLG),
                      Semantics(
                        header: true,
                        child: Text(
                          AppStrings.loginTitle,
                          style: textTheme.headlineMedium?.copyWith(
                            fontSize: 26,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.5,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Sign in with your university .edu email',
                        style: textTheme.bodyMedium?.copyWith(
                          color: AppColors.textSecondary,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: AppDimensions.spaceLG),
                      DecoratedBox(
                        decoration: const BoxDecoration(
                          borderRadius: BorderRadius.all(Radius.circular(18)),
                          boxShadow: AppColors.softCardShadows,
                        ),
                        child: Card(
                          margin: EdgeInsets.zero,
                          color: AppColors.cardSurface,
                          surfaceTintColor: Colors.transparent,
                          elevation: 0,
                          clipBehavior: Clip.antiAlias,
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.all(Radius.circular(18)),
                            side: BorderSide(color: AppColors.dividerBorder),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Container(height: 4, color: AppColors.accentSky),
                              Padding(
                                padding: const EdgeInsets.all(
                                  AppDimensions.pageHorizontalPadding,
                                ),
                                child: Form(
                                  key: _formKey,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      AuthTextField(
                                        controller: _emailController,
                                        label: 'University Email',
                                        hintText: AppStrings.eduEmailHint,
                                        prefixIcon: Icons.email_outlined,
                                        showEduBadge: true,
                                        keyboardType:
                                            TextInputType.emailAddress,
                                        textInputAction: TextInputAction.next,
                                        validator: Validators.validateEduEmail,
                                      ),
                                      const SizedBox(
                                        height: AppDimensions.spaceMD,
                                      ),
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
                                      const SizedBox(
                                        height: AppDimensions.spaceXXS,
                                      ),
                                      Align(
                                        alignment: Alignment.centerRight,
                                        child: TextButton(
                                          onPressed: isLoading
                                              ? null
                                              : () => context.push(
                                                  RouteNames.forgotPasswordPath,
                                                ),
                                          style: TextButton.styleFrom(
                                            foregroundColor:
                                                AppColors.accentSky,
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: AppDimensions.spaceXS,
                                              vertical: AppDimensions.spaceXS,
                                            ),
                                          ),
                                          child: const Text('Forgot Password?'),
                                        ),
                                      ),
                                      const SizedBox(
                                        height: AppDimensions.spaceSM,
                                      ),
                                      RotaPrimaryButton(
                                        label: 'Sign In',
                                        isLoading: isLoading,
                                        onPressed: isLoading
                                            ? null
                                            : _submitLogin,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: AppDimensions.spaceMD),
                      DecoratedBox(
                        decoration: const BoxDecoration(
                          borderRadius: BorderRadius.all(Radius.circular(16)),
                          boxShadow: AppColors.softCardShadows,
                        ),
                        child: Card(
                          margin: EdgeInsets.zero,
                          color: AppColors.cardSurface,
                          surfaceTintColor: Colors.transparent,
                          elevation: 0,
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.all(Radius.circular(16)),
                            side: BorderSide(color: AppColors.dividerBorder),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(
                              AppDimensions.spaceMD,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 30,
                                      height: 30,
                                      decoration: BoxDecoration(
                                        color: AppColors.accentSkySurface,
                                        borderRadius: const BorderRadius.all(
                                          Radius.circular(9),
                                        ),
                                        border: Border.all(
                                          color: const Color(0xFFBAE6FD),
                                        ),
                                      ),
                                      child: const Icon(
                                        Icons.bolt_rounded,
                                        size: 16,
                                        color: AppColors.accentSky,
                                      ),
                                    ),
                                    const SizedBox(
                                      width: AppDimensions.spaceXS,
                                    ),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Offline Demo Quick-Fill',
                                            style: textTheme.titleSmall
                                                ?.copyWith(
                                                  color: AppColors.textPrimary,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                          ),
                                          Text(
                                            'One-tap local evaluation accounts',
                                            style: textTheme.bodySmall
                                                ?.copyWith(
                                                  color: AppColors.textMuted,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: AppDimensions.spaceSM),
                                Wrap(
                                  spacing: AppDimensions.spaceXS,
                                  runSpacing: AppDimensions.spaceXS,
                                  children: [
                                    ActionChip(
                                      avatar: const Icon(
                                        Icons.person_outline_rounded,
                                        size: 16,
                                        color: AppColors.primaryNavy,
                                      ),
                                      label: const Text(
                                        'Fill Student A (Owner)',
                                      ),
                                      backgroundColor:
                                          AppColors.scaffoldBackground,
                                      onPressed: isLoading
                                          ? null
                                          : () {
                                              _fillDemoAccount(
                                                'student.a@rota.edu.tr',
                                              );
                                            },
                                    ),
                                    ActionChip(
                                      avatar: const Icon(
                                        Icons.rate_review_outlined,
                                        size: 16,
                                        color: AppColors.accentSky,
                                      ),
                                      label: const Text(
                                        'Fill Student B (Reviewer)',
                                      ),
                                      backgroundColor:
                                          AppColors.scaffoldBackground,
                                      onPressed: isLoading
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
                      ),
                      const SizedBox(height: AppDimensions.spaceMD),
                      Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            "Don't have an account?",
                            style: textTheme.bodyMedium?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                          TextButton(
                            onPressed: isLoading
                                ? null
                                : () => context.push(RouteNames.signupPath),
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.accentSky,
                            ),
                            child: const Text('Sign Up'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}