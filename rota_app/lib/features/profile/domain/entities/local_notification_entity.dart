/*
 * ============================================================================
 * FILE: lib/features/profile/domain/entities/local_notification_entity.dart
 * OWNER: Developer 4 (Data Models & Domain Contracts Lead)
 * PHASE: Phase 0 — Foundation
 * ============================================================================
 *
 * PURPOSE:
 * Immutable Domain entity representing an offline local notification generated
 * when a peer submits an OCR objection on the student's lecture note or when a
 * Note Owner approves/rejects an objection submitted by the student.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `package:equatable/equatable.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Constraint 1 & Rule 4: Provides 100% local in-app notification tracking
 *   for Human-in-the-Loop OCR Objection events without any push/cloud server.
 * - Rule 5 (Clean Layer Isolation): Pure Domain entity with zero Flutter or
 *   Hive dependencies.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class LocalNotificationEntity extends Equatable`:
 *    - `final String id;`
 *    - `final String recipientUserId;` (links to `UserEntity.id`)
 *    - `final String title;`
 *    - `final String body;`
 *    - `final String? relatedNoteId;`
 *    - `final String? relatedObjectionId;`
 *    - `final bool isRead;`
 *    - `final DateTime createdAt;`
 * 2. Implement `const LocalNotificationEntity({...})`, `copyWith`, and `props`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Define `LocalNotificationEntity` extending `Equatable` with all 8 fields.
 * ============================================================================
 */
import 'package:equatable/equatable.dart';

class LocalNotificationEntity extends Equatable {
  final String id;
  final String recipientUserId;
  final String title;
  final String body;
  final String? relatedNoteId;
  final String? relatedObjectionId;
  final bool isRead;
  final DateTime createdAt;

  const LocalNotificationEntity({
    required this.id,
    required this.recipientUserId,
    required this.title,
    required this.body,
    this.relatedNoteId,
    this.relatedObjectionId,
    this.isRead = false,
    required this.createdAt,
  });

  LocalNotificationEntity copyWith({
    String? id,
    String? recipientUserId,
    String? title,
    String? body,
    String? relatedNoteId,
    String? relatedObjectionId,
    bool clearRelatedNoteId = false,
    bool clearRelatedObjectionId = false,
    bool? isRead,
    DateTime? createdAt,
  }) {
    return LocalNotificationEntity(
      id: id ?? this.id,
      recipientUserId: recipientUserId ?? this.recipientUserId,
      title: title ?? this.title,
      body: body ?? this.body,
      relatedNoteId: clearRelatedNoteId
          ? null
          : relatedNoteId ?? this.relatedNoteId,
      relatedObjectionId: clearRelatedObjectionId
          ? null
          : relatedObjectionId ?? this.relatedObjectionId,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    recipientUserId,
    title,
    body,
    relatedNoteId,
    relatedObjectionId,
    isRead,
    createdAt,
  ];
}
