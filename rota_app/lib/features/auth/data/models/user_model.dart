/*
 * ============================================================================
 * FILE: lib/features/auth/data/models/user_model.dart
 * OWNER: Developer 4 (Data Models & Domain Contracts Lead)
 * PHASE: Phase 1 — Core Services, DTOs, Utils, Shared Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Data Transfer Object (DTO) extending `UserEntity` that adds `passwordHash`
 * (SHA-256 hex digest) and provides `fromMap` / `toMap` serialization for
 * persisting user records inside `HiveBoxes.usersBox`.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/features/auth/domain/entities/user_entity.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 1 (.edu Domain Gate & SHA-256 Password Storage): Stores `passwordHash`
 *   in the Data layer while stripping it when upcast to `UserEntity` via
 *   `toEntity()`.
 * - Rule 5 (Single Source of Truth): Maps cleanly to and from `UserEntity`.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class UserModel extends UserEntity`:
 *    - Additional Data-layer field: `final String passwordHash;` (64-char SHA-256 hex digest).
 *    - Constructor calling `super(...)` with all `UserEntity` fields plus `required this.passwordHash`.
 * 2. Serialization Factory & Methods:
 *    - `factory UserModel.fromMap(Map<dynamic, dynamic> map)`:
 *      - Safely extracts `id`, `fullName`, `email`, `university`, `department`,
 *        `semester` (int), `studentNumber` (String?), `passwordHash` (String),
 *        and `createdAt` (`DateTime.parse(map['createdAt'] as String)`).
 *    - `Map<String, dynamic> toMap()`:
 *      - Serializes all fields including `passwordHash` and `createdAt.toIso8601String()`.
 *    - `factory UserModel.fromEntity(UserEntity entity, {required String passwordHash})`
 *    - `UserEntity toEntity()` -> returns pure `UserEntity` without `passwordHash`.
 *    - `UserModel copyWithModel({...})` allowing updating `fullName`, `department`, `semester`, or `passwordHash`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `UserModel` extending `UserEntity` with `passwordHash`.
 * - [ ] Implement `fromMap`, `toMap`, `fromEntity`, `toEntity`, and `copyWithModel`.
 * ============================================================================
 */
