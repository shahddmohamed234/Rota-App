import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/pages/forgot_password_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/onboarding_page.dart';
import '../../features/auth/presentation/pages/signup_page.dart';
import '../../features/auth/presentation/pages/splash_page.dart';
import '../../features/courses/presentation/pages/course_detail_page.dart';
import '../../features/courses/presentation/pages/courses_catalog_page.dart';
import '../../features/courses/presentation/pages/note_detail_reader_page.dart';
import '../../features/courses/presentation/pages/saved_notes_page.dart';
import '../../features/home/presentation/pages/global_search_results_page.dart';
import '../../features/home/presentation/pages/home_dashboard_page.dart';
import '../../features/note_upload/presentation/pages/english_filter_result_page.dart';
import '../../features/note_upload/presentation/pages/ocr_processing_page.dart';
import '../../features/note_upload/presentation/pages/ocr_split_review_page.dart';
import '../../features/note_upload/presentation/pages/upload_note_page.dart';
import '../../features/note_upload/presentation/pages/upload_sucess_page.dart';
import '../../features/objections/presentation/pages/objection_confirmation_page.dart';
import '../../features/objections/presentation/pages/objection_review_detail_page.dart';
import '../../features/objections/presentation/pages/objections_hub_page.dart';
import '../../features/objections/presentation/pages/submit_objection_page.dart';
import '../../features/profile/presentation/pages/about_rota_page.dart';
import '../../features/profile/presentation/pages/change_password_page.dart';
import '../../features/profile/presentation/pages/edit_profile_page.dart';
import '../../features/profile/presentation/pages/notifications_page.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import '../widgets/main_scaffold_shell.dart';
import '../widgets/state_views/error_state_view.dart';
import 'auth_guard.dart';
import 'route_names.dart';

class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _subscription = stream.asBroadcastStream().listen((_) => notifyListeners());
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

class AppRouter {
  AppRouter({required this.authGuard, this.refreshListenable});

  final AuthGuard authGuard;
  final Listenable? refreshListenable;

  final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>(
    debugLabel: 'root',
  );
  final GlobalKey<NavigatorState> _shellNavigatorKey =
      GlobalKey<NavigatorState>(debugLabel: 'shell');

  late final GoRouter router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: RouteNames.splashPath,
    refreshListenable: refreshListenable,
    redirect: (BuildContext context, GoRouterState state) {
      return authGuard.evaluatedRedirect(targetLocation: state.uri.toString());
    },
    routes: <RouteBase>[
      GoRoute(
        path: RouteNames.splashPath,
        name: RouteNames.splashName,
        builder: (BuildContext context, GoRouterState state) =>
            const SplashPage(),
      ),
      GoRoute(
        path: RouteNames.onboardingPath,
        name: RouteNames.onboardingName,
        builder: (BuildContext context, GoRouterState state) =>
            const OnboardingPage(),
      ),
      GoRoute(
        path: RouteNames.loginPath,
        name: RouteNames.loginName,
        builder: (BuildContext context, GoRouterState state) =>
            const LoginPage(),
      ),
      GoRoute(
        path: RouteNames.signupPath,
        name: RouteNames.signupName,
        builder: (BuildContext context, GoRouterState state) =>
            const SignupPage(),
      ),
      GoRoute(
        path: RouteNames.forgotPasswordPath,
        name: RouteNames.forgotPasswordName,
        builder: (BuildContext context, GoRouterState state) =>
            const ForgotPasswordPage(),
      ),
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (BuildContext context, GoRouterState state, Widget child) {
          return MainScaffoldShell(
            currentLocation: state.uri.toString(),
            child: child,
          );
        },
        routes: <RouteBase>[
          GoRoute(
            path: RouteNames.homePath,
            name: RouteNames.homeName,
            builder: (BuildContext context, GoRouterState state) =>
                const HomeDashboardPage(),
          ),
          GoRoute(
            path: RouteNames.globalSearchPath,
            name: RouteNames.globalSearchName,
            builder: (BuildContext context, GoRouterState state) =>
                GlobalSearchResultsPage(
                  initialQuery: state.extra is String
                      ? state.extra as String
                      : state.uri.queryParameters['q'],
                ),
          ),
          GoRoute(
            path: RouteNames.coursesPath,
            name: RouteNames.coursesName,
            builder: (BuildContext context, GoRouterState state) =>
                const CoursesCatalogPage(),
          ),
          GoRoute(
            path: RouteNames.coursesDetailPath,
            name: RouteNames.courseDetailName,
            builder: (BuildContext context, GoRouterState state) =>
                CourseDetailPage(
                  courseId: state.pathParameters['courseId'] ?? '',
                ),
          ),
          GoRoute(
            path: RouteNames.noteDetailReaderPath,
            name: RouteNames.noteDetailReaderName,
            builder: (BuildContext context, GoRouterState state) =>
                NoteDetailReaderPage(
                  noteId: state.pathParameters['noteId'] ?? '',
                  highlightQuery: state.extra is String
                      ? state.extra as String
                      : state.uri.queryParameters['q'],
                ),
          ),
          GoRoute(
            path: RouteNames.savedNotesPath,
            name: RouteNames.savedNotesName,
            builder: (BuildContext context, GoRouterState state) =>
                const SavedNotesPage(),
          ),
          GoRoute(
            path: RouteNames.uploadPath,
            name: RouteNames.uploadName,
            builder: (BuildContext context, GoRouterState state) =>
                const UploadNotePage(),
          ),
          GoRoute(
            path: RouteNames.ocrProcessingPath,
            name: RouteNames.ocrProcessingName,
            builder: (BuildContext context, GoRouterState state) =>
                const OcrProcessingPage(),
          ),
          GoRoute(
            path: RouteNames.englishFilterResultPath,
            name: RouteNames.englishFilterResultName,
            builder: (BuildContext context, GoRouterState state) =>
                const EnglishFilterResultPage(),
          ),
          GoRoute(
            path: RouteNames.ocrSplitReviewPath,
            name: RouteNames.ocrSplitReviewName,
            builder: (BuildContext context, GoRouterState state) =>
                const OcrSplitReviewPage(),
          ),
          GoRoute(
            path: RouteNames.uploadSuccessPath,
            name: RouteNames.uploadSuccessName,
            builder: (BuildContext context, GoRouterState state) =>
                const UploadSuccessPage(),
          ),
          GoRoute(
            path: RouteNames.objectionsPath,
            name: RouteNames.objectionsName,
            builder: (BuildContext context, GoRouterState state) =>
                const ObjectionsHubPage(),
          ),
          GoRoute(
            path: RouteNames.submitObjectionPath,
            name: RouteNames.submitObjectionName,
            builder: (BuildContext context, GoRouterState state) =>
                SubmitObjectionPage(
                  noteId: state.pathParameters['noteId'] ?? '',
                  initialErroneousSnippet: state.extra is String
                      ? state.extra as String
                      : null,
                ),
          ),
          GoRoute(
            path: RouteNames.objectionReviewDetailPath,
            name: RouteNames.objectionReviewDetailName,
            builder: (BuildContext context, GoRouterState state) =>
                ObjectionReviewDetailPage(
                  objectionId: state.pathParameters['objectionId'] ?? '',
                ),
          ),
          GoRoute(
            path: RouteNames.objectionConfirmationPath,
            name: RouteNames.objectionConfirmationName,
            builder: (BuildContext context, GoRouterState state) =>
                const ObjectionConfirmationPage(),
          ),
          GoRoute(
            path: RouteNames.profilePath,
            name: RouteNames.profileName,
            builder: (BuildContext context, GoRouterState state) =>
                const ProfilePage(),
          ),
          GoRoute(
            path: RouteNames.editProfilePath,
            name: RouteNames.editProfileName,
            builder: (BuildContext context, GoRouterState state) =>
                const EditProfilePage(),
          ),
          GoRoute(
            path: RouteNames.changePasswordPath,
            name: RouteNames.changePasswordName,
            builder: (BuildContext context, GoRouterState state) =>
                const ChangePasswordPage(),
          ),
          GoRoute(
            path: RouteNames.notificationsPath,
            name: RouteNames.notificationsName,
            builder: (BuildContext context, GoRouterState state) =>
                const NotificationsPage(),
          ),
          GoRoute(
            path: RouteNames.aboutRotaPath,
            name: RouteNames.aboutRotaName,
            builder: (BuildContext context, GoRouterState state) =>
                const AboutRotaPage(),
          ),
        ],
      ),
    ],
    errorBuilder: (BuildContext context, GoRouterState state) => Scaffold(
      appBar: AppBar(title: const Text('Page Not Found')),
      body: ErrorStateView(
        title: 'Route Not Found',
        message: 'The requested path "${state.uri}" does not exist.',
        retryLabel: 'Go to Home',
        onRetry: () => context.go(RouteNames.homePath),
      ),
    ),
  );
}