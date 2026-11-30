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
import '../../../../core/enums/language_filter_status.dart';
import '../../../../core/enums/note_file_type.dart';
import '../../domain/entities/note_entity.dart';

class NoteModel extends NoteEntity {
  const NoteModel({
    required super.id,
    required super.courseId,
    required super.courseCode,
    required super.title,
    required super.weekLabel,
    required super.ownerId,
    required super.ownerName,
    required super.ownerEmail,
    required super.fileType,
    required super.originalFileName,
    required super.originalFilePath,
    required super.renderedImagePaths,
    required super.fileSizeBytes,
    required super.ocrText,
    required super.detectedLanguageCode,
    required super.languageConfidence,
    required super.languageStatus,
    required super.appliedObjectionPatchesCount,
    required super.createdAt,
    required super.updatedAt,
  });

  factory NoteModel.fromMap(Map<dynamic, dynamic> map) {
    return NoteModel(
      id: map['id'] as String,
      courseId: map['courseId'] as String,
      courseCode: map['courseCode'] as String,
      title: map['title'] as String,
      weekLabel: map['weekLabel'] as String,
      ownerId: map['ownerId'] as String,
      ownerName: map['ownerName'] as String,
      ownerEmail: map['ownerEmail'] as String,
      fileType: NoteFileType.fromKey(map['fileType'] as String),
      originalFileName: map['originalFileName'] as String,
      originalFilePath: map['originalFilePath'] as String,
      renderedImagePaths: List<String>.from(
        map['renderedImagePaths'] ?? const <String>[],
      ),
      fileSizeBytes: map['fileSizeBytes'] as int,
      ocrText: map['ocrText'] as String,
      detectedLanguageCode: map['detectedLanguageCode'] as String,
      languageConfidence: (map['languageConfidence'] as num).toDouble(),
      languageStatus: LanguageFilterStatus.fromKey(
        map['languageStatus'] as String,
      ),
      appliedObjectionPatchesCount: map['appliedObjectionPatchesCount'] as int,
      createdAt: DateTime.parse(map['createdAt'] as String),
      updatedAt: DateTime.parse(map['updatedAt'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'courseId': courseId,
      'courseCode': courseCode,
      'title': title,
      'weekLabel': weekLabel,
      'ownerId': ownerId,
      'ownerName': ownerName,
      'ownerEmail': ownerEmail,
      'fileType': fileType.key,
      'originalFileName': originalFileName,
      'originalFilePath': originalFilePath,
      'renderedImagePaths': List<String>.of(renderedImagePaths),
      'fileSizeBytes': fileSizeBytes,
      'ocrText': ocrText,
      'detectedLanguageCode': detectedLanguageCode,
      'languageConfidence': languageConfidence,
      'languageStatus': languageStatus.key,
      'appliedObjectionPatchesCount': appliedObjectionPatchesCount,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory NoteModel.fromEntity(NoteEntity entity) {
    return NoteModel(
      id: entity.id,
      courseId: entity.courseId,
      courseCode: entity.courseCode,
      title: entity.title,
      weekLabel: entity.weekLabel,
      ownerId: entity.ownerId,
      ownerName: entity.ownerName,
      ownerEmail: entity.ownerEmail,
      fileType: entity.fileType,
      originalFileName: entity.originalFileName,
      originalFilePath: entity.originalFilePath,
      renderedImagePaths: entity.renderedImagePaths,
      fileSizeBytes: entity.fileSizeBytes,
      ocrText: entity.ocrText,
      detectedLanguageCode: entity.detectedLanguageCode,
      languageConfidence: entity.languageConfidence,
      languageStatus: entity.languageStatus,
      appliedObjectionPatchesCount: entity.appliedObjectionPatchesCount,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }

  NoteEntity toEntity() {
    return NoteEntity(
      id: id,
      courseId: courseId,
      courseCode: courseCode,
      title: title,
      weekLabel: weekLabel,
      ownerId: ownerId,
      ownerName: ownerName,
      ownerEmail: ownerEmail,
      fileType: fileType,
      originalFileName: originalFileName,
      originalFilePath: originalFilePath,
      renderedImagePaths: renderedImagePaths,
      fileSizeBytes: fileSizeBytes,
      ocrText: ocrText,
      detectedLanguageCode: detectedLanguageCode,
      languageConfidence: languageConfidence,
      languageStatus: languageStatus,
      appliedObjectionPatchesCount: appliedObjectionPatchesCount,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
