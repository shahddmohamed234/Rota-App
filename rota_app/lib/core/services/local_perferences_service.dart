/*
 * ============================================================================
 * FILE: lib/core/services/local_perferences_service.dart
 * OWNER: Developer 3 (Local Persistence & On-Device ML/OCR Lead)
 * PHASE: Phase 1 — Core Services, DTOs, Utils, Shared Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Wraps `SharedPreferences` to persist lightweight synchronous session flags:
 * active logged-in `currentUserId` (supporting both normal `.edu` login and the
 * Profile Demo Account Switcher), `isOnboarded` status, `isDbSeeded` flag,
 * active 6-digit mock OTP code, and notification toggle state.
 * (Note: Keep exact filename `local_perferences_service.dart` as committed in repo.)
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/constants/hive_boxes.dart`
 * - `lib/core/config/app_config.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Constraint 1 (100% Local Offline-First): Stores active session state in
 *   `SharedPreferences` without any cloud auth tokens.
 * - Rule 1 (.edu Domain Gate & Mock OTP): Tracks active `currentUserId` for
 *   `AuthGuard` and stores the generated 6-digit mock OTP for password reset.
 * - Rule 4 (Demo Account Switcher): Enables instant switching of `currentUserId`
 *   between Student A (`user_student_a`) and Student B (`user_student_b`).
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class LocalPreferencesService`:
 *    - Constructor `LocalPreferencesService(this._prefs);` taking `SharedPreferences _prefs`.
 * 2. Onboarding State:
 *    - `bool get isOnboarded => _prefs.getBool(HiveBoxes.prefKeyIsOnboarded) ?? false;`
 *    - `Future<bool> setOnboarded(bool value) => _prefs.setBool(HiveBoxes.prefKeyIsOnboarded, value);`
 * 3. Active User Session State (Rule 1 & Rule 4 Demo Account Switcher):
 *    - `String? get currentUserId => _prefs.getString(HiveBoxes.prefKeyCurrentUserId);`
 *    - `Future<bool> setCurrentUserId(String userId) => _prefs.setString(HiveBoxes.prefKeyCurrentUserId, userId);`
 *    - `Future<bool> clearCurrentUserId() => _prefs.remove(HiveBoxes.prefKeyCurrentUserId);`
 *    - `bool get hasActiveSession => (currentUserId != null && currentUserId!.isNotEmpty);`
 * 4. Database Seeding Flag:
 *    - `bool get isDbSeeded => _prefs.getBool(HiveBoxes.prefKeyIsDbSeeded) ?? false;`
 *    - `Future<bool> setDbSeeded(bool value) => _prefs.setBool(HiveBoxes.prefKeyIsDbSeeded, value);`
 * 5. Mock 6-Digit OTP Storage (Rule 1):
 *    - `String get activeMockOtp => _prefs.getString(HiveBoxes.prefKeyActiveMockOtp) ?? AppConfig.defaultMockOtpCode;`
 *    - `Future<bool> setActiveMockOtp(String otp) => _prefs.setString(HiveBoxes.prefKeyActiveMockOtp, otp);`
 * 6. Local Notification Toggle:
 *    - `bool get areNotificationsEnabled => _prefs.getBool(HiveBoxes.prefKeyNotificationsEnabled) ?? true;`
 *    - `Future<bool> setNotificationsEnabled(bool enabled) => _prefs.setBool(HiveBoxes.prefKeyNotificationsEnabled, enabled);`
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `LocalPreferencesService` wrapping `SharedPreferences`.
 * - [ ] Provide getters and setters for session ID, onboarding, DB seeding, mock OTP, and notifications.
 * ============================================================================
 */
