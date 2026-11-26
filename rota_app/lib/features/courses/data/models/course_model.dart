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
