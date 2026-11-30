/*
 * ============================================================================
 * FILE: lib/features/profile/data/models/local_notification_model.dart
 * OWNER: Developer 4 (Data Models & Domain Contracts Lead)
 * PHASE: Phase 1 — Core Services, DTOs, Utils, Shared Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Data Transfer Object (DTO) extending `LocalNotificationEntity` with `fromMap`
 * and `toMap` serialization for `HiveBoxes.notificationsBox`.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/features/profile/domain/entities/local_notification_entity.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Constraint 1 & Rule 5: Serializes local notification records into Hive maps.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class LocalNotificationModel extends LocalNotificationEntity`:
 *    - Constructor forwarding all 8 fields to `super(...)`.
 *    - `factory LocalNotificationModel.fromMap(Map<dynamic, dynamic> map)`
 *    - `Map<String, dynamic> toMap()`
 *    - `factory LocalNotificationModel.fromEntity(LocalNotificationEntity entity)`
 *    - `LocalNotificationEntity toEntity()`
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `LocalNotificationModel` with `fromMap`, `toMap`, `fromEntity`, and `toEntity`.
 * ============================================================================
 */
import '../../domain/entities/local_notification_entity.dart';

class LocalNotificationModel extends LocalNotificationEntity {
  const LocalNotificationModel({
    required super.id,
    required super.recipientUserId,
    required super.title,
    required super.body,
    super.relatedNoteId,
    super.relatedObjectionId,
    super.isRead = false,
    required super.createdAt,
  });

  factory LocalNotificationModel.fromMap(Map<dynamic, dynamic> map) {
    return LocalNotificationModel(
      id: map['id'] as String,
      recipientUserId: map['recipientUserId'] as String,
      title: map['title'] as String,
      body: map['body'] as String,
      relatedNoteId: map['relatedNoteId'] as String?,
      relatedObjectionId: map['relatedObjectionId'] as String?,
      isRead: map['isRead'] as bool,
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'recipientUserId': recipientUserId,
      'title': title,
      'body': body,
      'relatedNoteId': relatedNoteId,
      'relatedObjectionId': relatedObjectionId,
      'isRead': isRead,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory LocalNotificationModel.fromEntity(LocalNotificationEntity entity) {
    return LocalNotificationModel(
      id: entity.id,
      recipientUserId: entity.recipientUserId,
      title: entity.title,
      body: entity.body,
      relatedNoteId: entity.relatedNoteId,
      relatedObjectionId: entity.relatedObjectionId,
      isRead: entity.isRead,
      createdAt: entity.createdAt,
    );
  }

  LocalNotificationEntity toEntity() {
    return LocalNotificationEntity(
      id: id,
      recipientUserId: recipientUserId,
      title: title,
      body: body,
      relatedNoteId: relatedNoteId,
      relatedObjectionId: relatedObjectionId,
      isRead: isRead,
      createdAt: createdAt,
    );
  }
}
