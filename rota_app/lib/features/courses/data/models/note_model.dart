/*
 * ============================================================================
 * FILE: lib/features/courses/data/models/note_model.dart
 * OWNER: Developer 4 (Data Models & Domain Contracts Lead)
 * PHASE: Phase 1 — Core Services, DTOs, Utils, Shared Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Data Transfer Object (DTO) extending `NoteEntity` with `fromMap` / `toMap`
 * serialization for persisting published English lecture notes and patched OCR
 * text inside `HiveBoxes.notesBox`.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/enums/language_filter_status.dart`
 * - `lib/core/enums/note_file_type.dart`
 * - `lib/features/courses/domain/entities/note_entity.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rules 2, 3, 4, 5: Serializes `NoteFileType`, `fileSizeBytes`, `ocrText`,
 *   `LanguageFilterStatus`, `ownerId`, and `appliedObjectionPatchesCount`
 *   cleanly between Hive and the single-source-of-truth `NoteEntity`.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class NoteModel extends NoteEntity`:
 *    - Constructor forwarding all 20 fields to `super(...)`.
 *    - `factory NoteModel.fromMap(Map<dynamic, dynamic> map)`:
 *      - Uses `NoteFileType.fromKey(map['fileType'] as String)`
 *      - Uses `LanguageFilterStatus.fromKey(map['languageStatus'] as String)`
 *      - Parses `List<String>.from(map['renderedImagePaths'] ?? const <String>[])`
 *      - Parses `DateTime.parse(map['createdAt'] as String)` and `DateTime.parse(map['updatedAt'] as String)`.
 *    - `Map<String, dynamic> toMap()`
 *    - `factory NoteModel.fromEntity(NoteEntity entity)`
 *    - `NoteEntity toEntity()`
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `NoteModel` extending `NoteEntity` with full Hive map serialization.
 * ============================================================================
 */
