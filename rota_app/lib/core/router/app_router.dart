/*
 * ============================================================================
 * FILE: lib/core/router/app_router.dart
 * OWNER: Developer 1 (Team Lead & Core Architecture)
 * PHASE: Phase 3 — Screens & App Wiring
 * ============================================================================
 *
 * PURPOSE:
 * Configures the application's `GoRouter` navigation graph, wiring `AuthGuard`,
 * `StatefulShellRoute.indexedStack` (or `ShellRoute`) for the persistent 5-tab
 * bottom navigation bar (`MainScaffoldShell`), and all 22 feature pages.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/router/route_names.dart`
 * - `lib/core/router/auth_guard.dart`
 * - `lib/core/widgets/main_scaffold_shell.dart`
 * - `lib/features/auth/presentation/cubit/auth_cubit.dart`
 * - All 22 page files under `lib/features/*/presentation/pages/`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 1 (.edu Domain Gate & No Guest Access): Registers `AuthGuard.evaluateRedirect`
 *   on `GoRouter.redirect` and listens to `AuthCubit` stream changes via a
 *   `GoRouterRefreshStream` so login, logout, and Demo Account Switcher transitions
 *   react immediately.
 * - UI Identity Constraint: Binds the 5 bottom navigation branches in exact order:
 *   Index 0: `HomeDashboardPage`, Index 1: `CoursesCatalogPage`,
 *   Index 2: `UploadNotePage`, Index 3: `ObjectionsHubPage`, Index 4: `ProfilePage`.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class AppRouter`:
 *    - Constructor receives `final AuthGuard authGuard;` and `final AuthCubit authCubit;`.
 *    - Exposes `late final GoRouter router;`.
 * 2. Define root & shell navigator keys:
 *    - `static final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();`
 *    - `static final GlobalKey<NavigatorState> shellNavigatorKey = GlobalKey<NavigatorState>();`
 * 3. Configure `GoRouter`:
 *    - `initialLocation: RouteNames.splashPath`
 *    - `redirect: (context, state) => authGuard.evaluateRedirect(targetLocation: state.matchedLocation)`
 *    - `refreshListenable: GoRouterRefreshStream(authCubit.stream)`
 * 4. Configure Route Tree:
 *    - Public Top-Level Routes (`parentNavigatorKey: rootNavigatorKey`):
 *      - `/splash` -> `SplashPage`
 *      - `/onboarding` -> `OnboardingPage`
 *      - `/login` -> `LoginPage`
 *      - `/signup` -> `SignupPage`
 *      - `/forgot-password` -> `ForgotPasswordPage`
 *    - Protected 5-Tab ShellRoute (`MainScaffoldShell` wrapping child):
 *      - `/home` -> `HomeDashboardPage` (with `/home/search` -> `GlobalSearchResultsPage`)
 *      - `/courses` -> `CoursesCatalogPage` (with `/courses/detail/:courseId` -> `CourseDetailPage`, `/courses/note/:noteId` -> `NoteDetailReaderPage`, `/courses/saved` -> `SavedNotesPage`)
 *      - `/upload` -> `UploadNotePage` (with `/upload/processing` -> `OcrProcessingPage`, `/upload/language-gate` -> `EnglishFilterResultPage`, `/upload/split-review` -> `OcrSplitReviewPage`, `/upload/success` -> `UploadSuccessPage`)
 *      - `/objections` -> `ObjectionsHubPage` (with `/objections/submit/:noteId` -> `SubmitObjectionPage`, `/objections/detail/:objectionId` -> `ObjectionReviewDetailPage`, `/objections/confirmed` -> `ObjectionConfirmationPage`)
 *      - `/profile` -> `ProfilePage` (with `/profile/edit` -> `EditProfilePage`, `/profile/change-password` -> `ChangePasswordPage`, `/profile/notifications` -> `NotificationsPage`, `/profile/about` -> `AboutRotaPage`)
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `GoRouterRefreshStream` helper `ChangeNotifier` wrapping `Stream`.
 * - [ ] Implement `AppRouter` with `AuthGuard` redirect and all 22 page routes.
 * - [ ] Configure 5-tab `ShellRoute` / `StatefulShellRoute.indexedStack` using `MainScaffoldShell`.
 * ============================================================================
 */
