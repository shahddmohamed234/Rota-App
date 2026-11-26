/*
 * ============================================================================
 * FILE: lib/features/home/presentation/cubit/home_state.dart
 * OWNER: Developer 5 (State & Business Logic Lead)
 * PHASE: Phase 2 — Local Data Layer, Cubits, Feature Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Immutable `Equatable` state for `HomeCubit` managing the Home Dashboard
 * summary (`DashboardSummaryEntity`), global full-text OCR search query, and
 * `SearchResultEntity`.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `package:equatable/equatable.dart`
 * - `lib/features/home/domain/entities/dashboard_summary_entity.dart`
 * - `lib/features/home/domain/entities/search_result_entity.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Constraint 2 (Cubit Only + Equatable): Pure state class with no BLoC events.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Define `enum HomeStatus { initial, loading, loaded, searching, searchLoaded, error }`.
 * 2. Create `class HomeState extends Equatable`:
 *    - `final HomeStatus status;`
 *    - `final DashboardSummaryEntity? summary;`
 *    - `final String searchQuery;`
 *    - `final SearchResultEntity? searchResult;`
 *    - `final String? errorMessage;`
 * 3. Implement `const HomeState({...})`, `factory HomeState.initial()`, `copyWith`, and `props`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Define `HomeStatus` and `HomeState` extending `Equatable`.
 * ============================================================================
 */
