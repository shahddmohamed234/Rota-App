/*
 * ============================================================================
 * FILE: lib/features/home/domain/usecases/search_library_usecase.dart
 * OWNER: Developer 5 (State & Business Logic Lead)
 * PHASE: Phase 1 — Core Services, DTOs, Utils, Shared Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Executes full-text search across all course metadata and verified English
 * lecture note OCR text (`note.ocrText`).
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/error/failures.dart`
 * - `lib/features/home/domain/entities/search_result_entity.dart`
 * - `lib/features/home/domain/repositories/home_repository.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 3 & Rule 4: Searches the full extracted and patched English OCR text
 *   offline in Hive. Tested directly by `test/features/home/full_text_ocr_search_test.dart`.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class SearchLibraryUseCase`:
 *    - `final HomeRepository repository;`
 *    - `const SearchLibraryUseCase(this.repository);`
 *    - `Future<Either<Failure, SearchResultEntity>> call({required String query, String? courseIdFilter}) => repository.searchLibraryFullText(query: query, courseIdFilter: courseIdFilter);`
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `SearchLibraryUseCase` delegating to `HomeRepository.searchLibraryFullText`.
 * ============================================================================
 */
