// ============================================================================
// FILE: lib/features/home/data/repositories/home_repository_impl.dart
// OWNER: Developer 3 (Local Persistence & On-Device ML/OCR Lead)
// PHASE: Phase 2 – Local Data Layer, Cubits, Feature Widgets
// ============================================================================

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/dashboard_summary_entity.dart';
import '../../domain/entities/search_result_entity.dart';
import '../../domain/repositories/home_repository.dart';
import '../datasources/home_local_datasource.dart';

/// Concrete [HomeRepository] backed by [HomeLocalDataSource].
class HomeRepositoryImpl implements HomeRepository {
  /// Data source aggregating dashboard summaries and running OCR searches.
  final HomeLocalDataSource localDataSource;

  /// Creates a [HomeRepositoryImpl] delegating to [localDataSource].
  const HomeRepositoryImpl({required this.localDataSource});

  @override
  Future<Either<Failure, DashboardSummaryEntity>> getDashboardSummary({
    required String currentUserId,
  }) async {
    return _guard(
      () => localDataSource.getDashboardSummary(currentUserId: currentUserId),
    );
  }

  @override
  Future<Either<Failure, SearchResultEntity>> searchLibraryFullText({
    required String query,
    String? courseIdFilter,
  }) async {
    return _guard(
      () => localDataSource.searchLibraryFullText(
        query: query,
        courseIdFilter: courseIdFilter,
      ),
    );
  }

  Future<Either<Failure, T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Right<Failure, T>(await action());
    } on LocalCacheException catch (e) {
      return Left<Failure, T>(LocalStorageFailure(e.message));
    } catch (e) {
      return Left<Failure, T>(LocalStorageFailure(e.toString()));
    }
  }
}
