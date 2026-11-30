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
import '../../domain/entities/discussion_post_entity.dart';

class DiscussionPostModel extends DiscussionPostEntity {
  const DiscussionPostModel({
    required super.id,
    required super.courseId,
    required super.authorId,
    required super.authorName,
    required super.authorEmail,
    required super.content,
    required super.createdAt,
  });

  factory DiscussionPostModel.fromMap(Map<dynamic, dynamic> map) {
    return DiscussionPostModel(
      id: map['id'] as String,
      courseId: map['courseId'] as String,
      authorId: map['authorId'] as String,
      authorName: map['authorName'] as String,
      authorEmail: map['authorEmail'] as String,
      content: map['content'] as String,
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'courseId': courseId,
      'authorId': authorId,
      'authorName': authorName,
      'authorEmail': authorEmail,
      'content': content,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory DiscussionPostModel.fromEntity(DiscussionPostEntity entity) {
    return DiscussionPostModel(
      id: entity.id,
      courseId: entity.courseId,
      authorId: entity.authorId,
      authorName: entity.authorName,
      authorEmail: entity.authorEmail,
      content: entity.content,
      createdAt: entity.createdAt,
    );
  }

  DiscussionPostEntity toEntity() {
    return DiscussionPostEntity(
      id: id,
      courseId: courseId,
      authorId: authorId,
      authorName: authorName,
      authorEmail: authorEmail,
      content: content,
      createdAt: createdAt,
    );
  }
}
