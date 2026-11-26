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
