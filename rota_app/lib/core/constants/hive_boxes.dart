/*
 * ============================================================================
 * FILE: lib/core/constants/hive_boxes.dart
 * OWNER: Developer 1 (Team Lead & Core Architecture) & Developer 3 (Local Persistence & On-Device ML/OCR Lead)
 * PHASE: Phase 0 — Foundation
 * ============================================================================
 *
 * PURPOSE:
 * Centralizes all Hive NoSQL box names, Hive typeAdapter IDs (if needed), and
 * SharedPreferences key constants to prevent key collisions across the local
 * persistence layer.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - None (Pure Dart constants)
 *
 * BUSINESS RULES ENFORCED:
 * - Constraint 1 (100% Local Offline-First Persistence): Defines the exact
 *   Hive boxes and SharedPreferences keys backing users, courses, lecture notes,
 *   saved notes, discussions, OCR objections, and local notifications.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `abstract final class HiveBoxes` with private constructor `HiveBoxes._()`.
 * 2. Define Hive Box Name Constants (stored as `Box<Map>` or JSON map boxes for
 *    clean zero-codegen serialization via `Model.toMap()` / `Model.fromMap()`):
 *    - `static const String usersBox = 'rota_users_box';`
 *    - `static const String coursesBox = 'rota_courses_box';`
 *    - `static const String notesBox = 'rota_notes_box';`
 *    - `static const String savedNotesBox = 'rota_saved_notes_box';` (maps `userId` -> `List<String> noteIds`)
 *    - `static const String discussionsBox = 'rota_discussions_box';`
 *    - `static const String objectionsBox = 'rota_objections_box';`
 *    - `static const String notificationsBox = 'rota_notifications_box';`
 *    - `static const String draftsBox = 'rota_upload_drafts_box';`
 * 3. Define `static const List<String> allBoxes` listing all 8 box names so
 *    `HiveInitService` can open or clear them deterministically.
 * 4. Define SharedPreferences Key Constants (used by `LocalPreferencesService`):
 *    - `static const String prefKeyIsOnboarded = 'pref_is_onboarded';`
 *    - `static const String prefKeyCurrentUserId = 'pref_current_user_id';`
 *    - `static const String prefKeyIsDbSeeded = 'pref_is_db_seeded';`
 *    - `static const String prefKeyActiveMockOtp = 'pref_active_mock_otp';`
 *    - `static const String prefKeyNotificationsEnabled = 'pref_notifications_enabled';`
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Define `HiveBoxes` class with all 8 Hive box name constants.
 * - [ ] Define `allBoxes` list for batch initialization in `HiveInitService`.
 * - [ ] Define all SharedPreferences key constants for session and seed state tracking.
 * ============================================================================
 */

enum HiveBoxes {
  users('rota_users_box'),
  courses('rota_courses_box'),
  notes('rota_notes_box'),
  savedNotes('rota_saved_notes_box'),
  discussions('rota_discussions_box'),
  objections('rota_objections_box'),
  notifications('rota_notifications'),
  draft('rota_upload_drafts_box');

  const HiveBoxes(this.boxName);

  final String boxName;

  static List<String> get allBoxNames =>
      values.map((HiveBoxes box) => box.boxName).toList(growable: false);
}

abstract final class AppPrefKeys {
  AppPrefKeys._();
  static const String isOnBoarded = 'pref_is_onboarded';
  static const String currentUserId = 'pref_current_user_id';
  static const String isDbSeeded = 'pref_is_db_seeded';
  static const String activeMockOtp = 'pref_active_mock_otp';
  static const String notoficationsEnabled = 'pred_notifications_enabled';
  static const String rememberMe = 'pref_remember_me';
  static const String themeMode = 'pref_theme_mode';
}
