/*
 * ============================================================================
 * FILE: lib/features/profile/domain/usecases/manage_local_notifications_usecase.dart
 * OWNER: Developer 5 (State & Business Logic Lead)
 * PHASE: Phase 1 — Core Services, DTOs, Utils, Shared Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Queries and updates local notifications (`LocalNotificationEntity`) and
 * notification preference toggles for the active student.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/error/failures.dart`
 * - `lib/features/profile/domain/entities/local_notification_entity.dart`
 * - `lib/features/profile/domain/repositories/profile_repository.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Constraint 1 & Rule 4: Surfaces local notifications triggered when OCR
 *   objections are submitted on the user's notes or reviewed by a Note Owner.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class ManageLocalNotificationsUseCase`:
 *    - `final ProfileRepository repository;`
 *    - `const ManageLocalNotificationsUseCase(this.repository);`
 *    - `Future<Either<Failure, List<LocalNotificationEntity>>> getNotifications(String userId) => repository.getLocalNotifications(userId: userId);`
 *    - `Future<Either<Failure, void>> markAsRead(String notificationId) => repository.markNotificationAsRead(notificationId);`
 *    - `Future<Either<Failure, void>> markAllAsRead(String userId) => repository.markAllNotificationsAsRead(userId: userId);`
 *    - `Future<Either<Failure, bool>> isEnabled() => repository.getNotificationsEnabledPreference();`
 *    - `Future<Either<Failure, bool>> setEnabled(bool enabled) => repository.setNotificationsEnabledPreference(enabled);`
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [x] Implement `ManageLocalNotificationsUseCase` with all 5 notification methods.
 * ============================================================================
 */

import '../../../../core/error/failures.dart';
import '../entities/local_notification_entity.dart';
import '../repositories/profile_repository.dart';

/// Queries and updates local in-app notifications and preference toggles.
class ManageLocalNotificationsUseCase {
  final ProfileRepository repository;

  /// Creates a [ManageLocalNotificationsUseCase] backed by [repository].
  const ManageLocalNotificationsUseCase(this.repository);

  /// Returns local notifications for [userId].
  Future<Either<Failure, List<LocalNotificationEntity>>> getNotifications(
    String userId,
  ) {
    return repository.getLocalNotifications(userId: userId);
  }

  /// Marks a single [notificationId] as read.
  Future<Either<Failure, void>> markAsRead(String notificationId) {
    return repository.markNotificationAsRead(notificationId);
  }

  /// Marks all notifications for [userId] as read.
  Future<Either<Failure, void>> markAllAsRead(String userId) {
    return repository.markAllNotificationsAsRead(userId: userId);
  }

  /// Reads whether local notifications are enabled.
  Future<Either<Failure, bool>> isEnabled() {
    return repository.getNotificationsEnabledPreference();
  }

  /// Persists the local notifications preference [enabled].
  Future<Either<Failure, bool>> setEnabled(bool enabled) {
    return repository.setNotificationsEnabledPreference(enabled);
  }
}
