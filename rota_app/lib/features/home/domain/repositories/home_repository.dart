/*
 * ============================================================================
 * FILE: lib/features/home/domain/repositories/home_repository.dart
 * OWNER: Developer 4 (Data Models & Domain Contracts Lead)
 * PHASE: Phase 0 — Foundation
 * ============================================================================
 *
 * PURPOSE:
 * Declares the abstract Domain repository contract for loading the Home
 * Dashboard summary and executing full-text offline OCR searches across the
 * ROTA library.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/error/failures.dart`
 * - `lib/features/home/domain/entities/dashboard_summary_entity.dart`
 * - `lib/features/home/domain/entities/search_result_entity.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Constraint 1 & Rule 5: Abstract interface returning `Either<Failure, T>`
 *   decoupled from Hive.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `abstract class HomeRepository`:
 *    - `Future<Either<Failure, DashboardSummaryEntity>> getDashboardSummary({required String currentUserId});`
 *    - `Future<Either<Failure, SearchResultEntity>> searchLibraryFullText({required String query, String? courseIdFilter});`
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Declare `HomeRepository` with `getDashboardSummary` and `searchLibraryFullText`.
 * ============================================================================
 */
import '../../../../core/error/failures.dart';

import '../entities/dashboard_summary_entity.dart';
import '../entities/search_result_entity.dart';

abstract class HomeRepository {
  Future<Either<Failure, DashboardSummaryEntity>> getDashboardSummary({
    required String currentUserId,
  });

  Future<Either<Failure, SearchResultEntity>> searchLibraryFullText({
    required String query,
    String? courseIdFilter,
  });
}
