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
 import '../../domain/entities/user_entity.dart';

class UserModel extends UserEntity {
  final String passwordHash;

  const UserModel({
    required super.id,
    required super.fullName,
    required super.email,
    required super.university,
    required super.department,
    required super.semester,
    super.studentNumber,
    required super.createdAt,
    required this.passwordHash,
  });

  factory UserModel.fromMap(Map<dynamic, dynamic> map) {
    return UserModel(
      id: map['id'] as String,
      fullName: map['fullName'] as String,
      email: map['email'] as String,
      university: map['university'] as String,
      department: map['department'] as String,
      semester: map['semester'] as int,
      studentNumber: map['studentNumber'] as String?,
      createdAt: DateTime.parse(map['createdAt'] as String),
      passwordHash: map['passwordHash'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'fullName': fullName,
      'email': email,
      'university': university,
      'department': department,
      'semester': semester,
      'studentNumber': studentNumber,
      'createdAt': createdAt.toIso8601String(),
      'passwordHash': passwordHash,
    };
  }

  factory UserModel.fromEntity(
    UserEntity entity, {
    required String passwordHash,
  }) {
    return UserModel(
      id: entity.id,
      fullName: entity.fullName,
      email: entity.email,
      university: entity.university,
      department: entity.department,
      semester: entity.semester,
      studentNumber: entity.studentNumber,
      createdAt: entity.createdAt,
      passwordHash: passwordHash,
    );
  }

  UserEntity toEntity() {
    return UserEntity(
      id: id,
      fullName: fullName,
      email: email,
      university: university,
      department: department,
      semester: semester,
      studentNumber: studentNumber,
      createdAt: createdAt,
    );
  }

  UserModel copyWithModel({
    String? fullName,
    String? department,
    int? semester,
    String? passwordHash,
  }) {
    return UserModel(
      id: id,
      fullName: fullName ?? this.fullName,
      email: email,
      university: university,
      department: department ?? this.department,
      semester: semester ?? this.semester,
      studentNumber: studentNumber,
      createdAt: createdAt,
      passwordHash: passwordHash ?? this.passwordHash,
    );
  }
}
