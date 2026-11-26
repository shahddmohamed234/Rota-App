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
 * - [ ] Implement `GetObjectionsUseCase` with `call` and `getById`.
 * ============================================================================
 */
