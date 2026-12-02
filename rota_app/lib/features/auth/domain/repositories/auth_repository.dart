/*
 * ============================================================================
 * FILE: lib/features/auth/domain/repositories/auth_repository.dart
 * OWNER: Developer 4 (Data Models & Domain Contracts Lead)
 * PHASE: Phase 0 — Foundation
 * ============================================================================
 *
 * PURPOSE:
 * Declares the abstract Domain contract for student authentication, `.edu`
 * registration, local SHA-256 credential checks, Mock 6-digit OTP password
 * recovery, session retrieval, and Demo Account switching.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/error/failures.dart`
 * - `lib/features/auth/domain/entities/user_entity.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Constraint 1 & Rule 5 (Clean Repository Abstraction): Abstract interface
 *   decouples Domain/Presentation from Hive and SharedPreferences so a future
 *   cloud backend can be plugged in without touching UseCases or Cubits.
 * - Rule 1 (.edu Domain Gate, SHA-256 & Mock OTP): Defines contracts for `.edu`
 *   login, student registration, and 2-step Mock OTP password reset.
 * - Rule 4 (Demo Account Switcher): Exposes `switchDemoAccount` and
 *   `getDemoAccounts` so evaluators can toggle between Student A and Student B.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `abstract class AuthRepository`:
 *    - `Future<Either<Failure, UserEntity>> loginWithEduEmail({required String email, required String password});`
 *    - `Future<Either<Failure, UserEntity>> registerStudent({required String fullName, required String email, required String password, required String university, required String department, int semester = 3});`
 *    - `Future<Either<Failure, void>> logout();`
 *    - `Future<Either<Failure, UserEntity?>> getCurrentUser();`
 *    - `Future<Either<Failure, String>> requestPasswordResetOtp({required String email});`
 *      (Verifies `.edu` user exists in Hive, stores 6-digit mock OTP in preferences, and returns the mock OTP string for local display).
 *    - `Future<Either<Failure, void>> verifyOtpAndResetPassword({required String email, required String otpCode, required String newPassword});`
 *    - `Future<Either<Failure, UserEntity>> switchDemoAccount({required String targetUserId});`
 *    - `Future<Either<Failure, List<UserEntity>>> getAvailableDemoAccounts();`
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Declare `AuthRepository` abstract interface with all 8 asynchronous methods returning `Either<Failure, T>`.
 * ============================================================================
 */
import '../../../../core/error/failures.dart';
import '../entities/user_entity.dart';

abstract class AuthRepository {
  Future<Either<Failure, UserEntity>> loginWithEduEmail({
    required String email,
    required String password,
  });

  Future<Either<Failure, UserEntity>> registerStudent({
    required String fullName,
    required String email,
    required String password,
    required String university,
    required String department,
    int semester = 3,
  });

  Future<Either<Failure, void>> logout();

  Future<Either<Failure, UserEntity?>> getCurrentUser();

  Future<Either<Failure, String>> requestPasswordResetOtp({
    required String email,
  });

  Future<Either<Failure, void>> verifyOtpAndResetPassword({
    required String email,
    required String otpCode,
    required String newPassword,
  });

  Future<Either<Failure, UserEntity>> switchDemoAccount({
    required String targetUserId,
  });

  Future<Either<Failure, List<UserEntity>>> getAvailableDemoAccounts();
}
