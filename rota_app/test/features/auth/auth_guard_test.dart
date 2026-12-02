/*
 * ============================================================================
 * FILE: test/features/auth/auth_guard_test.dart
 * OWNER: Developer 6 (Feature Screens & QA Lead)
 * PHASE: Phase 4 â€” QA & Business Rule Tests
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
 * 1. Create `void main()` with `group('Rule 1 â€” AuthGuard & No Guest Access Tests', () { ... })`.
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
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:rota_app/core/router/auth_guard.dart';
import 'package:rota_app/core/router/route_names.dart';
import 'package:rota_app/core/services/local_perferences_service.dart';
import 'package:rota_app/features/auth/domain/entities/user_entity.dart';

class MockLocalPreferencesService extends Mock
    implements LocalPreferencesService {}

void main() {
  late MockLocalPreferencesService preferencesService;
  late AuthGuard authGuard;
  UserEntity? currentUser;

  UserEntity createUser(String email) {
    return UserEntity(
      id: 'user_student_a',
      fullName: 'Student A',
      email: email,
      university: 'ROTA Technical University',
      department: 'Computer Engineering',
      semester: 4,
      studentNumber: '20260001',
      createdAt: DateTime(2026, 11, 28),
    );
  }

  setUp(() {
    preferencesService = MockLocalPreferencesService();
    currentUser = null;

    when(() => preferencesService.isOnboarded).thenReturn(true);

    authGuard = AuthGuard(
      preferencesService: preferencesService,
      getActiveUser: () => currentUser,
    );
  });

  group('Rule 1 â€” AuthGuard & No Guest Access Tests', () {
    test('Test 1: First launch redirects to onboarding', () {
      when(() => preferencesService.isOnboarded).thenReturn(false);

      currentUser = null;

      for (final route in [RouteNames.homePath, RouteNames.loginPath]) {
        expect(
          authGuard.evaluatedRedirect(targetLocation: route),
          RouteNames.onboardingPath,
        );
      }
    });

    test('Test 2: Guest access blocked on all protected tabs', () {
      currentUser = null;

      final protectedRoutes = [
        RouteNames.homePath,
        RouteNames.coursesPath,
        RouteNames.uploadPath,
        RouteNames.objectionsPath,
        RouteNames.profilePath,
        '/courses/note/note_1',
      ];

      for (final route in protectedRoutes) {
        expect(
          authGuard.evaluatedRedirect(targetLocation: route),
          RouteNames.loginPath,
          reason: 'Guest access must be blocked for $route',
        );
      }
    });

    test('Test 3: Public authentication routes are allowed', () {
      currentUser = null;

      final publicRoutes = [
        RouteNames.loginPath,
        RouteNames.signupPath,
        RouteNames.forgotPasswordPath,
      ];

      for (final route in publicRoutes) {
        expect(authGuard.evaluatedRedirect(targetLocation: route), isNull);
      }
    });

    test('Test 4: Authenticated edu student can access all tabs', () {
      currentUser = createUser('student.a@rota.edu.tr');

      final protectedRoutes = [
        RouteNames.homePath,
        RouteNames.coursesPath,
        RouteNames.uploadPath,
        RouteNames.objectionsPath,
        RouteNames.profilePath,
      ];

      for (final route in protectedRoutes) {
        expect(authGuard.evaluatedRedirect(targetLocation: route), isNull);
      }
    });

    test('Test 5: Authenticated student redirects to home', () {
      currentUser = createUser('student.a@rota.edu.tr');

      final authRoutes = [
        RouteNames.loginPath,
        RouteNames.signupPath,
        RouteNames.splashPath,
      ];

      for (final route in authRoutes) {
        expect(
          authGuard.evaluatedRedirect(targetLocation: route),
          RouteNames.homePath,
        );
      }
    });

    test('Invalid edu.tr domain without required dot is rejected', () {
      currentUser = createUser('student.a@rotaedu.tr');

      expect(
        authGuard.evaluatedRedirect(targetLocation: RouteNames.homePath),
        RouteNames.loginPath,
      );
    });
    test('Test 6: Tampered non-edu session is rejected', () {
      currentUser = createUser('intruder@gmail.com');

      final protectedRoutes = [
        RouteNames.homePath,
        RouteNames.coursesPath,
        RouteNames.uploadPath,
        RouteNames.objectionsPath,
        RouteNames.profilePath,
        '/courses/note/note_1',
      ];

      for (final route in protectedRoutes) {
        expect(
          authGuard.evaluatedRedirect(targetLocation: route),
          RouteNames.loginPath,
        );
      }
    });
  });
}
