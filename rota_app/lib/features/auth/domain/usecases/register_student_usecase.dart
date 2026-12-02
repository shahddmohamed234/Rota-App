/*
 * ============================================================================
 * FILE: lib/features/auth/domain/usecases/register_student_usecase.dart
 * OWNER: Developer 5 (State & Business Logic Lead)
 * PHASE: Phase 1 — Core Services, DTOs, Utils, Shared Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Validates and registers a new university student account with a `.edu` or
 * `.edu.tr` email address, full name, university, department, and password.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/config/app_config.dart`
 * - `lib/core/error/failures.dart`
 * - `lib/features/auth/domain/entities/user_entity.dart`
 * - `lib/features/auth/domain/repositories/auth_repository.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 1 (.edu Domain Gate & SHA-256 Password Storage): Rejects any
 *   registration attempt whose email does not end with `.edu` or `.edu.tr`,
 *   rejects passwords shorter than 8 characters, and requires terms agreement.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create parameter class `class RegisterStudentParams`:
 *    - `final String fullName;`
 *    - `final String email;`
 *    - `final String password;`
 *    - `final String university;`
 *    - `final String department;`
 *    - `final int semester;`
 *    - `final bool acceptedTerms;`
 * 2. Create `class RegisterStudentUseCase`:
 *    - `final AuthRepository repository;`
 *    - `Future<Either<Failure, UserEntity>> call(RegisterStudentParams params) async`:
 *      - Check `if (!params.acceptedTerms)` -> return `Left(ValidationFailure('You must accept the academic integrity terms.'))`.
 *      - Validate `.edu` / `.edu.tr` email format -> if invalid, return `Left(EduDomainGateFailure(...))`.
 *      - Check `params.password.length >= AppConfig.minPasswordLength` -> if false, return `Left(ValidationFailure('Password must be at least 8 characters.'))`.
 *      - Check `params.fullName.trim().length >= 2`.
 *      - Delegate to `repository.registerStudent(...)`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [x] Define `RegisterStudentParams` and `RegisterStudentUseCase`.
 * - [x] Enforce `.edu`/`.edu.tr` check, minimum 8-char password check, and terms acceptance.
 * ============================================================================
 */

import 'package:equatable/equatable.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/validators.dart';
import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

/// Parameters required to register a new `.edu` university student account.
class RegisterStudentParams extends Equatable {
  final String fullName;
  final String email;
  final String password;
  final String university;
  final String department;
  final int semester;
  final bool acceptedTerms;

  /// Creates [RegisterStudentParams] for [RegisterStudentUseCase].
  const RegisterStudentParams({
    required this.fullName,
    required this.email,
    required this.password,
    required this.university,
    required this.department,
    this.semester = 3,
    required this.acceptedTerms,
  });

  @override
  List<Object?> get props => <Object?>[
    fullName,
    email,
    password,
    university,
    department,
    semester,
    acceptedTerms,
  ];
}

/// Validates and registers a new university student account.
class RegisterStudentUseCase {
  final AuthRepository repository;

  /// Creates a [RegisterStudentUseCase] backed by [repository].
  const RegisterStudentUseCase(this.repository);

  /// Enforces terms acceptance, `.edu` domain gate, and password rules before
  /// delegating registration to [repository].
  Future<Either<Failure, UserEntity>> call(
    RegisterStudentParams params,
  ) async {
    if (!params.acceptedTerms) {
      return const Left<Failure, UserEntity>(
        ValidationFailure('You must accept the academic integrity terms.'),
      );
    }

    final String trimmedName = params.fullName.trim();
    if (trimmedName.length < 2) {
      return const Left<Failure, UserEntity>(
        ValidationFailure('Full name must contain at least 2 characters.'),
      );
    }

    final String normalizedEmail = params.email.trim().toLowerCase();
    if (!Validators.isValidEduEmail(normalizedEmail)) {
      return const Left<Failure, UserEntity>(
        EduDomainGateFailure(AppStrings.errInvalidEduEmail),
      );
    }

    if (params.password.length < AppConfig.minPasswordLength) {
      return const Left<Failure, UserEntity>(
        ValidationFailure(
          'Password must be at least ${AppConfig.minPasswordLength} characters.',
        ),
      );
    }

    final String trimmedUniversity = params.university.trim();
    if (trimmedUniversity.isEmpty) {
      return const Left<Failure, UserEntity>(
        ValidationFailure('University name is required.'),
      );
    }

    final String trimmedDepartment = params.department.trim();
    if (trimmedDepartment.isEmpty) {
      return const Left<Failure, UserEntity>(
        ValidationFailure('Department is required.'),
      );
    }

    return repository.registerStudent(
      fullName: trimmedName,
      email: normalizedEmail,
      password: params.password,
      university: trimmedUniversity,
      department: trimmedDepartment,
      semester: params.semester,
    );
  }
}
