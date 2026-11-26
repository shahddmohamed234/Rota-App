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
 * - [ ] Define `RegisterStudentParams` and `RegisterStudentUseCase`.
 * - [ ] Enforce `.edu`/`.edu.tr` check, minimum 8-char password check, and terms acceptance.
 * ============================================================================
 */
