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
 * - [x] Define `UpdateProfileParams` and `UpdateStudentProfileUseCase`.
 * ============================================================================
 */

import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../repositories/profile_repository.dart';

/// Parameters required to update an authenticated student's profile details.
class UpdateProfileParams extends Equatable {
  final String userId;
  final String fullName;
  final String university;
  final String department;
  final int semester;
  final String? studentNumber;

  /// Creates [UpdateProfileParams] for [UpdateStudentProfileUseCase].
  const UpdateProfileParams({
    required this.userId,
    required this.fullName,
    required this.university,
    required this.department,
    required this.semester,
    this.studentNumber,
  });

  @override
  List<Object?> get props => <Object?>[
    userId,
    fullName,
    university,
    department,
    semester,
    studentNumber,
  ];
}

/// Validates and updates editable student academic metadata in Hive.
class UpdateStudentProfileUseCase {
  final ProfileRepository repository;

  /// Creates an [UpdateStudentProfileUseCase] backed by [repository].
  const UpdateStudentProfileUseCase(this.repository);

  /// Validates student profile fields before delegating update to [repository].
  Future<Either<Failure, UserEntity>> call(UpdateProfileParams params) async {
    final String trimmedName = params.fullName.trim();
    if (trimmedName.length < 2) {
      return const Left<Failure, UserEntity>(
        ValidationFailure('Full name must contain at least 2 characters.'),
      );
    }

    final String trimmedUniversity = params.university.trim();
    if (trimmedUniversity.isEmpty) {
      return const Left<Failure, UserEntity>(
        ValidationFailure('University name cannot be empty.'),
      );
    }

    final String trimmedDepartment = params.department.trim();
    if (trimmedDepartment.isEmpty) {
      return const Left<Failure, UserEntity>(
        ValidationFailure('Department cannot be empty.'),
      );
    }

    final String? trimmedStudentNumber =
        params.studentNumber?.trim().isEmpty == true
        ? null
        : params.studentNumber?.trim();

    return repository.updateStudentProfile(
      userId: params.userId,
      fullName: trimmedName,
      university: trimmedUniversity,
      department: trimmedDepartment,
      semester: params.semester,
      studentNumber: trimmedStudentNumber,
    );
  }
}
