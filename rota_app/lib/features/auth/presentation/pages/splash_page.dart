import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/services/local_perferences_service.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  bool _hasNavigated = false;

  @override
  void initState() {
    super.initState();

    // Session checking is already performed during DI initialization.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      _handleAuthState(context.read<AuthCubit>().state);
    });
  }

  void _handleAuthState(AuthState state) {
    if (!mounted || _hasNavigated) return;

    if (state.status == AuthStatus.authenticated) {
      _hasNavigated = true;
      context.go(RouteNames.homePath);
      return;
    }

    if (state.status == AuthStatus.unauthenticated ||
        state.status == AuthStatus.error) {
      final preferences = sl<LocalPreferencesService>();

      _hasNavigated = true;

      context.go(
        preferences.isOnboarded
            ? RouteNames.loginPath
            : RouteNames.onboardingPath,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) => _handleAuthState(state),
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBackground,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: AppColors.primaryNavy,
                      borderRadius: const BorderRadius.all(Radius.circular(22)),
                      border: Border.all(
                        color: AppColors.accentSky.withValues(alpha: 0.45),
                        width: 1.5,
                      ),
                      boxShadow: AppColors.softCardShadows,
                    ),
                    child: const Icon(
                      Icons.explore_outlined,
                      size: 40,
                      color: AppColors.accentTurquoiseLight,
                    ),
                  ),
                  const SizedBox(height: 22),
                  Text(
                    'ROTA',
                    textAlign: TextAlign.center,
                    style: textTheme.displaySmall?.copyWith(
                      fontSize: 34,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 5,
                      color: AppColors.primaryNavy,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Student Notes System',
                    textAlign: TextAlign.center,
                    style: textTheme.bodyMedium?.copyWith(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: const BoxDecoration(
                      color: AppColors.accentSkySurface,
                      borderRadius: BorderRadius.all(Radius.circular(999)),
                      border: Border.fromBorderSide(
                        BorderSide(color: Color(0xFFBAE6FD)),
                      ),
                    ),
                    child: Text(
                      'Verified .edu Academic Library',
                      style: textTheme.labelSmall?.copyWith(
                        color: AppColors.accentSky,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ),
                  const SizedBox(height: 44),
                  const SizedBox.square(
                    dimension: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      strokeCap: StrokeCap.round,
                      color: AppColors.accentSky,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}