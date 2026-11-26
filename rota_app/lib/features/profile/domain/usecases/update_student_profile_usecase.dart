/*
 * ============================================================================
 * FILE: lib/features/profile/domain/usecases/update_student_profile_usecase.dart
 * OWNER: Developer 5 (State & Business Logic Lead)
 * PHASE: Phase 1 — Core Services, DTOs, Utils, Shared Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Validates and updates the authenticated student's profile details (full name,
 * university, department, semester, and optional student number) in Hive.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/error/failures.dart`
 * - `lib/features/auth/domain/entities/user_entity.dart`
 * - `lib/features/profile/domain/repositories/profile_repository.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 1 & Rule 5: Preserves the student's verified `.edu` email while
 *   updating profile attributes and returning the updated `UserEntity`.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create parameter class `class UpdateProfileParams`:
 *    - `final String userId;`
 *    - `final String fullName;`
 *    - `final String university;`
 *    - `final String department;`
 *    - `final int semester;`
 *    - `final String? studentNumber;`
 * 2. Create `class UpdateStudentProfileUseCase`:
 *    - `final ProfileRepository repository;`
 *    - `const UpdateStudentProfileUseCase(this.repository);`
 *    - `Future<Either<Failure, UserEntity>> call(UpdateProfileParams params) async`:
 *      - Validate `params.fullName.trim().length >= 2`, `params.university.trim().isNotEmpty`, and `params.department.trim().isNotEmpty`.
 *      - Delegate to `repository.updateStudentProfile(...)`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Define `UpdateProfileParams` and `UpdateStudentProfileUseCase`.
 * ============================================================================
 */
