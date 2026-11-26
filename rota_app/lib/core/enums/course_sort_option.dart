/*
 * ============================================================================
 * FILE: lib/core/enums/course_sort_option.dart
 * OWNER: Developer 1 (Team Lead & Core Architecture)
 * PHASE: Phase 0 — Foundation
 * ============================================================================
 *
 * PURPOSE:
 * Defines the sorting options available when browsing the Courses Catalog or
 * filtering lecture notes within a specific course.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - None (Pure Dart enum)
 *
 * BUSINESS RULES ENFORCED:
 * - Supports clean domain-level filtering and sorting of local Hive courses and
 *   lecture notes without any UI/Data coupling (Rule 5).
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Define `enum CourseSortOption`:
 *    - `codeAscending` — Sort alphabetically by course code (e.g., COMP101 -> COMP204).
 *    - `titleAscending` — Sort alphabetically by course title.
 *    - `mostNotes` — Sort descending by total verified English notes count.
 *    - `recentlyUpdated` — Sort descending by most recent note upload timestamp.
 * 2. Add an enhanced enum property `final String displayLabel;` on `CourseSortOption`:
 *    - `codeAscending('Course Code (A–Z)')`
 *    - `titleAscending('Course Name (A–Z)')`
 *    - `mostNotes('Most Notes')`
 *    - `recentlyUpdated('Recently Updated')`
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Create enhanced `enum CourseSortOption` with `displayLabel` getter.
 * ============================================================================
 */
