/*
 * ============================================================================
 * FILE: lib/features/auth/presentation/pages/splash_page.dart
 * OWNER: Developer 6 (Feature Screens & QA Lead)
 * PHASE: Phase 3 — Screens & App Wiring
 * ============================================================================
 *
 * PURPOSE:
 * Initial launch screen that triggers `AuthCubit.checkSession()`, displays the
 * ROTA brand identity (Dark Navy Blue & Turquoise emblem), and routes the user
 * to Onboarding, Login, or Home Dashboard based on session state.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/constants/app_colors.dart`
 * - `lib/core/constants/app_strings.dart`
 * - `lib/core/router/route_names.dart`
 * - `lib/core/services/local_perferences_service.dart`
 * - `lib/features/auth/presentation/cubit/auth_cubit.dart`
 * - `lib/features/auth/presentation/cubit/auth_state.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 1 (.edu Domain Gate & No Guest Access): Never allows bypassing login into
 *   `/home`. If `AuthCubit` resolves `unauthenticated`, routes strictly to
 *   `OnboardingPage` (if first launch) or `LoginPage`.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class SplashPage extends StatefulWidget`:
 *    - In `initState()`, invokes `context.read<AuthCubit>().checkSession()`.
 * 2. `BlocListener<AuthCubit, AuthState>`:
 *    - When `state.status == AuthStatus.authenticated` -> `context.go(RouteNames.homePath)`.
 *    - When `state.status == AuthStatus.unauthenticated`:
 *      - Checks `sl<LocalPreferencesService>().isOnboarded`.
 *      - If `false` -> `context.go(RouteNames.onboardingPath)`.
 *      - If `true` -> `context.go(RouteNames.loginPath)`.
 * 3. UI Structure:
 *    - Full-screen Dark Navy Blue gradient background with centered Turquoise
 *      ROTA academic compass/book emblem, `"ROTA"` title, `"Student Notes System"`
 *      subtitle, and Turquoise `CircularProgressIndicator`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `SplashPage` triggering `AuthCubit.checkSession()`.
 * - [ ] Bind `BlocListener<AuthCubit, AuthState>` to route to Onboarding, Login, or Home.
 * ============================================================================
 */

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
    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) => _handleAuthState(state),
      child: Scaffold(
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: AppColors.navyTurquoiseGradient,
          ),
          child: const SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.explore_outlined,
                      size: 100,
                      color: AppColors.accentTurquoise,
                    ),
                    SizedBox(height: 24),
                    Text(
                      'ROTA',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 6,
                        color: AppColors.textOnNavy,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Student Notes System',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 18,
                        color: AppColors.accentTurquoiseLight,
                      ),
                    ),
                    SizedBox(height: 48),
                    CircularProgressIndicator(color: AppColors.accentTurquoise),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
