/*
 * ============================================================================
 * FILE: lib/features/note_upload/domain/entities/upload_draft_entity.dart
 * OWNER: Developer 4 (Data Models & Domain Contracts Lead)
 * PHASE: Phase 0 — Foundation
 * ============================================================================
 *
 * PURPOSE:
 * Immutable Domain entity representing a student's in-progress lecture note
 * upload draft before and during the `pdfx` -> ML Kit OCR -> ML Kit Language
 * ID pipeline.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `package:equatable/equatable.dart`
 * - `lib/core/enums/note_file_type.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 2 (Dual File Format & 20 MB Cap): Holds validated file metadata
 *   (`filePath`, `fileName`, `extension`, `fileSizeBytes <= 20 MB`,
 *   `fileType` of `handwrittenImage` or `pdfDocument`) and course metadata
 *   (`courseId`, `courseCode`, `title`, `weekLabel`).
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class UploadDraftEntity extends Equatable`:
 *    - `final String draftId;`
 *    - `final String courseId;`
 *    - `final String courseCode;`
 *    - `final String title;`
 *    - `final String weekLabel;`
 *    - `final String ownerId;`
 *    - `final String ownerName;`
 *    - `final String ownerEmail;`
 *    - `final String filePath;`
 *    - `final String fileName;`
 *    - `final String extension;`
 *    - `final int fileSizeBytes;`
 *    - `final NoteFileType fileType;`
 * 2. Convenience getters:
 *    - `double get fileSizeMB => fileSizeBytes / (1024 * 1024);`
 *    - `bool get isPdf => fileType == NoteFileType.pdfDocument;`
 * 3. Implement `const UploadDraftEntity({...})`, `copyWith`, and `props`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Define `UploadDraftEntity` extending `Equatable` with all 13 fields.
 * - [ ] Add `fileSizeMB` and `isPdf` convenience getters.
 * ============================================================================
 */
import 'package:equatable/equatable.dart';

import '../../../../core/enums/note_file_type.dart';

class UploadDraftEntity extends Equatable {
  final String draftId;
  final String courseId;
  final String courseCode;
  final String title;
  final String weekLabel;
  final String ownerId;
  final String ownerName;
  final String ownerEmail;
  final String filePath;
  final String fileName;
  final String extension;
  final int fileSizeBytes;
  final NoteFileType fileType;

  const UploadDraftEntity({
    required this.draftId,
    required this.courseId,
    required this.courseCode,
    required this.title,
    required this.weekLabel,
    required this.ownerId,
    required this.ownerName,
    required this.ownerEmail,
    required this.filePath,
    required this.fileName,
    required this.extension,
    required this.fileSizeBytes,
    required this.fileType,
  });

  double get fileSizeMB => fileSizeBytes / (1024 * 1024);

  bool get isPdf => fileType == NoteFileType.pdfDocument;

  UploadDraftEntity copyWith({
    String? draftId,
    String? courseId,
    String? courseCode,
    String? title,
    String? weekLabel,
    String? ownerId,
    String? ownerName,
    String? ownerEmail,
    String? filePath,
    String? fileName,
    String? extension,
    int? fileSizeBytes,
    NoteFileType? fileType,
  }) {
    return UploadDraftEntity(
      draftId: draftId ?? this.draftId,
      courseId: courseId ?? this.courseId,
      courseCode: courseCode ?? this.courseCode,
      title: title ?? this.title,
      weekLabel: weekLabel ?? this.weekLabel,
      ownerId: ownerId ?? this.ownerId,
      ownerName: ownerName ?? this.ownerName,
      ownerEmail: ownerEmail ?? this.ownerEmail,
      filePath: filePath ?? this.filePath,
      fileName: fileName ?? this.fileName,
      extension: extension ?? this.extension,
      fileSizeBytes: fileSizeBytes ?? this.fileSizeBytes,
      fileType: fileType ?? this.fileType,
    );
  }

  @override
  List<Object?> get props => [
    draftId,
    courseId,
    courseCode,
    title,
    weekLabel,
    ownerId,
    ownerName,
    ownerEmail,
    filePath,
    fileName,
    extension,
    fileSizeBytes,
    fileType,
  ];
}
