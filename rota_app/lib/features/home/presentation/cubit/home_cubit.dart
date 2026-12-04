/*
 * ============================================================================
 * FILE: lib/features/home/presentation/cubit/home_cubit.dart
 * OWNER: Developer 5 (State & Business Logic Lead)
 * PHASE: Phase 2 — Local Data Layer, Cubits, Feature Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Drives `HomeDashboardPage` and `GlobalSearchResultsPage` by loading the
 * student's personalized dashboard summary and executing full-text OCR searches
 * via `GetDashboardDataUseCase` and `SearchLibraryUseCase`.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `package:flutter_bloc/flutter_bloc.dart`
 * - `lib/features/home/domain/usecases/get_dashboard_data_usecase.dart`
 * - `lib/features/home/domain/usecases/search_library_usecase.dart`
 * - `lib/features/home/presentation/cubit/home_state.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Constraint 2 (Cubit Only): Exposes `loadDashboard` and `executeFullTextSearch`
 *   directly without BLoC event classes.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class HomeCubit extends Cubit<HomeState>`:
 *    - `final GetDashboardDataUseCase getDashboardDataUseCase;`
 *    - `final SearchLibraryUseCase searchLibraryUseCase;`
 * 2. Methods to implement:
 *    - `Future<void> loadDashboard({required String currentUserId}) async`:
 *      - Emits `HomeStatus.loading`, calls `getDashboardDataUseCase(currentUserId: currentUserId)`, and emits `HomeStatus.loaded` or `HomeStatus.error`.
 *    - `Future<void> executeFullTextSearch(String query, {String? courseIdFilter}) async`:
 *      - Emits `state.copyWith(status: HomeStatus.searching, searchQuery: query)`.
 *      - Calls `searchLibraryUseCase(query: query, courseIdFilter: courseIdFilter)`.
 *      - Emits `HomeStatus.searchLoaded` with `searchResult` or `HomeStatus.error`.
 *    - `void clearSearch() => emit(state.copyWith(status: HomeStatus.loaded, searchQuery: '', searchResult: null));`
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [x] Implement `HomeCubit` with `loadDashboard`, `executeFullTextSearch`, and `clearSearch`.
 * ============================================================================
 */

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/dashboard_summary_entity.dart';
import '../../domain/entities/search_result_entity.dart';
import '../../domain/usecases/get_dashboard_data_usecase.dart';
import '../../domain/usecases/search_library_usecase.dart';
import 'home_state.dart';

/// Manages Home Dashboard data loading and global full-text OCR search.
class HomeCubit extends Cubit<HomeState> {
  final GetDashboardDataUseCase getDashboardDataUseCase;
  final SearchLibraryUseCase searchLibraryUseCase;

  int _dashboardRequestToken = 0;
  int _searchRequestToken = 0;
  String? _activeUserId;

  /// Creates a [HomeCubit] backed by [getDashboardDataUseCase] and
  /// [searchLibraryUseCase].
  HomeCubit({
    required this.getDashboardDataUseCase,
    required this.searchLibraryUseCase,
  }) : super(HomeState.initial());

  /// Loads personalized dashboard summary cards for [currentUserId].
  ///
  /// Uses a request token and active-user check so stale async responses from
  /// a previously active student never overwrite a newly switched account.
  Future<void> loadDashboard({required String currentUserId}) async {
    _activeUserId = currentUserId;
    final int requestToken = ++_dashboardRequestToken;

    emit(
      state.copyWith(
        status: HomeStatus.loading,
        clearErrorMessage: true,
      ),
    );

    final Either<Failure, DashboardSummaryEntity> result =
        await getDashboardDataUseCase(currentUserId: currentUserId);
    if (requestToken != _dashboardRequestToken ||
        _activeUserId != currentUserId) {
      return;
    }

    result.fold(
      (Failure failure) => emit(
        state.copyWith(
          status: HomeStatus.error,
          errorMessage: failure.message,
        ),
      ),
      (DashboardSummaryEntity summary) => emit(
        state.copyWith(
          status: HomeStatus.loaded,
          summary: summary,
          clearErrorMessage: true,
        ),
      ),
    );
  }

  /// Executes full-text offline search across courses, titles, and OCR text.
  Future<void> executeFullTextSearch(
    String query, {
    String? courseIdFilter,
  }) async {
    final String trimmedQuery = query.trim();
    if (trimmedQuery.isEmpty && courseIdFilter == null) {
      clearSearch();
      return;
    }

    final int searchToken = ++_searchRequestToken;

    emit(
      state.copyWith(
        status: HomeStatus.searching,
        searchQuery: query,
        clearErrorMessage: true,
      ),
    );

    final Either<Failure, SearchResultEntity> result =
        await searchLibraryUseCase(
          query: trimmedQuery,
          courseIdFilter: courseIdFilter,
        );
    if (searchToken != _searchRequestToken) {
      return;
    }

    result.fold(
      (Failure failure) => emit(
        state.copyWith(
          status: HomeStatus.error,
          errorMessage: failure.message,
        ),
      ),
      (SearchResultEntity searchResult) => emit(
        state.copyWith(
          status: HomeStatus.searchLoaded,
          searchResult: searchResult,
          clearErrorMessage: true,
        ),
      ),
    );
  }

  /// Clears the active search query and restores the dashboard loaded state.
  void clearSearch() {
    _searchRequestToken++;
    emit(
      state.copyWith(
        status: state.summary != null ? HomeStatus.loaded : HomeStatus.initial,
        searchQuery: '',
        clearSearchResult: true,
        clearErrorMessage: true,
      ),
    );
  }
}
