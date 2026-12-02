/*
 * ============================================================================
 * FILE: lib/features/profile/domain/usecases/change_password_usecase.dart
 * OWNER: Developer 5 (State & Business Logic Lead)
 * PHASE: Phase 1 — Core Services, DTOs, Utils, Shared Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Validates and executes an authenticated student password change using local
 * SHA-256 hash verification.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/config/app_config.dart`
 * - `lib/core/error/failures.dart`
 * - `lib/features/profile/domain/repositories/profile_repository.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 1 (Local SHA-256 Password Hashing): Requires current password match,
 *   minimum 8 characters for `newPassword`, and ensures `newPassword != currentPassword`.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create parameter class `class ChangePasswordParams`:
 *    - `final String userId;`
 *    - `final String currentPassword;`
 *    - `final String newPassword;`
 *    - `final String confirmNewPassword;`
 * 2. Create `class ChangePasswordUseCase`:
 *    - `final ProfileRepository repository;`
 *    - `const ChangePasswordUseCase(this.repository);`
 *    - `Future<Either<Failure, void>> call(ChangePasswordParams params) async`:
 *      - Validate `params.newPassword.length >= AppConfig.minPasswordLength` (8).
 *      - Validate `params.newPassword == params.confirmNewPassword`.
 *      - Validate `params.newPassword != params.currentPassword`.
 *      - Delegate to `repository.changePassword(userId: params.userId, currentPassword: params.currentPassword, newPassword: params.newPassword)`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [x] Define `ChangePasswordParams` and `ChangePasswordUseCase`.
 * ============================================================================
 */

import 'package:equatable/equatable.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/error/failures.dart';
import '../repositories/profile_repository.dart';

/// Parameters required to change a student's local SHA-256 password.
class ChangePasswordParams extends Equatable {
  final String userId;
  final String currentPassword;
  final String newPassword;
  final String confirmNewPassword;

  /// Creates [ChangePasswordParams] for [ChangePasswordUseCase].
  const ChangePasswordParams({
    required this.userId,
    required this.currentPassword,
    required this.newPassword,
    required this.confirmNewPassword,
  });

  @override
  List<Object?> get props => <Object?>[
    userId,
    currentPassword,
    newPassword,
    confirmNewPassword,
  ];
}

/// Validates password policy rules and updates the stored SHA-256 hash.
class ChangePasswordUseCase {
  final ProfileRepository repository;

  /// Creates a [ChangePasswordUseCase] backed by [repository].
  const ChangePasswordUseCase(this.repository);

  /// Enforces password length, confirmation match, and non-reuse before
  /// delegating verification and update to [repository].
  Future<Either<Failure, void>> call(ChangePasswordParams params) async {
    if (params.currentPassword.isEmpty) {
      return const Left<Failure, void>(
        ValidationFailure('Please enter your current password.'),
      );
    }

    if (params.newPassword.length < AppConfig.minPasswordLength) {
      return const Left<Failure, void>(
        ValidationFailure(
          'New password must be at least ${AppConfig.minPasswordLength} characters.',
        ),
      );
    }

    if (params.newPassword != params.confirmNewPassword) {
      return const Left<Failure, void>(
        ValidationFailure('New password and confirmation do not match.'),
      );
    }

    if (params.newPassword == params.currentPassword) {
      return const Left<Failure, void>(
        ValidationFailure(
          'New password must differ from your current password.',
        ),
      );
    }

    return repository.changePassword(
      userId: params.userId,
      currentPassword: params.currentPassword,
      newPassword: params.newPassword,
    );
  }
}
