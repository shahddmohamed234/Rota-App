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
