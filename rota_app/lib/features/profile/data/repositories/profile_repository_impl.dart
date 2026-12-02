// ============================================================================
// FILE: lib/features/profile/data/repositories/profile_repository_impl.dart
// OWNER: Developer 3 (Local Persistence & On-Device ML/OCR Lead)
// PHASE: Phase 2 – Local Data Layer, Cubits, Feature Widgets
// ============================================================================

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../auth/data/models/user_model.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../domain/entities/local_notification_entity.dart';
import '../../domain/repositories/profile_repository.dart';
import '../datasources/profile_local_datasource.dart';
import '../models/local_notification_model.dart';

/// Concrete [ProfileRepository] backed by [ProfileLocalDataSource].
class ProfileRepositoryImpl implements ProfileRepository {
  /// Data source executing Hive and preferences operations for student profiles.
  final ProfileLocalDataSource localDataSource;

  /// Creates a [ProfileRepositoryImpl] delegating to [localDataSource].
  const ProfileRepositoryImpl({required this.localDataSource});

  @override
  Future<Either<Failure, UserEntity>> updateStudentProfile({
    required String userId,
    required String fullName,
    required String university,
    required String department,
    required int semester,
    String? studentNumber,
  }) async {
    return _guard(() async {
      final UserModel model = await localDataSource.updateStudentProfile(
        userId: userId,
        fullName: fullName,
        university: university,
        department: department,
        semester: semester,
        studentNumber: studentNumber,
      );
      return model.toEntity();
    });
  }

  @override
  Future<Either<Failure, void>> changePassword({
    required String userId,
    required String currentPassword,
    required String newPassword,
  }) async {
    return _guard(
      () => localDataSource.changePassword(
        userId: userId,
        currentPassword: currentPassword,
        newPassword: newPassword,
      ),
    );
  }

  @override
  Future<Either<Failure, List<LocalNotificationEntity>>> getLocalNotifications({
    required String userId,
  }) async {
    return _guard(() async {
      final List<LocalNotificationModel> models =
          await localDataSource.getLocalNotifications(userId: userId);
      return models
          .map((LocalNotificationModel m) => m.toEntity())
          .toList(growable: false);
    });
  }

  @override
  Future<Either<Failure, void>> markNotificationAsRead(
    String notificationId,
  ) async {
    return _guard(
      () => localDataSource.markNotificationAsRead(notificationId),
    );
  }

  @override
  Future<Either<Failure, void>> markAllNotificationsAsRead({
    required String userId,
  }) async {
    return _guard(
      () => localDataSource.markAllNotificationsAsRead(userId: userId),
    );
  }

  @override
  Future<Either<Failure, bool>> getNotificationsEnabledPreference() async {
    return _guard(() => localDataSource.getNotificationsEnabled());
  }

  @override
  Future<Either<Failure, bool>> setNotificationsEnabledPreference(
    bool enabled,
  ) async {
    return _guard(() => localDataSource.setNotificationsEnabled(enabled));
  }

  Future<Either<Failure, T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Right<Failure, T>(await action());
    } on AuthenticationException catch (e) {
      return Left<Failure, T>(AuthFailure(e.message));
    } on LocalCacheException catch (e) {
      return Left<Failure, T>(LocalStorageFailure(e.message));
    } catch (e) {
      return Left<Failure, T>(LocalStorageFailure(e.toString()));
    }
  }
}
