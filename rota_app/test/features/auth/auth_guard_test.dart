/*
 * ============================================================================
 * FILE: test/features/auth/auth_guard_test.dart
 * OWNER: Developer 6 (Feature Screens & QA Lead)
 * PHASE: Phase 4 — QA & Business Rule Tests
 * ============================================================================
 *
 * PURPOSE:
 * Unit test suite verifying **Critical Business Rule 1 (No Guest Access &
 * `.edu` Session Enforcement)** in `AuthGuard.evaluateRedirect` and
 * `LoginWithEduMailUseCase`.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `package:flutter_test/flutter_test.dart`
 * - `lib/core/router/auth_guard.dart`
 * - `lib/core/router/route_names.dart`
 * - `lib/core/services/local_perferences_service.dart`
 * - `lib/features/auth/domain/entities/user_entity.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 1 (.edu Domain Gate & No Guest Access): Unauthenticated users (guests)
 *   attempting to access `/home`, `/courses`, `/upload`, `/objections`,
 *   `/profile`, or any sub-route are strictly redirected to `/login` (or
 *   `/onboarding` if not yet onboarded).
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `void main()` with `group('Rule 1 — AuthGuard & No Guest Access Tests', () { ... })`.
 * 2. Test Cases to Implement:
 *    - Test 1 (First Launch Onboarding Redirect): When `isOnboarded == false` and
 *      `currentUser == null`, navigating to `/home` or `/login` redirects to
 *      `RouteNames.onboardingPath`.
 *    - Test 2 (Strict Guest Access Block on All 5 Tabs): When `isOnboarded == true`
 *      and `currentUser == null`, attempting to visit `/home`, `/courses`,
 *      `/upload`, `/objections`, `/profile`, or `/courses/note/note_1` always
 *      returns `RouteNames.loginPath`.
 *    - Test 3 (Public Auth Routes Allowed When Unauthenticated): When `isOnboarded == true`
 *      and `currentUser == null`, visiting `/login`, `/signup`, or `/forgot-password`
 *      returns `null` (allowed).
 *    - Test 4 (Authenticated `.edu` Student Access): When `currentUser` has a
 *      valid `.edu.tr` email (`'student.a@rota.edu.tr'`), visiting `/home`,
 *      `/courses`, `/upload`, `/objections`, and `/profile` returns `null` (allowed).
 *    - Test 5 (Authenticated Redirect Away From Login/Signup): When `currentUser`
 *      is authenticated and visits `/login` or `/splash`, `evaluateRedirect`
 *      returns `RouteNames.homePath`.
 *    - Test 6 (Tampered Non-.edu Session Rejection): If a session `UserEntity`
 *      somehow has a non-`.edu` email (`'intruder@gmail.com'`), `AuthGuard`
 *      treats the session as unauthenticated and redirects to `RouteNames.loginPath`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement all 6 test cases verifying `AuthGuard.evaluateRedirect` across public and protected routes.
 * ============================================================================
 */
