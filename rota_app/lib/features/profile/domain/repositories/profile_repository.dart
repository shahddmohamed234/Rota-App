/*
 * ============================================================================
 * FILE: lib/features/profile/domain/repositories/profile_repository.dart
 * OWNER: Developer 4 (Data Models & Domain Contracts Lead)
 * PHASE: Phase 0 — Foundation
 * ============================================================================
 *
 * PURPOSE:
 * Declares the abstract Domain repository contract for updating student
 * profile metadata (`UserEntity`), changing passwords using SHA-256 hashing,
 * querying student upload/objection activity stats, and managing local
 * notifications.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/error/failures.dart`
 * - `lib/features/auth/domain/entities/user_entity.dart`
 * - `lib/features/profile/domain/entities/local_notification_entity.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 1 (.edu Domain Gate & SHA-256 Password Storage): Password changes
 *   require verifying the current password's SHA-256 hash before storing the
 *   new SHA-256 hash. `.edu` email remains immutable or strictly validated.
 * - Rule 5 (Single Source of Truth): Uses `UserEntity` from `features/auth`.
 *   Zero Karma points.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `abstract class ProfileRepository`:
 *    - `Future<Either<Failure, UserEntity>> updateStudentProfile({required String userId, required String fullName, required String university, required String department, required int semester, String? studentNumber});`
 *    - `Future<Either<Failure, void>> changePassword({required String userId, required String currentPassword, required String newPassword});`
 *    - `Future<Either<Failure, List<LocalNotificationEntity>>> getLocalNotifications({required String userId});`
 *    - `Future<Either<Failure, void>> markNotificationAsRead(String notificationId);`
 *    - `Future<Either<Failure, void>> markAllNotificationsAsRead({required String userId});`
 *    - `Future<Either<Failure, bool>> getNotificationsEnabledPreference();`
 *    - `Future<Either<Failure, bool>> setNotificationsEnabledPreference(bool enabled);`
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Declare `ProfileRepository` interface with all 7 methods returning `Either<Failure, T>`.
 * ============================================================================
 */
import '../../../../core/error/failures.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../entities/local_notification_entity.dart';

abstract class ProfileRepository {
  Future<Either<Failure, UserEntity>> updateStudentProfile({
    required String userId,
    required String fullName,
    required String university,
    required String department,
    required int semester,
    String? studentNumber,
  });

  Future<Either<Failure, void>> changePassword({
    required String userId,
    required String currentPassword,
    required String newPassword,
  });

  Future<Either<Failure, List<LocalNotificationEntity>>> getLocalNotifications({
    required String userId,
  });

  Future<Either<Failure, void>> markNotificationAsRead(String notificationId);

  Future<Either<Failure, void>> markAllNotificationsAsRead({
    required String userId,
  });

  Future<Either<Failure, bool>> getNotificationsEnabledPreference();

  Future<Either<Failure, bool>> setNotificationsEnabledPreference(bool enabled);
}
