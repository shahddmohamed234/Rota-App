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
 * - [ ] Implement `requestOtp` and `confirmOtpAndReset` in `ResetPasswordOtpUseCase`.
 * ============================================================================
 */
