/*
 * ============================================================================
 * FILE: test/features/home/full_text_ocr_search_test.dart
 * OWNER: Developer 6 (Feature Screens & QA Lead)
 * PHASE: Phase 4 — QA & Business Rule Tests
 * ============================================================================
 *
 * PURPOSE:
 * Unit/Integration test suite verifying offline full-text search across course
 * metadata and lecture note `ocrText` via `SearchLibraryUseCase` /
 * `HomeLocalDataSource`, including verifying that owner-approved OCR objection
 * patches immediately update full-text search results.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `package:flutter_test/flutter_test.dart`
 * - `lib/features/courses/domain/entities/note_entity.dart`
 * - `lib/features/home/domain/entities/search_result_entity.dart`
 * - `lib/features/home/domain/usecases/search_library_usecase.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 3, Rule 4 & Rule 5: All published English lecture notes are indexed by
 *   their full `ocrText` (`NoteEntity` from `features/courses`), and once a Note
 *   Owner approves an OCR objection patch, searching for the corrected term
 *   returns the note while searching for the old typo returns zero matches.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `void main()` with `group('Full-Text Offline OCR Search Tests', () { ... })`.
 * 2. Test Cases to Implement:
 *    - Test 1 (Deep OCR Body Keyword Match): Searching for a phrase that only
 *      appears deep inside `note.ocrText` (e.g., `'backpropagation gradients'`
 *      or `'dependency inversion principle'`) returns the matching `NoteOcrMatchItem`
 *      with `matchedInOcrBody == true` and a non-empty `matchedSnippetPreview`.
 *    - Test 2 (Case-Insensitive Course & Title Match): Searching `'comp301'`
 *      matches both `CourseEntity` (`COMP301`) and its associated lecture notes.
 *    - Test 3 (Search Reflects Patched OCR Text After Rule 4 Owner Approval):
 *      Given a note whose `ocrText` originally contained typo `'backpropogation'`
 *      and is patched via `TextPatchHelper.applyApprovedPatch` to `'backpropagation'`,
 *      searching `'backpropagation'` finds the note while searching `'backpropogation'`
 *      returns 0 hits.
 *    - Test 4 (Empty or Non-Matching Query): Searching `''` or `'xyznonexistent999'`
 *      returns `SearchResultEntity` with `isEmpty == true` and `totalHits == 0`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement tests for deep `ocrText` keyword matching, snippet extraction, and post-objection-patch search accuracy.
 * ============================================================================
 */
