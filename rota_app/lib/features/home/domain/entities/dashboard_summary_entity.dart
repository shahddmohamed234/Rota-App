/*
 * ============================================================================
 * FILE: lib/features/home/domain/entities/dashboard_summary_entity.dart
 * OWNER: Developer 4 (Data Models & Domain Contracts Lead)
 * PHASE: Phase 0 — Foundation
 * ============================================================================
 *
 * PURPOSE:
 * Immutable Domain entity aggregating all dashboard cards for `HomeDashboardPage`:
 * featured courses (`List<CourseEntity>`), recently uploaded/updated verified
 * English lecture notes (`List<NoteEntity>`), pending OCR objections count on
 * the current user's notes, and student library counters.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `package:equatable/equatable.dart`
 * - `lib/features/courses/domain/entities/course_entity.dart`
 * - `lib/features/courses/domain/entities/note_entity.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 5 (Single Source of Truth & Clean Layer Isolation): Reuses
 *   `CourseEntity` and `NoteEntity` directly from `features/courses/domain/entities/`
 *   without duplicating note or course structures. Contains zero Karma points.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class DashboardSummaryEntity extends Equatable`:
 *    - `final List<CourseEntity> featuredCourses;`
 *    - `final List<NoteEntity> recentNotes;`
 *    - `final int totalVerifiedNotesCount;`
 *    - `final int myUploadedNotesCount;`
 *    - `final int mySavedNotesCount;`
 *    - `final int pendingObjectionsOnMyNotesCount;` (Rule 4 notification badge for Note Owner)
 * 2. Implement `const DashboardSummaryEntity({...})`, `copyWith`, and `props`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Define `DashboardSummaryEntity` extending `Equatable` reusing `CourseEntity` and `NoteEntity`.
 * ============================================================================
 */
import 'package:equatable/equatable.dart';

import '../../../courses/domain/entities/course_entity.dart';
import '../../../courses/domain/entities/note_entity.dart';

class DashboardSummaryEntity extends Equatable {
  final List<CourseEntity> featuredCourses;
  final List<NoteEntity> recentNotes;
  final int totalVerifiedNotesCount;
  final int myUploadedNotesCount;
  final int mySavedNotesCount;
  final int pendingObjectionsOnMyNotesCount;

  const DashboardSummaryEntity({
    required this.featuredCourses,
    required this.recentNotes,
    required this.totalVerifiedNotesCount,
    required this.myUploadedNotesCount,
    required this.mySavedNotesCount,
    required this.pendingObjectionsOnMyNotesCount,
  });

  DashboardSummaryEntity copyWith({
    List<CourseEntity>? featuredCourses,
    List<NoteEntity>? recentNotes,
    int? totalVerifiedNotesCount,
    int? myUploadedNotesCount,
    int? mySavedNotesCount,
    int? pendingObjectionsOnMyNotesCount,
  }) {
    return DashboardSummaryEntity(
      featuredCourses: featuredCourses ?? this.featuredCourses,
      recentNotes: recentNotes ?? this.recentNotes,
      totalVerifiedNotesCount:
          totalVerifiedNotesCount ?? this.totalVerifiedNotesCount,
      myUploadedNotesCount: myUploadedNotesCount ?? this.myUploadedNotesCount,
      mySavedNotesCount: mySavedNotesCount ?? this.mySavedNotesCount,
      pendingObjectionsOnMyNotesCount:
          pendingObjectionsOnMyNotesCount ??
          this.pendingObjectionsOnMyNotesCount,
    );
  }

  @override
  List<Object?> get props => [
    featuredCourses,
    recentNotes,
    totalVerifiedNotesCount,
    myUploadedNotesCount,
    mySavedNotesCount,
    pendingObjectionsOnMyNotesCount,
  ];
}
