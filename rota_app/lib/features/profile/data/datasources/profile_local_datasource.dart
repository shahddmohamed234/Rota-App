// ============================================================================
// FILE: lib/features/profile/data/datasources/profile_local_datasource.dart
// OWNER: Developer 3 (Local Persistence & On-Device ML/OCR Lead)
// PHASE: Phase 2 – Local Data Layer, Cubits, Feature Widgets
// ============================================================================

import '../../../../core/error/exceptions.dart';
import '../../../../core/services/hive_init_service.dart';
import '../../../../core/services/local_perferences_service.dart';
import '../../../../core/services/security_hash_service.dart';
import '../../../auth/data/models/user_model.dart';
import '../models/local_notification_model.dart';

/// Contract for local Hive reads and writes for the student profile feature.
abstract class ProfileLocalDataSource {
  /// Updates mutable profile fields for [userId] without altering [email] or
  /// [passwordHash]. Returns the updated [UserModel].
  Future<UserModel> updateStudentProfile({
    required String userId,
    required String fullName,
    required String university,
    required String department,
    required int semester,
    String? studentNumber,
  });

  /// Verifies [currentPassword] via SHA-256 comparison and, if correct,
  /// replaces the stored password hash with the hash of [newPassword].
  Future<void> changePassword({
    required String userId,
    required String currentPassword,
    required String newPassword,
  });

  /// Returns all local notifications for [userId], sorted descending by
  /// `createdAt`.
  Future<List<LocalNotificationModel>> getLocalNotifications({
    required String userId,
  });

  /// Marks a single notification as read.
  Future<void> markNotificationAsRead(String notificationId);

  /// Marks all notifications for [userId] as read.
  Future<void> markAllNotificationsAsRead({required String userId});

  /// Returns the current notification-enabled preference.
  Future<bool> getNotificationsEnabled();

  /// Persists the notification-enabled preference.
  Future<bool> setNotificationsEnabled(bool enabled);
}

/// [ProfileLocalDataSource] implementation backed by [HiveInitService],
/// [LocalPreferencesService], and [SecurityHashService].
class ProfileLocalDataSourceImpl implements ProfileLocalDataSource {
  /// Creates a [ProfileLocalDataSourceImpl] with required service dependencies.
  const ProfileLocalDataSourceImpl({
    required this._hiveService,
    required this._preferencesService,
    required this._hashService,
  });

  final HiveInitService _hiveService;
  final LocalPreferencesService _preferencesService;
  final SecurityHashService _hashService;

  // ---------------------------------------------------------------------------
  // Profile
  // ---------------------------------------------------------------------------

  @override
  Future<UserModel> updateStudentProfile({
    required String userId,
    required String fullName,
    required String university,
    required String department,
    required int semester,
    String? studentNumber,
  }) async {
    try {
      final dynamic raw = _hiveService.usersBox.get(userId);
      if (raw == null) {
        throw LocalCacheException('User not found: $userId');
      }
      final UserModel existing =
          UserModel.fromMap(raw as Map<dynamic, dynamic>);

      final UserModel updated = UserModel(
        id: existing.id,
        fullName: fullName.trim(),
        email: existing.email,
        university: university.trim(),
        department: department.trim(),
        semester: semester,
        studentNumber: studentNumber?.trim(),
        createdAt: existing.createdAt,
        passwordHash: existing.passwordHash,
      );

      await _hiveService.usersBox.put(userId, updated.toMap());
      return updated;
    } on RotaAppException {
      rethrow;
    } catch (e) {
      throw LocalCacheException('Failed to update profile: $e');
    }
  }

  @override
  Future<void> changePassword({
    required String userId,
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      final dynamic raw = _hiveService.usersBox.get(userId);
      if (raw == null) {
        throw LocalCacheException('User not found: $userId');
      }
      final UserModel user = UserModel.fromMap(raw as Map<dynamic, dynamic>);

      final bool verified = _hashService.verifyPassword(
        email: user.email,
        plainPassword: currentPassword,
        storedHash: user.passwordHash,
      );

      if (!verified) {
        throw const AuthenticationException('Current password is incorrect.');
      }

      final String newHash = _hashService.hashPassword(
        email: user.email,
        plainPassword: newPassword,
      );
      final UserModel updated = user.copyWithModel(passwordHash: newHash);
      await _hiveService.usersBox.put(userId, updated.toMap());
    } on RotaAppException {
      rethrow;
    } catch (e) {
      throw LocalCacheException('Failed to change password: $e');
    }
  }

  // ---------------------------------------------------------------------------
  // Notifications
  // ---------------------------------------------------------------------------

  @override
  Future<List<LocalNotificationModel>> getLocalNotifications({
    required String userId,
  }) async {
    try {
      final List<LocalNotificationModel> notifications = _hiveService
          .notificationsBox.values
          .whereType<Map>()
          .map(
            (dynamic raw) => LocalNotificationModel.fromMap(
              raw as Map<dynamic, dynamic>,
            ),
          )
          .where(
            (LocalNotificationModel n) => n.recipientUserId == userId,
          )
          .toList();

      notifications.sort(
        (LocalNotificationModel a, LocalNotificationModel b) =>
            b.createdAt.compareTo(a.createdAt),
      );
      return notifications;
    } catch (e) {
      throw LocalCacheException(
        'Failed to load notifications for $userId: $e',
      );
    }
  }

  @override
  Future<void> markNotificationAsRead(String notificationId) async {
    try {
      final dynamic raw = _hiveService.notificationsBox.get(notificationId);
      if (raw == null) {
        throw LocalCacheException(
          'Notification not found: $notificationId',
        );
      }
      final LocalNotificationModel notification =
          LocalNotificationModel.fromMap(raw as Map<dynamic, dynamic>);

      if (notification.isRead) {
        return; // Already read — no-op.
      }

      final LocalNotificationModel updated = LocalNotificationModel(
        id: notification.id,
        recipientUserId: notification.recipientUserId,
        title: notification.title,
        body: notification.body,
        relatedNoteId: notification.relatedNoteId,
        relatedObjectionId: notification.relatedObjectionId,
        isRead: true,
        createdAt: notification.createdAt,
      );
      await _hiveService.notificationsBox.put(
        notificationId,
        updated.toMap(),
      );
    } on RotaAppException {
      rethrow;
    } catch (e) {
      throw LocalCacheException(
        'Failed to mark notification $notificationId as read: $e',
      );
    }
  }

  @override
  Future<void> markAllNotificationsAsRead({required String userId}) async {
    try {
      final List<LocalNotificationModel> notifications =
          await getLocalNotifications(userId: userId);

      for (final LocalNotificationModel n in notifications) {
        if (!n.isRead) {
          final LocalNotificationModel updated = LocalNotificationModel(
            id: n.id,
            recipientUserId: n.recipientUserId,
            title: n.title,
            body: n.body,
            relatedNoteId: n.relatedNoteId,
            relatedObjectionId: n.relatedObjectionId,
            isRead: true,
            createdAt: n.createdAt,
          );
          await _hiveService.notificationsBox.put(n.id, updated.toMap());
        }
      }
    } catch (e) {
      throw LocalCacheException(
        'Failed to mark all notifications as read: $e',
      );
    }
  }

  @override
  Future<bool> getNotificationsEnabled() async {
    return _preferencesService.areNotificationsEnabled;
  }

  @override
  Future<bool> setNotificationsEnabled(bool enabled) async {
    await _preferencesService.setNotificationsEnabled(enabled);
    return enabled;
  }
}
