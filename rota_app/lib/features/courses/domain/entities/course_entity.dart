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
import 'package:equatable/equatable.dart';

class CourseEntity extends Equatable {
  final String id;
  final String code;
  final String title;
  final String department;
  final String instructorName;
  final int semester;
  final String summaryDescription;
  final List<String> keyTopics;
  final int notesCount;
  final int discussionsCount;
  final DateTime updatedAt;

  const CourseEntity({
    required this.id,
    required this.code,
    required this.title,
    required this.department,
    required this.instructorName,
    required this.semester,
    required this.summaryDescription,
    required this.keyTopics,
    required this.notesCount,
    required this.discussionsCount,
    required this.updatedAt,
  });

  CourseEntity copyWith({
    String? id,
    String? code,
    String? title,
    String? department,
    String? instructorName,
    int? semester,
    String? summaryDescription,
    List<String>? keyTopics,
    int? notesCount,
    int? discussionsCount,
    DateTime? updatedAt,
  }) {
    return CourseEntity(
      id: id ?? this.id,
      code: code ?? this.code,
      title: title ?? this.title,
      department: department ?? this.department,
      instructorName: instructorName ?? this.instructorName,
      semester: semester ?? this.semester,
      summaryDescription:
          summaryDescription ?? this.summaryDescription,
      keyTopics: keyTopics ?? this.keyTopics,
      notesCount: notesCount ?? this.notesCount,
      discussionsCount:
          discussionsCount ?? this.discussionsCount,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        code,
        title,
        department,
        instructorName,
        semester,
        summaryDescription,
        keyTopics,
        notesCount,
        discussionsCount,
        updatedAt,
      ];
}