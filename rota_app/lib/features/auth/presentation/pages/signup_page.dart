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
import '../widgets/terms_agreement_checkbox.dart';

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

  Widget _buildSectionLabel(BuildContext context, String title) {
    return Text(
      title.toUpperCase(),
      style: Theme.of(context).textTheme.labelSmall?.copyWith(
        color: AppColors.accentSky,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.7,
      ),
    );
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
        final isLoading = state.status == AuthStatus.loading;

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
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Semantics(
                              header: true,
                              child: Text(
                                AppStrings.signupTitle,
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
                              'Join the verified university community',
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
                              Radius.circular(18),
                            ),
                            boxShadow: AppColors.softCardShadows,
                          ),
                          child: Card(
                            margin: EdgeInsets.zero,
                            color: AppColors.cardSurface,
                            surfaceTintColor: Colors.transparent,
                            elevation: 0,
                            clipBehavior: Clip.antiAlias,
                            shape: const RoundedRectangleBorder(
                              borderRadius: BorderRadius.all(
                                Radius.circular(18),
                              ),
                              side: BorderSide(
                                color: AppColors.dividerBorder,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Container(
                                  height: 4,
                                  color: AppColors.accentSky,
                                ),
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
                                        _buildSectionLabel(
                                          context,
                                          'Student Identity',
                                        ),
                                        const SizedBox(
                                          height: AppDimensions.spaceSM,
                                        ),
                                        _buildField(
                                          controller: _fullNameController,
                                          label: 'Full Name',
                                          icon: Icons.person_outline,
                                          validator:
                                              Validators.validateStudentName,
                                        ),
                                        const SizedBox(
                                          height: AppDimensions.spaceMD,
                                        ),
                                        _buildField(
                                          controller: _emailController,
                                          label: 'University Email',
                                          hintText: AppStrings.eduEmailHint,
                                          icon: Icons.email_outlined,
                                          keyboardType:
                                              TextInputType.emailAddress,
                                          validator:
                                              Validators.validateEduEmail,
                                        ),
                                        const Padding(
                                          padding: EdgeInsets.symmetric(
                                            vertical: AppDimensions
                                                .pageHorizontalPadding,
                                          ),
                                          child: Divider(
                                            height: 1,
                                            color: AppColors.dividerBorder,
                                          ),
                                        ),
                                        _buildSectionLabel(
                                          context,
                                          'Academic Details',
                                        ),
                                        const SizedBox(
                                          height: AppDimensions.spaceSM,
                                        ),
                                        _buildField(
                                          controller: _universityController,
                                          label: 'University Name',
                                          icon: Icons.school_outlined,
                                          validator: _validateRequired,
                                        ),
                                        const SizedBox(
                                          height: AppDimensions.spaceMD,
                                        ),
                                        _buildField(
                                          controller: _departmentController,
                                          label: 'Department',
                                          icon: Icons.business_outlined,
                                          validator: _validateRequired,
                                        ),
                                        const SizedBox(
                                          height: AppDimensions.spaceMD,
                                        ),
                                        ExcludeSemantics(
                                          child: Text(
                                            'Semester',
                                            style: textTheme.labelLarge
                                                ?.copyWith(
                                                  fontSize: 13.5,
                                                  fontWeight: FontWeight.w600,
                                                  color:
                                                      AppColors.textPrimary,
                                                ),
                                          ),
                                        ),
                                        const SizedBox(height: 7),
                                        Semantics(
                                          label: 'Semester',
                                          child: DropdownButtonFormField<int>(
                                            initialValue: _selectedSemester,
                                            dropdownColor:
                                                AppColors.cardSurface,
                                            borderRadius:
                                                BorderRadius.circular(12),
                                            style: const TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w500,
                                              color: AppColors.textPrimary,
                                            ),
                                            decoration: const InputDecoration(
                                              prefixIcon: Icon(
                                                Icons.calendar_month_outlined,
                                                size: 19,
                                                color:
                                                    AppColors.textSecondary,
                                              ),
                                            ),
                                            items: List.generate(
                                              8,
                                              (index) => DropdownMenuItem(
                                                value: index + 1,
                                                child: Text(
                                                  'Semester ${index + 1}',
                                                ),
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
                                        ),
                                        const Padding(
                                          padding: EdgeInsets.symmetric(
                                            vertical: AppDimensions
                                                .pageHorizontalPadding,
                                          ),
                                          child: Divider(
                                            height: 1,
                                            color: AppColors.dividerBorder,
                                          ),
                                        ),
                                        _buildSectionLabel(
                                          context,
                                          'Account Security',
                                        ),
                                        const SizedBox(
                                          height: AppDimensions.spaceSM,
                                        ),
                                        _buildField(
                                          controller: _passwordController,
                                          label: 'Password',
                                          icon: Icons.lock_outline,
                                          obscureText: _obscurePassword,
                                          validator:
                                              Validators.validatePassword,
                                          onToggleVisibility: () {
                                            setState(() {
                                              _obscurePassword =
                                                  !_obscurePassword;
                                            });
                                          },
                                        ),
                                        const SizedBox(
                                          height: AppDimensions.spaceMD,
                                        ),
                                        _buildField(
                                          controller:
                                              _confirmPasswordController,
                                          label: 'Confirm Password',
                                          icon: Icons.lock_outline,
                                          obscureText:
                                              _obscureConfirmPassword,
                                          validator: (value) =>
                                              Validators
                                                  .validateConfirmPassword(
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
                                        const SizedBox(
                                          height: AppDimensions
                                              .pageHorizontalPadding,
                                        ),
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
                                        const SizedBox(
                                          height: AppDimensions.spaceLG,
                                        ),
                                        RotaPrimaryButton(
                                          label: 'Create .edu Account',
                                          isLoading: isLoading,
                                          onPressed: isLoading
                                              ? null
                                              : _submitSignup,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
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