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
 * - [x] Define `NoteUploadStepStatus` and `NoteUploadState` extending `Equatable`.
 * ============================================================================
 */

import 'package:equatable/equatable.dart';

import '../../../courses/domain/entities/course_entity.dart';
import '../../../courses/domain/entities/note_entity.dart';
import '../../domain/entities/ocr_pipeline_result_entity.dart';
import '../../domain/entities/upload_draft_entity.dart';

/// Multi-step workflow stages for uploading, filtering, and publishing notes.
enum NoteUploadStepStatus {
  initial,
  fileSelected,
  processingOcr,
  englishValid,
  englishBlocked,
  publishing,
  publishSuccess,
  error,
}

/// Immutable state managed by [NoteUploadCubit].
class NoteUploadState extends Equatable {
  final NoteUploadStepStatus status;
  final List<CourseEntity> availableCourses;
  final CourseEntity? selectedCourse;
  final String noteTitle;
  final String weekLabel;
  final UploadDraftEntity? currentDraft;
  final String processingStageLabel;
  final double processingProgress;
  final OcrPipelineResultEntity? pipelineResult;
  final String editableOcrText;
  final NoteEntity? publishedNote;
  final String? errorMessage;

  /// Creates a [NoteUploadState].
  const NoteUploadState({
    this.status = NoteUploadStepStatus.initial,
    this.availableCourses = const <CourseEntity>[],
    this.selectedCourse,
    this.noteTitle = '',
    this.weekLabel = 'Week 1',
    this.currentDraft,
    this.processingStageLabel = '',
    this.processingProgress = 0.0,
    this.pipelineResult,
    this.editableOcrText = '',
    this.publishedNote,
    this.errorMessage,
  });

  /// Creates the initial idle [NoteUploadState].
  factory NoteUploadState.initial() => const NoteUploadState();

  /// Returns a copy of this state with the given fields updated.
  NoteUploadState copyWith({
    NoteUploadStepStatus? status,
    List<CourseEntity>? availableCourses,
    CourseEntity? selectedCourse,
    bool clearSelectedCourse = false,
    String? noteTitle,
    String? weekLabel,
    UploadDraftEntity? currentDraft,
    bool clearCurrentDraft = false,
    String? processingStageLabel,
    double? processingProgress,
    OcrPipelineResultEntity? pipelineResult,
    bool clearPipelineResult = false,
    String? editableOcrText,
    NoteEntity? publishedNote,
    bool clearPublishedNote = false,
    String? errorMessage,
    bool clearErrorMessage = false,
  }) {
    return NoteUploadState(
      status: status ?? this.status,
      availableCourses: availableCourses ?? this.availableCourses,
      selectedCourse: clearSelectedCourse
          ? null
          : (selectedCourse ?? this.selectedCourse),
      noteTitle: noteTitle ?? this.noteTitle,
      weekLabel: weekLabel ?? this.weekLabel,
      currentDraft: clearCurrentDraft
          ? null
          : (currentDraft ?? this.currentDraft),
      processingStageLabel: processingStageLabel ?? this.processingStageLabel,
      processingProgress: processingProgress ?? this.processingProgress,
      pipelineResult: clearPipelineResult
          ? null
          : (pipelineResult ?? this.pipelineResult),
      editableOcrText: editableOcrText ?? this.editableOcrText,
      publishedNote: clearPublishedNote
          ? null
          : (publishedNote ?? this.publishedNote),
      errorMessage: clearErrorMessage
          ? null
          : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => <Object?>[
    status,
    availableCourses,
    selectedCourse,
    noteTitle,
    weekLabel,
    currentDraft,
    processingStageLabel,
    processingProgress,
    pipelineResult,
    editableOcrText,
    publishedNote,
    errorMessage,
  ];
}
