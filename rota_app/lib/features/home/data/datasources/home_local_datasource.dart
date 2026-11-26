/*
 * ============================================================================
 * FILE: lib/features/home/data/datasources/home_local_datasource.dart
 * OWNER: Developer 3 (Local Persistence & On-Device ML/OCR Lead)
 * PHASE: Phase 2 — Local Data Layer, Cubits, Feature Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Aggregates dashboard metrics and performs fast offline full-text search
 * across `HiveBoxes.coursesBox`, `HiveBoxes.notesBox`, `HiveBoxes.savedNotesBox`,
 * and `HiveBoxes.objectionsBox`.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/enums/objection_status.dart`
 * - `lib/core/error/exceptions.dart`
 * - `lib/core/services/hive_init_service.dart`
 * - `lib/features/courses/data/models/course_model.dart`
 * - `lib/features/courses/data/models/note_model.dart`
 * - `lib/features/home/domain/entities/dashboard_summary_entity.dart`
 * - `lib/features/home/domain/entities/search_result_entity.dart`
 * - `lib/features/objections/data/models/objection_model.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 3 & Rule 4: Full-text OCR search queries `note.ocrText` (case-insensitive)
 *   across all published English lecture notes in `notesBox`. When an objection
 *   is approved by the Note Owner and patched in `notesBox`, `searchLibraryFullText`
 *   immediately finds the newly patched text and no longer matches the replaced
 *   erroneous typo.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Declare `abstract class HomeLocalDataSource` and `class HomeLocalDataSourceImpl implements HomeLocalDataSource`:
 *    - Injected dependency: `final HiveInitService hiveService;`.
 * 2. Method `Future<DashboardSummaryEntity> getDashboardSummary({required String currentUserId})`:
 *    - Reads all courses from `coursesBox` and notes from `notesBox` (sorted descending by `updatedAt`).
 *    - Counts `myUploadedNotesCount` (`note.ownerId == currentUserId`).
 *    - Reads `mySavedNotesCount` from `savedNotesBox.get(currentUserId)`.
 *    - Counts `pendingObjectionsOnMyNotesCount` from `objectionsBox` where `obj.noteOwnerId == currentUserId && obj.status == ObjectionStatus.inReview`.
 *    - Returns `DashboardSummaryEntity`.
 * 3. Method `Future<SearchResultEntity> searchLibraryFullText({required String query, String? courseIdFilter})`:
 *    - Normalizes `final String normalizedQuery = query.trim().toLowerCase();`.
 *    - If empty, returns empty `SearchResultEntity(query: query, matchedCourses: const [], matchedNotes: const [])`.
 *    - Matches courses where `code`, `title`, or `department` contains `normalizedQuery`.
 *    - Matches notes (filtered by `courseIdFilter` if provided) where `title`, `courseCode`, `weekLabel`, or `ocrText` contains `normalizedQuery`.
 *    - Extracts a ~90-character surrounding context snippet (`matchedSnippetPreview`) around the first occurrence of `normalizedQuery` in `note.ocrText`.
 *    - Returns `SearchResultEntity`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `getDashboardSummary` aggregating courses, recent notes, and pending owner objection counts.
 * - [ ] Implement `searchLibraryFullText` scanning `note.ocrText` with context snippet extraction.
 * ============================================================================
 */
