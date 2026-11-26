/*
 * ============================================================================
 * FILE: lib/features/auth/domain/entities/user_entity.dart
 * OWNER: Developer 4 (Data Models & Domain Contracts Lead)
 * PHASE: Phase 0 — Foundation
 * ============================================================================
 *
 * PURPOSE:
 * Defines the immutable Domain-layer `UserEntity` representing an authenticated
 * university student in ROTA. Serves as the Single Source of Truth for student
 * identity across `auth`, `home`, `courses`, `note_upload`, `objections`, and
 * `profile`.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `package:equatable/equatable.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 1 (.edu Domain Gate): `email` is guaranteed to be a verified `.edu`
 *   or `.edu.tr` address. Plaintext or hashed passwords are NEVER exposed on
 *   `UserEntity` (only stored internally in `UserModel` / Hive).
 * - Rule 4 (Human-in-the-Loop OCR Objections & Demo Account Switcher): `id` is
 *   used across the entire system to check Note Ownership (`note.ownerId == currentUser.id`)
 *   and to prevent self-approval (`objection.submitterId != currentUser.id`).
 * - Rule 5 (Single Source of Truth & Clean Layer Isolation): `UserEntity` lives
 *   exclusively in `features/auth/domain/entities/user_entity.dart` with zero
 *   Flutter/Hive imports and zero Karma points fields.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class UserEntity extends Equatable`:
 *    - `final String id;` (e.g., `'user_student_a'`, `'user_student_b'`, or UUID)
 *    - `final String fullName;`
 *    - `final String email;` (must end with `.edu` or `.edu.tr`)
 *    - `final String university;` (e.g., `'ROTA Technical University'`)
 *    - `final String department;` (e.g., `'Computer Engineering'`)
 *    - `final int semester;` (e.g., `1..8`)
 *    - `final String? studentNumber;`
 *    - `final DateTime createdAt;`
 * 2. Implement `const UserEntity({...})` constructor.
 * 3. Implement `UserEntity copyWith({...})` for profile updates.
 * 4. Implement convenience getter `String get initials` returning 1-2 uppercase
 *    initials from `fullName` for profile avatars.
 * 5. Override `List<Object?> get props => [id, fullName, email, university, department, semester, studentNumber, createdAt];`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Define `UserEntity` extending `Equatable` with all 8 immutable fields.
 * - [ ] Implement `copyWith` and `initials` getter.
 * - [ ] Verify zero Flutter, Hive, or Karma-point references exist in this file.
 * ============================================================================
 */
