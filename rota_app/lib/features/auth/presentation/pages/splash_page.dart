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
