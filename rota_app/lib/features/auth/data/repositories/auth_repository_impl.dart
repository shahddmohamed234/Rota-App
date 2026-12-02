// ============================================================================
// FILE: lib/features/auth/data/repositories/auth_repository_impl.dart
// OWNER: Developer 3 (Local Persistence & On-Device ML/OCR Lead)
// PHASE: Phase 2 – Local Data Layer, Cubits, Feature Widgets
// ============================================================================

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_datasource.dart';
import '../models/user_model.dart';

/// Concrete [AuthRepository] backed by [AuthLocalDataSource].
class AuthRepositoryImpl implements AuthRepository {
  /// Data source handling Hive and preferences persistence for auth.
  final AuthLocalDataSource localDataSource;

  /// Creates an [AuthRepositoryImpl] delegating to [localDataSource].
  const AuthRepositoryImpl({required this.localDataSource});

  @override
  Future<Either<Failure, UserEntity>> loginWithEduEmail({
    required String email,
    required String password,
  }) async {
    return _guard(() async {
      final UserModel model = await localDataSource.loginWithEduEmail(
        email: email,
        password: password,
      );
      return model.toEntity();
    });
  }

  @override
  Future<Either<Failure, UserEntity>> registerStudent({
    required String fullName,
    required String email,
    required String password,
    required String university,
    required String department,
    int semester = 3,
  }) async {
    return _guard(() async {
      final UserModel model = await localDataSource.registerStudent(
        fullName: fullName,
        email: email,
        password: password,
        university: university,
        department: department,
        semester: semester,
      );
      return model.toEntity();
    });
  }

  @override
  Future<Either<Failure, void>> logout() async {
    return _guard(() => localDataSource.logout());
  }

  @override
  Future<Either<Failure, UserEntity?>> getCurrentUser() async {
    return _guard(() async {
      final UserModel? model = await localDataSource.getCurrentUser();
      return model?.toEntity();
    });
  }

  @override
  Future<Either<Failure, String>> requestPasswordResetOtp({
    required String email,
  }) async {
    return _guard(
      () => localDataSource.requestPasswordResetOtp(email: email),
    );
  }

  @override
  Future<Either<Failure, void>> verifyOtpAndResetPassword({
    required String email,
    required String otpCode,
    required String newPassword,
  }) async {
    return _guard(
      () => localDataSource.verifyOtpAndResetPassword(
        email: email,
        otpCode: otpCode,
        newPassword: newPassword,
      ),
    );
  }

  @override
  Future<Either<Failure, UserEntity>> switchDemoAccount({
    required String targetUserId,
  }) async {
    return _guard(() async {
      final UserModel model = await localDataSource.switchDemoAccount(
        targetUserId: targetUserId,
      );
      return model.toEntity();
    });
  }

  @override
  Future<Either<Failure, List<UserEntity>>> getAvailableDemoAccounts() async {
    return _guard(() async {
      final List<UserModel> models =
          await localDataSource.getAvailableDemoAccounts();
      return models
          .map((UserModel m) => m.toEntity())
          .toList(growable: false);
    });
  }

  Future<Either<Failure, T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Right<Failure, T>(await action());
    } on UnauthorizedEduDomaninException catch (e) {
      return Left<Failure, T>(EduDomainGateFailure(e.message));
    } on InvalidOtpException catch (e) {
      return Left<Failure, T>(AuthFailure(e.message));
    } on AuthenticationException catch (e) {
      return Left<Failure, T>(AuthFailure(e.message));
    } on LocalCacheException catch (e) {
      return Left<Failure, T>(LocalStorageFailure(e.message));
    } catch (e) {
      return Left<Failure, T>(AuthFailure(e.toString()));
    }
  }
}
