/*
 * ============================================================================
 * FILE: lib/features/note_upload/domain/entities/ocr_pipeline_result_entity.dart
 * OWNER: Developer 4 (Data Models & Domain Contracts Lead)
 * PHASE: Phase 0 — Foundation
 * ============================================================================
 *
 * PURPOSE:
 * Immutable Domain entity representing the output of the On-Device AI & File
 * Pipeline (`pdfx` page conversion -> Google ML Kit Text Recognition -> Google
 * ML Kit Language Identification).
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `package:equatable/equatable.dart`
 * - `lib/core/enums/language_filter_status.dart`
 * - `lib/features/note_upload/domain/entities/upload_draft_entity.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 2 (Dual File Format & `pdfx` Conversion): Stores `renderedImagePaths`
 *   (either the single handwritten image path or all PNG page paths rendered
 *   from the PDF by `pdfx`) and `totalPagesProcessed`.
 * - Rule 3 (On-Device English Language Filter Gate): Stores `extractedOcrText`,
 *   `detectedLanguageCode`, `languageConfidence`, `languageStatus`
 *   (`LanguageFilterStatus.validEnglish` vs `invalidNonEnglish` /
 *   `insufficientText`), and `verdictReasonMessage`.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class OcrPipelineResultEntity extends Equatable`:
 *    - `final UploadDraftEntity draft;`
 *    - `final List<String> renderedImagePaths;`
 *    - `final int totalPagesProcessed;`
 *    - `final String extractedOcrText;`
 *    - `final String detectedLanguageCode;` (e.g., `'en'`, `'tr'`, `'und'`)
 *    - `final double languageConfidence;` (0.0 to 1.0)
 *    - `final LanguageFilterStatus languageStatus;`
 *    - `final String verdictReasonMessage;`
 * 2. Convenience getters:
 *    - `bool get isEnglishValid => languageStatus == LanguageFilterStatus.validEnglish && detectedLanguageCode == 'en';`
 *    - `bool get isBlockedByLanguageGate => !isEnglishValid;`
 * 3. Implement `const OcrPipelineResultEntity({...})`, `copyWith` (allowing the student to make pre-publish OCR edits in Split-View Review if `isEnglishValid`), and `props`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Define `OcrPipelineResultEntity` extending `Equatable` with all 8 fields.
 * - [ ] Add `isEnglishValid` and `isBlockedByLanguageGate` getters for Rule 3 enforcement.
 * ============================================================================
 */
import 'package:equatable/equatable.dart';

import '../../../../core/enums/language_filter_status.dart';
import 'upload_draft_entity.dart';

class OcrPipelineResultEntity extends Equatable {
  final UploadDraftEntity draft;
  final List<String> renderedImagePaths;
  final int totalPagesProcessed;
  final String extractedOcrText;
  final String detectedLanguageCode;
  final double languageConfidence;
  final LanguageFilterStatus languageStatus;
  final String verdictReasonMessage;

  const OcrPipelineResultEntity({
    required this.draft,
    required this.renderedImagePaths,
    required this.totalPagesProcessed,
    required this.extractedOcrText,
    required this.detectedLanguageCode,
    required this.languageConfidence,
    required this.languageStatus,
    required this.verdictReasonMessage,
  });

  bool get isEnglishValid =>
      languageStatus == LanguageFilterStatus.validEnglish &&
      detectedLanguageCode == 'en';

  bool get isBlockedByLanguageGate => !isEnglishValid;

  OcrPipelineResultEntity copyWith({
    UploadDraftEntity? draft,
    List<String>? renderedImagePaths,
    int? totalPagesProcessed,
    String? extractedOcrText,
    String? detectedLanguageCode,
    double? languageConfidence,
    LanguageFilterStatus? languageStatus,
    String? verdictReasonMessage,
  }) {
    return OcrPipelineResultEntity(
      draft: draft ?? this.draft,
      renderedImagePaths: renderedImagePaths ?? this.renderedImagePaths,
      totalPagesProcessed: totalPagesProcessed ?? this.totalPagesProcessed,
      extractedOcrText: extractedOcrText ?? this.extractedOcrText,
      detectedLanguageCode: detectedLanguageCode ?? this.detectedLanguageCode,
      languageConfidence: languageConfidence ?? this.languageConfidence,
      languageStatus: languageStatus ?? this.languageStatus,
      verdictReasonMessage: verdictReasonMessage ?? this.verdictReasonMessage,
    );
  }

  @override
  List<Object?> get props => [
    draft,
    renderedImagePaths,
    totalPagesProcessed,
    extractedOcrText,
    detectedLanguageCode,
    languageConfidence,
    languageStatus,
    verdictReasonMessage,
  ];
}
