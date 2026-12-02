/*
 * ============================================================================
 * FILE: lib/features/auth/domain/usecases/reset_password_otp_usecase.dart
 * OWNER: Developer 5 (State & Business Logic Lead)
 * PHASE: Phase 1 — Core Services, DTOs, Utils, Shared Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Orchestrates the 2-step offline Mock 6-digit OTP password recovery flow for
 * `.edu` student accounts.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/config/app_config.dart`
 * - `lib/core/error/failures.dart`
 * - `lib/features/auth/domain/repositories/auth_repository.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 1 (.edu Domain Gate & Local Mock 6-Digit OTP Flow):
 *   - Step 1 (`requestOtp`): Verifies the email is a registered `.edu`/`.edu.tr`
 *     account and generates a local 6-digit mock OTP (e.g., `"123456"`).
 *   - Step 2 (`confirmOtpAndReset`): Verifies the 6-digit OTP code and updates
 *     the user's stored SHA-256 password hash in Hive.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class ResetPasswordOtpUseCase`:
 *    - `final AuthRepository repository;`
 *    - `const ResetPasswordOtpUseCase(this.repository);`
 * 2. Step 1 Method:
 *    - `Future<Either<Failure, String>> requestOtp({required String email}) async`:
 *      - Validate `.edu` / `.edu.tr` email format; if invalid, return `Left(EduDomainGateFailure(...))`.
 *      - Delegate to `repository.requestPasswordResetOtp(email: email.trim().toLowerCase())`.
 * 3. Step 2 Method:
 *    - `Future<Either<Failure, void>> confirmOtpAndReset({required String email, required String otpCode, required String newPassword}) async`:
 *      - Validate `otpCode.trim().length == AppConfig.mockOtpLength` (6 digits).
 *      - Validate `newPassword.length >= AppConfig.minPasswordLength` (8 chars).
 *      - Delegate to `repository.verifyOtpAndResetPassword(...)`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [x] Implement `requestOtp` and `confirmOtpAndReset` in `ResetPasswordOtpUseCase`.
 * ============================================================================
 */

import '../../../../core/config/app_config.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/validators.dart';
import '../repositories/auth_repository.dart';

/// Orchestrates the 2-step offline Mock 6-digit OTP password reset flow.
class ResetPasswordOtpUseCase {
  final AuthRepository repository;

  /// Creates a [ResetPasswordOtpUseCase] backed by [repository].
  const ResetPasswordOtpUseCase(this.repository);

  /// Step 1: Validates [email] as `.edu` / `.edu.tr` and generates a mock OTP.
  Future<Either<Failure, String>> requestOtp({required String email}) async {
    final String normalizedEmail = email.trim().toLowerCase();
    if (!Validators.isValidEduEmail(normalizedEmail)) {
      return const Left<Failure, String>(
        EduDomainGateFailure(AppStrings.errInvalidEduEmail),
      );
    }

    return repository.requestPasswordResetOtp(email: normalizedEmail);
  }

  /// Step 2: Validates the 6-digit [otpCode] and [newPassword] length, then
  /// resets the stored password hash.
  Future<Either<Failure, void>> confirmOtpAndReset({
    required String email,
    required String otpCode,
    required String newPassword,
  }) async {
    final String normalizedEmail = email.trim().toLowerCase();
    if (!Validators.isValidEduEmail(normalizedEmail)) {
      return const Left<Failure, void>(
        EduDomainGateFailure(AppStrings.errInvalidEduEmail),
      );
    }

    final String trimmedOtp = otpCode.trim();
    if (trimmedOtp.length != AppConfig.mockOtpLength ||
        !RegExp(r'^\d{6}$').hasMatch(trimmedOtp)) {
      return const Left<Failure, void>(
        ValidationFailure('Enter a valid 6-digit OTP code.'),
      );
    }

    if (newPassword.length < AppConfig.minPasswordLength) {
      return const Left<Failure, void>(
        ValidationFailure(AppStrings.errPasswordTooShort),
      );
    }

    return repository.verifyOtpAndResetPassword(
      email: normalizedEmail,
      otpCode: trimmedOtp,
      newPassword: newPassword,
    );
  }
}
