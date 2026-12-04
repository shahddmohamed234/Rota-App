/*
 * ============================================================================
 * FILE: lib/features/home/domain/entities/search_result_entity.dart
 * OWNER: Developer 4 (Data Models & Domain Contracts Lead)
 * PHASE: Phase 0 — Foundation
 * ============================================================================
 *
 * PURPOSE:
 * Immutable Domain entity representing the output of a full-text offline
 * library search across course codes, note titles, and extracted English OCR
 * text (`note.ocrText`), including matched text snippets for UI highlighting.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `package:equatable/equatable.dart`
 * - `lib/features/courses/domain/entities/course_entity.dart`
 * - `lib/features/courses/domain/entities/note_entity.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 3 & Rule 4: Searches over the latest English-verified `note.ocrText`
 *   (including any owner-approved OCR objection patches).
 * - Rule 5 (Single Source of Truth): Embeds the canonical `NoteEntity` and
 *   `CourseEntity` from `features/courses`.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Define `class NoteOcrMatchItem extends Equatable`:
 *    - `final NoteEntity note;`
 *    - `final String matchedSnippetPreview;` (context window around the matched keyword inside `note.ocrText`)
 *    - `final bool matchedInOcrBody;`
 *    - `final bool matchedInTitleOrCourse;`
 * 2. Define `class SearchResultEntity extends Equatable`:
 *    - `final String query;`
 *    - `final List<CourseEntity> matchedCourses;`
 *    - `final List<NoteOcrMatchItem> matchedNotes;`
 *    - `bool get isEmpty => matchedCourses.isEmpty && matchedNotes.isEmpty;`
 *    - `int get totalHits => matchedCourses.length + matchedNotes.length;`
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Define `NoteOcrMatchItem` and `SearchResultEntity` extending `Equatable`.
 * ============================================================================
 */
import 'package:equatable/equatable.dart';

import '../../../courses/domain/entities/course_entity.dart';
import '../../../courses/domain/entities/note_entity.dart';

class NoteOcrMatchItem extends Equatable {
  final NoteEntity note;
  final String matchedSnippetPreview;
  final bool matchedInOcrBody;
  final bool matchedInTitleOrCourse;

  const NoteOcrMatchItem({
    required this.note,
    required this.matchedSnippetPreview,
    required this.matchedInOcrBody,
    required this.matchedInTitleOrCourse,
  });

  @override
  List<Object?> get props => [
    note,
    matchedSnippetPreview,
    matchedInOcrBody,
    matchedInTitleOrCourse,
  ];
}

class SearchResultEntity extends Equatable {
  final String query;
  final List<CourseEntity> matchedCourses;
  final List<NoteOcrMatchItem> matchedNotes;

  const SearchResultEntity({
    required this.query,
    required this.matchedCourses,
    required this.matchedNotes,
  });

  bool get isEmpty => matchedCourses.isEmpty && matchedNotes.isEmpty;

  int get totalHits => matchedCourses.length + matchedNotes.length;

  @override
  List<Object?> get props => [query, matchedCourses, matchedNotes];
}
