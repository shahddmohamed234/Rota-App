/*
 * ============================================================================
 * FILE: lib/core/router/route_names.dart
 * OWNER: Developer 1 (Team Lead & Core Architecture)
 * PHASE: Phase 0 — Foundation
 * ============================================================================
 *
 * PURPOSE:
 * Defines all strongly-typed route path strings and named route identifiers
 * used by `GoRouter`, `AuthGuard`, `MainScaffoldShell`, and feature pages.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - None (Pure Dart constants)
 *
 * BUSINESS RULES ENFORCED:
 * - UI Identity & Navigation Constraint: Defines paths for the 5-tab `ShellRoute`
 *   bottom navigation (`Home`, `Courses`, `Upload`, `Objections`, `Profile`),
 *   public authentication routes, and sub-routes for split-view OCR review and
 *   objection inspection.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `abstract final class RouteNames` with private constructor `RouteNames._()`.
 * 2. Pre-Auth & Public Route Paths (Accessible when unauthenticated):
 *    - `static const String splashPath = '/splash';`
 *    - `static const String onboardingPath = '/onboarding';`
 *    - `static const String loginPath = '/login';`
 *    - `static const String signupPath = '/signup';`
 *    - `static const String forgotPasswordPath = '/forgot-password';`
 * 3. Protected 5-Tab Shell Root Paths (Guarded by `AuthGuard` — Rule 1 No Guest Access):
 *    - Tab 0 (Home): `static const String homePath = '/home';`
 *    - Tab 1 (Courses): `static const String coursesPath = '/courses';`
 *    - Tab 2 (Upload): `static const String uploadPath = '/upload';`
 *    - Tab 3 (Objections): `static const String objectionsPath = '/objections';`
 *    - Tab 4 (Profile): `static const String profilePath = '/profile';`
 * 4. Protected Feature Sub-Routes:
 *    - Home:
 *      - `static const String globalSearchPath = '/home/search';`
 *    - Courses:
 *      - `static const String courseDetailPath = '/courses/detail/:courseId';`
 *      - `static const String noteDetailReaderPath = '/courses/note/:noteId';`
 *      - `static const String savedNotesPath = '/courses/saved';`
 *    - Note Upload Pipeline (Rules 2 & 3):
 *      - `static const String ocrProcessingPath = '/upload/processing';`
 *      - `static const String englishFilterResultPath = '/upload/language-gate';`
 *      - `static const String ocrSplitReviewPath = '/upload/split-review';`
 *      - `static const String uploadSuccessPath = '/upload/success';`
 *    - Objections Pipeline (Rule 4):
 *      - `static const String submitObjectionPath = '/objections/submit/:noteId';`
 *      - `static const String objectionReviewDetailPath = '/objections/detail/:objectionId';`
 *      - `static const String objectionConfirmationPath = '/objections/confirmed';`
 *    - Profile:
 *      - `static const String editProfilePath = '/profile/edit';`
 *      - `static const String changePasswordPath = '/profile/change-password';`
 *      - `static const String notificationsPath = '/profile/notifications';`
 *      - `static const String aboutRotaPath = '/profile/about';`
 * 5. Provide helper list `static const List<String> publicRoutes = [splashPath, onboardingPath, loginPath, signupPath, forgotPasswordPath];`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Define all route paths and route name constants in `RouteNames`.
 * - [ ] Define `publicRoutes` list and helper Builders for parameterized routes (`courseDetail(String id)`, `noteReader(String id)`, `objectionDetail(String id)`).
 * ============================================================================
 */
