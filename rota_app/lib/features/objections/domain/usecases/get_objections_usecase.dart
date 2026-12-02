/*
 * ============================================================================
 * FILE: lib/features/objections/domain/usecases/get_objections_usecase.dart
 * OWNER: Developer 5 (State & Business Logic Lead)
 * PHASE: Phase 1 — Core Services, DTOs, Utils, Shared Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Fetches the list of OCR objections (`List<ObjectionEntity>`) filtered by
 * optional `ObjectionStatus` (`In Review`, `Resolved`, `Rejected`) or `noteId`,
 * or retrieves a single `ObjectionEntity` by ID.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/enums/objection_status.dart`
 * - `lib/core/error/failures.dart`
 * - `lib/features/objections/domain/entities/objection_entity.dart`
 * - `lib/features/objections/domain/repositories/objections_repository.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 4 & Rule 5: Supplies `ObjectionsCubit` with objections for the
 *   Objections Hub and Review Detail Page.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class GetObjectionsUseCase`:
 *    - `final ObjectionsRepository repository;`
 *    - `const GetObjectionsUseCase(this.repository);`
 *    - `Future<Either<Failure, List<ObjectionEntity>>> call({ObjectionStatus? statusFilter, String? noteIdFilter}) => repository.getObjections(statusFilter: statusFilter, noteIdFilter: noteIdFilter);`
 *    - `Future<Either<Failure, ObjectionEntity>> getById(String objectionId) => repository.getObjectionById(objectionId);`
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [x] Implement `GetObjectionsUseCase` with `call` and `getById`.
 * ============================================================================
 */

import '../../../../core/enums/objection_status.dart';
import '../../../../core/error/failures.dart';
import '../entities/objection_entity.dart';
import '../repositories/objections_repository.dart';

/// Fetches OCR objections filtered by status/note or retrieves one by ID.
class GetObjectionsUseCase {
  final ObjectionsRepository repository;

  /// Creates a [GetObjectionsUseCase] backed by [repository].
  const GetObjectionsUseCase(this.repository);

  /// Queries objections with optional [statusFilter] and [noteIdFilter].
  Future<Either<Failure, List<ObjectionEntity>>> call({
    ObjectionStatus? statusFilter,
    String? noteIdFilter,
  }) {
    return repository.getObjections(
      statusFilter: statusFilter,
      noteIdFilter: noteIdFilter,
    );
  }

  /// Retrieves a single [ObjectionEntity] by [objectionId].
  Future<Either<Failure, ObjectionEntity>> getById(String objectionId) {
    return repository.getObjectionById(objectionId);
  }
}
