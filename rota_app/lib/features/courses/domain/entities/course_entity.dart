/*
 * ============================================================================
 * FILE: lib/features/courses/domain/entities/course_entity.dart
 * OWNER: Developer 4 (Data Models & Domain Contracts Lead)
 * PHASE: Phase 0 — Foundation
 * ============================================================================
 *
 * PURPOSE:
 * Immutable Domain entity representing a university course in ROTA's catalog,
 * including its course code, title, department, instructor, syllabus summary,
 * and aggregate note/discussion counts.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `package:equatable/equatable.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 5 (Single Source of Truth & Clean Layer Isolation): Pure Domain entity
 *   with zero Flutter or Hive dependencies, reused across `courses`, `home`,
 *   and `note_upload` course selectors.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class CourseEntity extends Equatable`:
 *    - `final String id;` (e.g., `'course_comp301'`)
 *    - `final String code;` (e.g., `'COMP301'`)
 *    - `final String title;` (e.g., `'Clean Architecture & Mobile Systems'`)
 *    - `final String department;` (e.g., `'Computer Engineering'`)
 *    - `final String instructorName;` (e.g., `'Prof. Dr. Alan Turing'`)
 *    - `final int semester;` (e.g., `5`)
 *    - `final String summaryDescription;`
 *    - `final List<String> keyTopics;`
 *    - `final int notesCount;`
 *    - `final int discussionsCount;`
 *    - `final DateTime updatedAt;`
 * 2. Implement `const CourseEntity({...})`, `CourseEntity copyWith({...})`, and `props`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Define `CourseEntity` extending `Equatable` with all 11 fields.
 * - [ ] Implement `copyWith` and `props`.
 * ============================================================================
 */
