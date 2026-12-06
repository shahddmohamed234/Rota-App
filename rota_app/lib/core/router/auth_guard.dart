

import '../../features/auth/domain/entities/user_entity.dart';
import '../services/local_perferences_service.dart';
import 'route_names.dart';

class AuthGuard {
  final LocalPreferencesService preferencesService;
  final UserEntity? Function() getActiveUser;

  const AuthGuard({
    required this.preferencesService,
    required this.getActiveUser,
  });

  String? evaluatedRedirect({required String targetLocation}) {
    final String normalizedPath = _normalizePath(targetLocation);
    final bool isAuthenticated = _hasAuthenticatedEduSession();

    if (normalizedPath == RouteNames.splashPath) {
      if (isAuthenticated){
        return RouteNames.homePath; 
      }
      return preferencesService.isOnboarded ? RouteNames.loginPath : RouteNames.onboardingPath;
    }

    if (!preferencesService.isOnboarded && !isAuthenticated) {
      return normalizedPath == RouteNames.onboardingPath
          ? null
          : RouteNames.onboardingPath;
    }

    final bool isPublicAuthRoute =
        normalizedPath == RouteNames.loginPath ||
        normalizedPath == RouteNames.signupPath ||
        normalizedPath == RouteNames.forgotPasswordPath ||
        normalizedPath == RouteNames.onboardingPath;

    if (!isAuthenticated && !isPublicAuthRoute) {
      return RouteNames.loginPath;
    }

    if (isAuthenticated && isPublicAuthRoute) {
      return RouteNames.homePath;
    }
    return null;
  }

  static bool isValidEduEmail(String email) {
    final String normalized = email.trim().toLowerCase();
    final List<String> parts = normalized.split('@');
    if (parts.length != 2 || parts[0].isEmpty || parts[1].isEmpty) {
      return false;
    }

    final String domain = parts[1];
    return (domain.endsWith('.edu') && domain.length > '.edu'.length) ||
        (domain.endsWith('.edu.tr') && domain.length > '.edu.tr'.length);
  }

  bool _hasAuthenticatedEduSession() {
    final UserEntity? user = getActiveUser();
    if (user == null) {
      return false;
    }
    return isValidEduEmail(user.email);
  }

  String _normalizePath(String location) {
    final Uri? parsed = Uri.tryParse(location);
    if (parsed == null || parsed.path.isEmpty) {
      return location;
    }
    return parsed.path;
  }
}
