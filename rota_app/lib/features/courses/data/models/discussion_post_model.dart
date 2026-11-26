/*
 * ============================================================================
 * FILE: lib/features/courses/data/models/discussion_post_model.dart
 * OWNER: Developer 4 (Data Models & Domain Contracts Lead)
 * PHASE: Phase 1 — Core Services, DTOs, Utils, Shared Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Data Transfer Object (DTO) extending `DiscussionPostEntity` with `fromMap` /
 * `toMap` serialization for `HiveBoxes.discussionsBox`.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/features/courses/domain/entities/discussion_post_entity.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Constraint 1 & Rule 5: Serializes course discussion messages locally in Hive.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class DiscussionPostModel extends DiscussionPostEntity`:
 *    - Constructor forwarding all 7 fields to `super(...)`.
 *    - `factory DiscussionPostModel.fromMap(Map<dynamic, dynamic> map)`
 *    - `Map<String, dynamic> toMap()`
 *    - `factory DiscussionPostModel.fromEntity(DiscussionPostEntity entity)`
 *    - `DiscussionPostEntity toEntity()`
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `DiscussionPostModel` with `fromMap`, `toMap`, `fromEntity`, and `toEntity`.
 * ============================================================================
 */
