// ============================================================================
// FILE: lib/features/auth/data/datasources/auth_local_datasource.dart
// OWNER: Developer 3 (Local Persistence & On-Device ML/OCR Lead)
// PHASE: Phase 2 – Local Data Layer, Cubits, Feature Widgets
// ============================================================================

import '../../../../core/config/app_config.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/services/hive_init_service.dart';
import '../../../../core/services/local_perferences_service.dart';
import '../../../../core/services/security_hash_service.dart';
import '../../../../core/utils/validators.dart';
import '../models/user_model.dart';

/// Contract for local Hive reads and writes for student authentication.
abstract class AuthLocalDataSource {
  /// Logs in a student by verifying their `.edu` email and SHA-256 password.
  Future<UserModel> loginWithEduEmail({
    required String email,
    required String password,
  });

  /// Registers a new student account after domain validation and duplicate check.
  Future<UserModel> registerStudent({
    required String fullName,
    required String email,
    required String password,
    required String university,
    required String department,
    int semester = 3,
  });

  /// Clears the active user session from [LocalPreferencesService].
  Future<void> logout();

  /// Returns the currently signed-in [UserModel], or `null` if none.
  Future<UserModel?> getCurrentUser();

  /// Generates a 6-digit mock OTP for offline password recovery.
  Future<String> requestPasswordResetOtp({required String email});

  /// Verifies the OTP code and replaces the user's password hash in Hive.
  Future<void> verifyOtpAndResetPassword({
    required String email,
    required String otpCode,
    required String newPassword,
  });

  /// Switches the demo account to [targetUserId] and returns the [UserModel].
  Future<UserModel> switchDemoAccount({required String targetUserId});

  /// Returns all seeded demo student accounts from Hive.
  Future<List<UserModel>> getAvailableDemoAccounts();
}

/// [AuthLocalDataSource] implementation backed by [HiveInitService] and
/// [LocalPreferencesService].
class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  /// Creates an [AuthLocalDataSourceImpl] with the required service dependencies.
  const AuthLocalDataSourceImpl({
    required this._hiveService,
    required this._preferencesService,
    required this._hashService,
  });

  final HiveInitService _hiveService;
  final LocalPreferencesService _preferencesService;
  final SecurityHashService _hashService;

  @override
  Future<UserModel> loginWithEduEmail({
    required String email,
    required String password,
  }) async {
    try {
      final String normalizedEmail = email.trim().toLowerCase();
      if (!Validators.isValidEduEmail(normalizedEmail)) {
        throw const UnauthorizedEduDomaninException(
          'Only university .edu or .edu.tr email addresses are allowed.',
        );
      }

      final UserModel? user = _hiveService.usersBox.values
          .whereType<Map>()
          .map((dynamic raw) => UserModel.fromMap(raw as Map<dynamic, dynamic>))
          .cast<UserModel?>()
          .firstWhere(
            (UserModel? u) =>
                u?.email.toLowerCase() == normalizedEmail,
            orElse: () => null,
          );

      if (user == null) {
        throw AuthenticationException(
          'No student account found for $normalizedEmail.',
        );
      }

      final bool verified = _hashService.verifyPassword(
        email: user.email,
        plainPassword: password,
        storedHash: user.passwordHash,
      );
      if (!verified) {
        throw const AuthenticationException('Incorrect password.');
      }

      await _preferencesService.setCurrentUserId(user.id);
      await _preferencesService.setOnboarded(true);
      return user;
    } on RotaAppException {
      rethrow;
    } catch (e) {
      throw LocalCacheException('Login failed: $e');
    }
  }

  @override
  Future<UserModel> registerStudent({
    required String fullName,
    required String email,
    required String password,
    required String university,
    required String department,
    int semester = 3,
  }) async {
    try {
      final String normalizedEmail = email.trim().toLowerCase();
      if (!Validators.isValidEduEmail(normalizedEmail)) {
        throw const UnauthorizedEduDomaninException(
          'Only university .edu or .edu.tr email addresses are allowed.',
        );
      }

      final bool alreadyExists = _hiveService.usersBox.values
          .whereType<Map>()
          .any(
            (dynamic raw) =>
                (raw as Map<dynamic, dynamic>)['email']
                    ?.toString()
                    .toLowerCase() ==
                normalizedEmail,
          );

      if (alreadyExists) {
        throw AuthenticationException(
          'An account with email $normalizedEmail already exists.',
        );
      }

      final String passwordHash = _hashService.hashPassword(
        email: normalizedEmail,
        plainPassword: password,
      );

      final String newId =
          'user_${DateTime.now().millisecondsSinceEpoch}';
      final UserModel newUser = UserModel(
        id: newId,
        fullName: fullName.trim(),
        email: normalizedEmail,
        university: university.trim(),
        department: department.trim(),
        semester: semester,
        createdAt: DateTime.now(),
        passwordHash: passwordHash,
      );

      await _hiveService.usersBox.put(newUser.id, newUser.toMap());
      await _preferencesService.setCurrentUserId(newUser.id);
      await _preferencesService.setOnboarded(true);
      return newUser;
    } on RotaAppException {
      rethrow;
    } catch (e) {
      throw LocalCacheException('Registration failed: $e');
    }
  }

  @override
  Future<void> logout() async {
    try {
      await _preferencesService.clearCurrentUserId();
    } catch (e) {
      throw LocalCacheException('Logout failed: $e');
    }
  }

  @override
  Future<UserModel?> getCurrentUser() async {
    try {
      final String? userId = _preferencesService.currentUserId;
      if (userId == null || userId.isEmpty) {
        return null;
      }

      final dynamic raw = _hiveService.usersBox.get(userId);
      if (raw == null) {
        return null;
      }
      return UserModel.fromMap(raw as Map<dynamic, dynamic>);
    } catch (e) {
      throw LocalCacheException('Failed to retrieve current user: $e');
    }
  }

  @override
  Future<String> requestPasswordResetOtp({required String email}) async {
    try {
      final String normalizedEmail = email.trim().toLowerCase();
      if (!Validators.isValidEduEmail(normalizedEmail)) {
        throw const UnauthorizedEduDomaninException(
          'Only university .edu or .edu.tr email addresses are allowed.',
        );
      }

      final bool exists = _hiveService.usersBox.values
          .whereType<Map>()
          .any(
            (dynamic raw) =>
                (raw as Map<dynamic, dynamic>)['email']
                    ?.toString()
                    .toLowerCase() ==
                normalizedEmail,
          );

      if (!exists) {
        throw AuthenticationException(
          'No account found for $normalizedEmail.',
        );
      }

      final String otp = _hashService.generateMockSixDigitOtp();
      await _preferencesService.setActiveMockOtp(otp);
      return otp;
    } on RotaAppException {
      rethrow;
    } catch (e) {
      throw LocalCacheException('OTP request failed: $e');
    }
  }

  @override
  Future<void> verifyOtpAndResetPassword({
    required String email,
    required String otpCode,
    required String newPassword,
  }) async {
    try {
      final String storedOtp = _preferencesService.activeMockOtp;
      if (otpCode != storedOtp) {
        throw const InvalidOtpException('Invalid or expired OTP code.');
      }

      final String normalizedEmail = email.trim().toLowerCase();
      final UserModel? user = _hiveService.usersBox.values
          .whereType<Map>()
          .map((dynamic raw) => UserModel.fromMap(raw as Map<dynamic, dynamic>))
          .cast<UserModel?>()
          .firstWhere(
            (UserModel? u) =>
                u?.email.toLowerCase() == normalizedEmail,
            orElse: () => null,
          );

      if (user == null) {
        throw AuthenticationException(
          'No account found for $normalizedEmail.',
        );
      }

      final String newHash = _hashService.hashPassword(
        email: user.email,
        plainPassword: newPassword,
      );

      final UserModel updated = user.copyWithModel(passwordHash: newHash);
      await _hiveService.usersBox.put(user.id, updated.toMap());
    } on RotaAppException {
      rethrow;
    } catch (e) {
      throw LocalCacheException('Password reset failed: $e');
    }
  }

  @override
  Future<UserModel> switchDemoAccount({
    required String targetUserId,
  }) async {
    try {
      final dynamic raw = _hiveService.usersBox.get(targetUserId);
      if (raw == null) {
        throw LocalCacheException(
          'Demo account not found: $targetUserId',
        );
      }
      final UserModel user =
          UserModel.fromMap(raw as Map<dynamic, dynamic>);
      await _preferencesService.setCurrentUserId(user.id);
      return user;
    } on RotaAppException {
      rethrow;
    } catch (e) {
      throw LocalCacheException('Demo account switch failed: $e');
    }
  }

  @override
  Future<List<UserModel>> getAvailableDemoAccounts() async {
    try {
      return _hiveService.usersBox.values
          .whereType<Map>()
          .map(
            (dynamic raw) =>
                UserModel.fromMap(raw as Map<dynamic, dynamic>),
          )
          .where(
            (UserModel u) =>
                u.id == AppConfig.demoStudentAId ||
                u.id == AppConfig.demoStudentBId,
          )
          .toList(growable: false);
    } catch (e) {
      throw LocalCacheException('Failed to load demo accounts: $e');
    }
  }
}
