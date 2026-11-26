/*
 * ============================================================================
 * FILE: lib/core/router/auth_guard.dart
 * OWNER: Developer 1 (Team Lead & Core Architecture)
 * PHASE: Phase 1 — Core Services, DTOs, Utils, Shared Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Implements the synchronous/asynchronous `GoRouter` redirect guard that
 * enforces strict authentication and `.edu` domain verification on every route
 * transition, preventing any unauthenticated guest browsing.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/router/route_names.dart`
 * - `lib/core/config/app_config.dart`
 * - `lib/core/services/local_perferences_service.dart`
 * - `lib/features/auth/domain/entities/user_entity.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 1 (.edu Domain Gate & No Guest Access): Guest browsing is strictly
 *   blocked. Any attempt to navigate to `/home`, `/courses`, `/upload`,
 *   `/objections`, `/profile`, or any nested route without a valid active
 *   session (`currentUser != null` and email ending with `.edu` or `.edu.tr`)
 *   is immediately redirected to `RouteNames.loginPath` (or `onboardingPath` if
 *   first launch).
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class AuthGuard` with injected dependencies or callback getters:
 *    - `final LocalPreferencesService preferencesService;`
 *    - `final UserEntity? Function() getActiveUser;`
 * 2. Implement core redirect evaluation method:
 *    `String? evaluateRedirect({required String targetLocation})`:
 *    - Step 1: Allow `RouteNames.splashPath` during initial boot.
 *    - Step 2: Check `preferencesService.isOnboarded`. If `false` and
 *      `targetLocation != RouteNames.onboardingPath`, return `RouteNames.onboardingPath`.
 *    - Step 3: Retrieve `final UserEntity? user = getActiveUser();` and check
 *      if `user != null` AND `user.email` ends with `.edu` or `.edu.tr` (case-insensitive).
 *    - Step 4: Determine `final bool isPublicAuthRoute = targetLocation == RouteNames.loginPath || targetLocation == RouteNames.signupPath || targetLocation == RouteNames.forgotPasswordPath || targetLocation == RouteNames.onboardingPath;`.
 *    - Step 5: If `!isAuthenticated` and `!isPublicAuthRoute`, strictly block
 *      guest access by returning `RouteNames.loginPath`.
 *    - Step 6: If `isAuthenticated` and (`isPublicAuthRoute` || `targetLocation == RouteNames.splashPath`),
 *      redirect to `RouteNames.homePath`.
 *    - Step 7: Otherwise return `null` (permit navigation).
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `AuthGuard` with `evaluateRedirect({required String targetLocation})`.
 * - [ ] Enforce both active session presence and `.edu` / `.edu.tr` domain suffix check.
 * - [ ] Ensure `AuthGuard` is pure enough to be unit-tested directly in `test/features/auth/auth_guard_test.dart`.
 * ============================================================================
 */
