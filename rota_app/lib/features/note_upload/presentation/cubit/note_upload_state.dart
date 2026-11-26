/*
 * ============================================================================
 * FILE: lib/features/note_upload/presentation/cubit/note_upload_state.dart
 * OWNER: Developer 5 (State & Business Logic Lead)
 * PHASE: Phase 2 — Local Data Layer, Cubits, Feature Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Immutable `Equatable` state for `NoteUploadCubit` tracking the multi-step
 * lecture note upload wizard: course selection, file picking (with 20 MB &
 * format validation), `pdfx` + ML Kit OCR processing progress, English Language
 * Filter verdict (`validEnglish` vs `invalidNonEnglish`), Split-View OCR review,
 * and final publication (`NoteEntity`).
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `package:equatable/equatable.dart`
 * - `lib/features/courses/domain/entities/course_entity.dart`
 * - `lib/features/courses/domain/entities/note_entity.dart`
 * - `lib/features/note_upload/domain/entities/ocr_pipeline_result_entity.dart`
 * - `lib/features/note_upload/domain/entities/upload_draft_entity.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Constraint 2 (Cubit Only + Equatable): Value-comparable state transitions
 *   driving `UploadNotePage` -> `OcrProcessingPage` -> `EnglishFilterResultPage` ->
 *   `OcrSplitReviewPage` -> `UploadSuccessPage`.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Define `enum NoteUploadStepStatus { initial, fileSelected, processingOcr, englishValid, englishBlocked, publishing, publishSuccess, error }`.
 * 2. Create `class NoteUploadState extends Equatable`:
 *    - `final NoteUploadStepStatus status;`
 *    - `final List<CourseEntity> availableCourses;`
 *    - `final CourseEntity? selectedCourse;`
 *    - `final String noteTitle;`
 *    - `final String weekLabel;`
 *    - `final UploadDraftEntity? currentDraft;`
 *    - `final String processingStageLabel;` (e.g., `'Rendering PDF pages via pdfx...'`, `'Extracting text with Google ML Kit...'`, `'Verifying English language...'`)
 *    - `final double processingProgress;` (0.0 to 1.0)
 *    - `final OcrPipelineResultEntity? pipelineResult;`
 *    - `final String editableOcrText;`
 *    - `final NoteEntity? publishedNote;`
 *    - `final String? errorMessage;`
 * 3. Implement `const NoteUploadState({...})`, `factory NoteUploadState.initial()`, `copyWith`, and `props`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Define `NoteUploadStepStatus` and `NoteUploadState` extending `Equatable`.
 * ============================================================================
 */
