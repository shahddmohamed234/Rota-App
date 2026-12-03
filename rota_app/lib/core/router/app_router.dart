import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../widgets/main_scaffold_shell.dart';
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
            const _PlaceholderRoutePage(title: 'Splash'),
      ),
      GoRoute(
        path: RouteNames.onboardingPath,
        name: RouteNames.onboardingName,
        builder: (BuildContext context, GoRouterState state) =>
            const _PlaceholderRoutePage(title: 'Onboarding'),
      ),
      GoRoute(
        path: RouteNames.loginPath,
        name: RouteNames.loginName,
        builder: (BuildContext context, GoRouterState state) =>
            const _PlaceholderRoutePage(title: 'Login'),
      ),
      GoRoute(
        path: RouteNames.signupPath,
        name: RouteNames.signupName,
        builder: (BuildContext context, GoRouterState state) =>
            const _PlaceholderRoutePage(title: 'Sign Up'),
      ),
      GoRoute(
        path: RouteNames.forgotPasswordPath,
        name: RouteNames.forgotPasswordName,
        builder: (BuildContext context, GoRouterState state) =>
            const _PlaceholderRoutePage(title: 'Forgot Password'),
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
                const _PlaceholderRoutePage(title: 'Home Dashboard'),
          ),
          GoRoute(
            path: RouteNames.globalSearchPath,
            name: RouteNames.globalSearchName,
            builder: (BuildContext context, GoRouterState state) =>
                const _PlaceholderRoutePage(title: 'Global Search'),
          ),

          GoRoute(
            path: RouteNames.coursesPath,
            name: RouteNames.coursesName,
            builder: (BuildContext context, GoRouterState state) =>
                const _PlaceholderRoutePage(title: 'Courses Catalog'),
          ),
          GoRoute(
            path: RouteNames.coursesDetailPath,
            name: RouteNames.courseDetailName,
            builder: (BuildContext context, GoRouterState state) =>
                _PlaceholderRoutePage(
                  title: 'Course Detail',
                  subtitle: 'courseId: ${state.pathParameters['courseId']}',
                ),
          ),
          GoRoute(
            path: RouteNames.noteDetailReaderPath,
            name: RouteNames.noteDetailReaderName,
            builder: (BuildContext context, GoRouterState state) =>
                _PlaceholderRoutePage(
                  title: 'Note Detail Reader',
                  subtitle: 'noteId: ${state.pathParameters['noteId']}',
                ),
          ),
          GoRoute(
            path: RouteNames.savedNotesPath,
            name: RouteNames.savedNotesName,
            builder: (BuildContext context, GoRouterState state) =>
                const _PlaceholderRoutePage(title: 'Saved Notes'),
          ),

          GoRoute(
            path: RouteNames.uploadPath,
            name: RouteNames.uploadName,
            builder: (BuildContext context, GoRouterState state) =>
                const _PlaceholderRoutePage(title: 'Upload Note'),
          ),
          GoRoute(
            path: RouteNames.ocrProcessingPath,
            name: RouteNames.ocrProcessingName,
            builder: (BuildContext context, GoRouterState state) =>
                const _PlaceholderRoutePage(title: 'OCR Processing'),
          ),
          GoRoute(
            path: RouteNames.englishFilterResultPath,
            name: RouteNames.englishFilterResultName,
            builder: (BuildContext context, GoRouterState state) =>
                const _PlaceholderRoutePage(title: 'English Filter Result'),
          ),
          GoRoute(
            path: RouteNames.ocrSplitReviewPath,
            name: RouteNames.ocrSplitReviewName,
            builder: (BuildContext context, GoRouterState state) =>
                const _PlaceholderRoutePage(title: 'OCR Split Review'),
          ),
          GoRoute(
            path: RouteNames.uploadSuccessPath,
            name: RouteNames.uploadSuccessName,
            builder: (BuildContext context, GoRouterState state) =>
                const _PlaceholderRoutePage(title: 'Upload Success'),
          ),

          GoRoute(
            path: RouteNames.objectionsPath,
            name: RouteNames.objectionsName,
            builder: (BuildContext context, GoRouterState state) =>
                const _PlaceholderRoutePage(title: 'Objections Hub'),
          ),
          GoRoute(
            path: RouteNames.submitObjectionPath,
            name: RouteNames.submitObjectionName,
            builder: (BuildContext context, GoRouterState state) =>
                _PlaceholderRoutePage(
                  title: 'Submit Objection',
                  subtitle: 'noteId: ${state.pathParameters['noteId']}',
                ),
          ),
          GoRoute(
            path: RouteNames.objectionReviewDetailPath,
            name: RouteNames.objectionReviewDetailName,
            builder: (BuildContext context, GoRouterState state) =>
                _PlaceholderRoutePage(
                  title: 'Objection Review Detail',
                  subtitle:
                      'objectionId: ${state.pathParameters['objectionId']}',
                ),
          ),
          GoRoute(
            path: RouteNames.objectionConfirmationPath,
            name: RouteNames.objectionConfirmationName,
            builder: (BuildContext context, GoRouterState state) =>
                const _PlaceholderRoutePage(title: 'Objection Confirmation'),
          ),

          GoRoute(
            path: RouteNames.profilePath,
            name: RouteNames.profileName,
            builder: (BuildContext context, GoRouterState state) =>
                const _PlaceholderRoutePage(title: 'Profile'),
          ),
          GoRoute(
            path: RouteNames.editProfilePath,
            name: RouteNames.editProfileName,
            builder: (BuildContext context, GoRouterState state) =>
                const _PlaceholderRoutePage(title: 'Edit Profile'),
          ),
          GoRoute(
            path: RouteNames.changePasswordPath,
            name: RouteNames.changePasswordName,
            builder: (BuildContext context, GoRouterState state) =>
                const _PlaceholderRoutePage(title: 'Change Password'),
          ),
          GoRoute(
            path: RouteNames.notificationsPath,
            name: RouteNames.notificationsName,
            builder: (BuildContext context, GoRouterState state) =>
                const _PlaceholderRoutePage(title: 'Notifications'),
          ),
          GoRoute(
            path: RouteNames.aboutRotaPath,
            name: RouteNames.aboutRotaName,
            builder: (BuildContext context, GoRouterState state) =>
                const _PlaceholderRoutePage(title: 'About ROTA'),
          ),
        ],
      ),
    ],
    errorBuilder: (BuildContext context, GoRouterState state) =>
        _PlaceholderRoutePage(
          title: 'Route Not Found',
          subtitle: state.uri.toString(),
        ),
  );
}

class _PlaceholderRoutePage extends StatelessWidget {
  const _PlaceholderRoutePage({required this.title, this.subtitle});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(title, style: theme.textTheme.headlineSmall),
              if (subtitle != null) ...<Widget>[
                const SizedBox(height: 8),
                Text(subtitle!, style: theme.textTheme.bodyMedium),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
