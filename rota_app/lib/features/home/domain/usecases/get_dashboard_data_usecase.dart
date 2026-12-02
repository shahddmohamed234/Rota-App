/*
 * ============================================================================
 * FILE: lib/features/home/domain/usecases/get_dashboard_data_usecase.dart
 * OWNER: Developer 5 (State & Business Logic Lead)
 * PHASE: Phase 1 — Core Services, DTOs, Utils, Shared Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Fetches the `DashboardSummaryEntity` for the currently authenticated student
 * to populate `HomeDashboardPage`.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/error/failures.dart`
 * - `lib/features/home/domain/entities/dashboard_summary_entity.dart`
 * - `lib/features/home/domain/repositories/home_repository.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 4 & Rule 5: Provides personalized dashboard counters including pending
 *   OCR objections awaiting the current Note Owner's decision.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class GetDashboardDataUseCase`:
 *    - `final HomeRepository repository;`
 *    - `const GetDashboardDataUseCase(this.repository);`
 *    - `Future<Either<Failure, DashboardSummaryEntity>> call({required String currentUserId}) => repository.getDashboardSummary(currentUserId: currentUserId);`
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [x] Implement `GetDashboardDataUseCase`.
 * ============================================================================
 */

import '../../../../core/error/failures.dart';
import '../entities/dashboard_summary_entity.dart';
import '../repositories/home_repository.dart';

/// Fetches the personalized Home Dashboard summary for the active student.
class GetDashboardDataUseCase {
  final HomeRepository repository;

  /// Creates a [GetDashboardDataUseCase] backed by [repository].
  const GetDashboardDataUseCase(this.repository);

  /// Loads dashboard summary cards and pending owner review counts.
  Future<Either<Failure, DashboardSummaryEntity>> call({
    required String currentUserId,
  }) {
    return repository.getDashboardSummary(currentUserId: currentUserId);
  }
}
