/*
 * ============================================================================
 * FILE: lib/features/objections/data/models/objection_model.dart
 * OWNER: Developer 4 (Data Models & Domain Contracts Lead)
 * PHASE: Phase 1 — Core Services, DTOs, Utils, Shared Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Data Transfer Object (DTO) extending `ObjectionEntity` with `fromMap` /
 * `toMap` serialization for persisting OCR objection records inside
 * `HiveBoxes.objectionsBox`.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/enums/objection_status.dart`
 * - `lib/features/objections/domain/entities/objection_entity.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Constraint 1 & Rule 4: Serializes `ObjectionStatus`, `noteOwnerId`,
 *   `submitterId`, `erroneousSnippet`, and `proposedCorrection` cleanly to and
 *   from Hive maps.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class ObjectionModel extends ObjectionEntity`:
 *    - Constructor forwarding all 17 fields to `super(...)`.
 *    - `factory ObjectionModel.fromMap(Map<dynamic, dynamic> map)`:
 *      - Parses `ObjectionStatus.fromKey(map['status'] as String)`
 *      - Parses `DateTime.parse(map['createdAt'] as String)` and nullable `reviewedAt`.
 *    - `Map<String, dynamic> toMap()`
 *    - `factory ObjectionModel.fromEntity(ObjectionEntity entity)`
 *    - `ObjectionEntity toEntity()`
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `ObjectionModel` extending `ObjectionEntity` with `fromMap`, `toMap`, `fromEntity`, and `toEntity`.
 * ============================================================================
 */
import '../../../../core/enums/objection_status.dart';
import '../../domain/entities/objection_entity.dart';

class ObjectionModel extends ObjectionEntity {
  const ObjectionModel({
    required super.id,
    required super.noteId,
    required super.noteTitle,
    required super.courseId,
    required super.courseCode,
    required super.noteOwnerId,
    required super.noteOwnerName,
    required super.submitterId,
    required super.submitterName,
    required super.submitterEmail,
    required super.erroneousSnippet,
    required super.proposedCorrection,
    super.explanation,
    super.status = ObjectionStatus.inReview,
    super.ownerReviewComment,
    required super.createdAt,
    super.reviewedAt,
  });

  factory ObjectionModel.fromMap(Map<dynamic, dynamic> map) {
    final reviewedAt = map['reviewedAt'] as String?;

    return ObjectionModel(
      id: map['id'] as String,
      noteId: map['noteId'] as String,
      noteTitle: map['noteTitle'] as String,
      courseId: map['courseId'] as String,
      courseCode: map['courseCode'] as String,
      noteOwnerId: map['noteOwnerId'] as String,
      noteOwnerName: map['noteOwnerName'] as String,
      submitterId: map['submitterId'] as String,
      submitterName: map['submitterName'] as String,
      submitterEmail: map['submitterEmail'] as String,
      erroneousSnippet: map['erroneousSnippet'] as String,
      proposedCorrection: map['proposedCorrection'] as String,
      explanation: map['explanation'] as String?,
      status: ObjectionStatus.fromKey(map['status'] as String),
      ownerReviewComment: map['ownerReviewComment'] as String?,
      createdAt: DateTime.parse(map['createdAt'] as String),
      reviewedAt: reviewedAt == null ? null : DateTime.parse(reviewedAt),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'noteId': noteId,
      'noteTitle': noteTitle,
      'courseId': courseId,
      'courseCode': courseCode,
      'noteOwnerId': noteOwnerId,
      'noteOwnerName': noteOwnerName,
      'submitterId': submitterId,
      'submitterName': submitterName,
      'submitterEmail': submitterEmail,
      'erroneousSnippet': erroneousSnippet,
      'proposedCorrection': proposedCorrection,
      'explanation': explanation,
      'status': status.key,
      'ownerReviewComment': ownerReviewComment,
      'createdAt': createdAt.toIso8601String(),
      'reviewedAt': reviewedAt?.toIso8601String(),
    };
  }

  factory ObjectionModel.fromEntity(ObjectionEntity entity) {
    return ObjectionModel(
      id: entity.id,
      noteId: entity.noteId,
      noteTitle: entity.noteTitle,
      courseId: entity.courseId,
      courseCode: entity.courseCode,
      noteOwnerId: entity.noteOwnerId,
      noteOwnerName: entity.noteOwnerName,
      submitterId: entity.submitterId,
      submitterName: entity.submitterName,
      submitterEmail: entity.submitterEmail,
      erroneousSnippet: entity.erroneousSnippet,
      proposedCorrection: entity.proposedCorrection,
      explanation: entity.explanation,
      status: entity.status,
      ownerReviewComment: entity.ownerReviewComment,
      createdAt: entity.createdAt,
      reviewedAt: entity.reviewedAt,
    );
  }

  ObjectionEntity toEntity() {
    return ObjectionEntity(
      id: id,
      noteId: noteId,
      noteTitle: noteTitle,
      courseId: courseId,
      courseCode: courseCode,
      noteOwnerId: noteOwnerId,
      noteOwnerName: noteOwnerName,
      submitterId: submitterId,
      submitterName: submitterName,
      submitterEmail: submitterEmail,
      erroneousSnippet: erroneousSnippet,
      proposedCorrection: proposedCorrection,
      explanation: explanation,
      status: status,
      ownerReviewComment: ownerReviewComment,
      createdAt: createdAt,
      reviewedAt: reviewedAt,
    );
  }
}
