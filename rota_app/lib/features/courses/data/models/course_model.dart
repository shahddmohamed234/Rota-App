/*
 * ============================================================================
 * FILE: lib/features/courses/data/models/course_model.dart
 * OWNER: Developer 4 (Data Models & Domain Contracts Lead)
 * PHASE: Phase 1 — Core Services, DTOs, Utils, Shared Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Data Transfer Object (DTO) extending `CourseEntity` with `fromMap` / `toMap`
 * serialization for storing course records inside `HiveBoxes.coursesBox`.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/features/courses/domain/entities/course_entity.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Constraint 1 & Rule 5: Maps Hive NoSQL map records cleanly to `CourseEntity`.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class CourseModel extends CourseEntity`:
 *    - Constructor forwarding all 11 fields to `super(...)`.
 *    - `factory CourseModel.fromMap(Map<dynamic, dynamic> map)`
 *    - `Map<String, dynamic> toMap()`
 *    - `factory CourseModel.fromEntity(CourseEntity entity)`
 *    - `CourseEntity toEntity()`
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `CourseModel` with `fromMap`, `toMap`, `fromEntity`, and `toEntity`.
 * ============================================================================
 */
import '../../domain/entities/course_entity.dart';

class CourseModel extends CourseEntity {
  const CourseModel({
    required super.id,
    required super.code,
    required super.title,
    required super.department,
    required super.instructorName,
    required super.semester,
    required super.summaryDescription,
    required super.keyTopics,
    required super.notesCount,
    required super.discussionsCount,
    required super.updatedAt,
  });

  factory CourseModel.fromMap(Map<dynamic, dynamic> map) {
    return CourseModel(
      id: map['id'] as String,
      code: map['code'] as String,
      title: map['title'] as String,
      department: map['department'] as String,
      instructorName: map['instructorName'] as String,
      semester: map['semester'] as int,
      summaryDescription: map['summaryDescription'] as String,
      keyTopics: List<String>.unmodifiable(
        map['keyTopics'] as List,
      ),
      notesCount: map['notesCount'] as int,
      discussionsCount: map['discussionsCount'] as int,
      updatedAt: DateTime.parse(map['updatedAt'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'code': code,
      'title': title,
      'department': department,
      'instructorName': instructorName,
      'semester': semester,
      'summaryDescription': summaryDescription,
      'keyTopics': List<String>.of(keyTopics),
      'notesCount': notesCount,
      'discussionsCount': discussionsCount,
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory CourseModel.fromEntity(CourseEntity entity) {
    return CourseModel(
      id: entity.id,
      code: entity.code,
      title: entity.title,
      department: entity.department,
      instructorName: entity.instructorName,
      semester: entity.semester,
      summaryDescription: entity.summaryDescription,
      keyTopics: entity.keyTopics,
      notesCount: entity.notesCount,
      discussionsCount: entity.discussionsCount,
      updatedAt: entity.updatedAt,
    );
  }

  CourseEntity toEntity() {
    return CourseEntity(
      id: id,
      code: code,
      title: title,
      department: department,
      instructorName: instructorName,
      semester: semester,
      summaryDescription: summaryDescription,
      keyTopics: keyTopics,
      notesCount: notesCount,
      discussionsCount: discussionsCount,
      updatedAt: updatedAt,
    );
  }
}