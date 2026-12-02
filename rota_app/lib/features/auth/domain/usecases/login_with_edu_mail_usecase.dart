/*
 * ============================================================================
 * FILE: lib/features/auth/domain/usecases/login_with_edu_mail_usecase.dart
 * OWNER: Developer 5 (State & Business Logic Lead)
 * PHASE: Phase 1 — Core Services, DTOs, Utils, Shared Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Executes the Domain use case for authenticating a student using a university
 * `.edu` or `.edu.tr` email address and password.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/config/app_config.dart`
 * - `lib/core/error/failures.dart`
 * - `lib/features/auth/domain/entities/user_entity.dart`
 * - `lib/features/auth/domain/repositories/auth_repository.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 1 (.edu Domain Gate & No Guest Access): Performs domain-level
 *   pre-validation verifying that `email.trim().toLowerCase()` matches a valid
 *   `.edu` or `.edu.tr` domain before invoking `AuthRepository.loginWithEduEmail`.
 *   Non-educational emails immediately return `Left(EduDomainGateFailure(...))`.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create parameter class `class LoginParams`:
 *    - `final String email;`
 *    - `final String password;`
 *    - `const LoginParams({required this.email, required this.password});`
 * 2. Create `class LoginWithEduMailUseCase`:
 *    - `final AuthRepository repository;`
 *    - `const LoginWithEduMailUseCase(this.repository);`
 *    - `Future<Either<Failure, UserEntity>> call(LoginParams params) async`:
 *      - Trim and lowercase `params.email`.
 *      - Validate `.edu` / `.edu.tr` regex (`r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.edu(\.tr)?$'`).
 *      - If invalid, return `const Left(EduDomainGateFailure('Only valid .edu or .edu.tr university email addresses are permitted.'))`.
 *      - If `params.password.isEmpty`, return `const Left(ValidationFailure('Password cannot be empty.'))`.
 *      - Delegate to `repository.loginWithEduEmail(email: normalizedEmail, password: params.password)`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [x] Define `LoginParams` and `LoginWithEduMailUseCase`.
 * - [x] Enforce `.edu` / `.edu.tr` domain gate before repository invocation.
 * ============================================================================
 */

import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/utils/validators.dart';
import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

/// Parameters required to authenticate a student with a university `.edu` email.
class LoginParams extends Equatable {
  final String email;
  final String password;

  /// Creates [LoginParams] for [LoginWithEduMailUseCase].
  const LoginParams({
    required this.email,
    required this.password,
  });

  @override
  List<Object?> get props => <Object?>[email, password];
}

/// Authenticates a student using a validated `.edu` or `.edu.tr` email.
class LoginWithEduMailUseCase {
  final AuthRepository repository;

  /// Creates a [LoginWithEduMailUseCase] backed by [repository].
  const LoginWithEduMailUseCase(this.repository);

  /// Validates the `.edu` domain gate and non-empty password, then logs in.
  Future<Either<Failure, UserEntity>> call(LoginParams params) async {
    final String normalizedEmail = params.email.trim().toLowerCase();
    if (!Validators.isValidEduEmail(normalizedEmail)) {
      return const Left<Failure, UserEntity>(
        EduDomainGateFailure(
          'Only valid .edu or .edu.tr university email addresses are permitted.',
        ),
      );
    }

    if (params.password.isEmpty) {
      return const Left<Failure, UserEntity>(
        ValidationFailure('Password cannot be empty.'),
      );
    }

    return repository.loginWithEduEmail(
      email: normalizedEmail,
      password: params.password,
    );
  }
}
