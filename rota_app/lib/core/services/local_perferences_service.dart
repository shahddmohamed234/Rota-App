import 'package:shared_preferences/shared_preferences.dart';

import '../config/app_config.dart';
import '../constants/hive_boxes.dart';

/// Wraps [SharedPreferences] to persist lightweight local session flags,
/// onboarding status, demo account switching state, theme mode, and
/// notification preferences.
class LocalPreferencesService {
  final SharedPreferences _prefs;

  /// Creates a [LocalPreferencesService] backed by [_prefs].
  const LocalPreferencesService(this._prefs);

  /// Whether the student has completed the onboarding carousel.
  bool get isOnboarded => _prefs.getBool(AppPrefKeys.isOnBoarded) ?? false;

  /// Alias for [isOnboarded].
  bool get hasSeenOnboarding => isOnboarded;

  /// Persists onboarding completion state.
  Future<bool> setOnboarded(bool value) =>
      _prefs.setBool(AppPrefKeys.isOnBoarded, value);

  /// Alias for [setOnboarded].
  Future<bool> setHasSeenOnboarding(bool value) => setOnboarded(value);

  /// Whether the user opted to stay signed in across app restarts.
  bool get rememberMe => _prefs.getBool(AppPrefKeys.rememberMe) ?? false;

  /// Persists the Remember Me preference.
  Future<bool> setRememberMe(bool value) =>
      _prefs.setBool(AppPrefKeys.rememberMe, value);

  /// Currently authenticated student user ID, or `null` when signed out.
  String? get currentUserId => _prefs.getString(AppPrefKeys.currentUserId);

  /// Alias for [currentUserId].
  String? get activeUserUid => currentUserId;

  /// Persists the active authenticated user ID.
  Future<bool> setCurrentUserId(String userId) =>
      _prefs.setString(AppPrefKeys.currentUserId, userId);

  /// Alias for [setCurrentUserId].
  Future<bool> setActiveUserUid(String uid) => setCurrentUserId(uid);

  /// Clears the active user session from local preferences.
  Future<bool> clearCurrentUserId() => _prefs.remove(AppPrefKeys.currentUserId);

  /// Whether a non-empty user ID is currently stored as an active session.
  bool get hasActiveSession {
    final String? id = currentUserId;
    return id != null && id.isNotEmpty;
  }

  /// Whether initial demo data has already been seeded into Hive.
  bool get isDbSeeded => _prefs.getBool(AppPrefKeys.isDbSeeded) ?? false;

  /// Persists the local database seeding state.
  Future<bool> setDbSeeded(bool value) =>
      _prefs.setBool(AppPrefKeys.isDbSeeded, value);

  /// Active 6-digit mock OTP code for offline password recovery.
  String get activeMockOtp =>
      _prefs.getString(AppPrefKeys.activeMockOtp) ??
      AppConfig.defaultMockotpCode;

  /// Persists the active 6-digit mock OTP code.
  Future<bool> setActiveMockOtp(String otp) =>
      _prefs.setString(AppPrefKeys.activeMockOtp, otp);

  /// Persisted app theme mode key (`'light'`, `'dark'`, or `'system'`).
  String get themeMode => _prefs.getString(AppPrefKeys.themeMode) ?? 'system';

  /// Persists the selected theme mode key.
  Future<bool> setThemeMode(String mode) =>
      _prefs.setString(AppPrefKeys.themeMode, mode);

  /// Whether local in-app notifications are enabled.
  bool get areNotificationsEnabled =>
      _prefs.getBool(AppPrefKeys.notoficationsEnabled) ?? true;

  /// Persists the local notification preference.
  Future<bool> setNotificationsEnabled(bool enabled) =>
      _prefs.setBool(AppPrefKeys.notoficationsEnabled, enabled);
}
