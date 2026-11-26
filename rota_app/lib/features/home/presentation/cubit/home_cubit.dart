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
 * - [ ] Implement `HomeCubit` with `loadDashboard`, `executeFullTextSearch`, and `clearSearch`.
 * ============================================================================
 */
