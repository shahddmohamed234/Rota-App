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
