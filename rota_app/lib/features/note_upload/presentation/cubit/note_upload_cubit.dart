/*
 * ============================================================================
 * FILE: lib/features/note_upload/presentation/cubit/note_upload_cubit.dart
 * OWNER: Developer 5 (State & Business Logic Lead)
 * PHASE: Phase 2 — Local Data Layer, Cubits, Feature Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Orchestrates the entire Tab 2 (`Upload`) pipeline: loading available courses,
 * picking/validating a Handwritten Image or PDF file (<= 20 MB), running the
 * on-device `pdfx` + ML Kit OCR + English Language ID gate, supporting offline
 * demo simulation samples (English Valid sample vs Non-English Rejected sample),
 * handling Split-View OCR text edits, and publishing verified notes.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `package:flutter_bloc/flutter_bloc.dart`
 * - `lib/features/courses/domain/usecases/get_courses_usecase.dart`
 * - `lib/features/note_upload/domain/repositories/note_upload_repository.dart`
 * - `lib/features/note_upload/domain/usecases/execute_ocr_and_english_filter_usecase.dart`
 * - `lib/features/note_upload/domain/usecases/pick_note_file_usecase.dart`
 * - `lib/features/note_upload/domain/usecases/publish_verified_note_usecase.dart`
 * - `lib/features/note_upload/presentation/cubit/note_upload_state.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 2 (Dual File Format & 20 MB Cap): Calls `PickNoteFileUseCase` and
 *   emits `NoteUploadStepStatus.error` if a file exceeds 20 MB or has an
 *   invalid extension.
 * - Rule 3 (On-Device English Language Filter Gate): Calls
 *   `ExecuteOcrAndEnglishFilterUseCase` and transitions to `englishValid`
 *   (unlocking Split-View Review) or `englishBlocked` (locking user on the
 *   "Not Valid" screen with `resetForAnotherNote()`).
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class NoteUploadCubit extends Cubit<NoteUploadState>`:
 *    - Injected use cases: `GetCoursesUseCase`, `PickNoteFileUseCase`,
 *      `ExecuteOcrAndEnglishFilterUseCase`, `PublishVerifiedNoteUseCase`.
 * 2. Methods to implement:
 *    - `Future<void> initUploadForm() async`: loads `availableCourses` from `getCoursesUseCase()` and pre-selects the first course if none selected.
 *    - `void selectCourse(CourseEntity course)`
 *    - `void updateMetadata({String? title, String? weekLabel})`
 *    - `Future<void> pickFile({required FilePickSource source, required String ownerId, required String ownerName, required String ownerEmail}) async`:
 *      - Calls `pickNoteFileUseCase.pickFromDevice(...)`.
 *      - Emits `NoteUploadStepStatus.fileSelected` with `currentDraft` or `NoteUploadStepStatus.error`.
 *    - `void selectDemoSampleFile({required bool isEnglishSample, required bool isPdfSample, required String ownerId, required String ownerName, required String ownerEmail})`:
 *      - Creates a validated `UploadDraftEntity` (<= 20 MB, `.pdf` or `.jpg`) so evaluators can test both the English Valid flow and the Non-English Blocked flow on emulators without needing physical camera images.
 *    - `Future<void> runOcrAndLanguageGate({String? simulatedOcrText}) async`:
 *      - Emits `NoteUploadStepStatus.processingOcr` with staged progress updates (`0.3` PDF rendering -> `0.7` ML Kit OCR -> `0.95` ML Kit Language ID).
 *      - Calls `executeOcrAndEnglishFilterUseCase(draft: state.currentDraft!, simulatedOcrTextOverride: simulatedOcrText)`.
 *      - If `result.isEnglishValid`, emits `NoteUploadStepStatus.englishValid` with `pipelineResult: result` and `editableOcrText: result.extractedOcrText`.
 *      - If `result.isBlockedByLanguageGate`, emits `NoteUploadStepStatus.englishBlocked` with `pipelineResult: result`.
 *    - `void updateReviewedOcrText(String updatedText) => emit(state.copyWith(editableOcrText: updatedText));`
 *    - `Future<void> publishVerifiedNote() async`:
 *      - Emits `NoteUploadStepStatus.publishing`, calls `publishVerifiedNoteUseCase(pipelineResult: state.pipelineResult!, finalReviewedOcrText: state.editableOcrText)`.
 *      - Emits `NoteUploadStepStatus.publishSuccess` with `publishedNote: note` or `NoteUploadStepStatus.error`.
 *    - `void resetForAnotherNote()`: resets draft, pipeline result, and status back to `NoteUploadStepStatus.initial` (used when user taps `"Upload Another Note"` on the "Not Valid" screen or after publishing).
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [x] Implement `NoteUploadCubit` with file picking, demo sample helper, OCR + Language ID execution, text review editing, publishing, and reset.
 * ============================================================================
 */

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/enums/note_file_type.dart';
import '../../../../core/error/failures.dart';
import '../../../courses/domain/entities/course_entity.dart';
import '../../../courses/domain/entities/note_entity.dart';
import '../../../courses/domain/usecases/get_courses_usecase.dart';
import '../../domain/entities/ocr_pipeline_result_entity.dart';
import '../../domain/entities/upload_draft_entity.dart';
import '../../domain/repositories/note_upload_repository.dart';
import '../../domain/usecases/execute_ocr_and_english_filter_usecase.dart';
import '../../domain/usecases/pick_note_file_usecase.dart';
import '../../domain/usecases/publish_verified_note_usecase.dart';
import 'note_upload_state.dart';

/// Orchestrates the Tab 2 (`Upload`) pipeline: course loading, file picking,
/// PDF rendering + ML Kit OCR + English Language ID gate, and publishing.
class NoteUploadCubit extends Cubit<NoteUploadState> {
  final GetCoursesUseCase getCoursesUseCase;
  final PickNoteFileUseCase pickNoteFileUseCase;
  final ExecuteOcrAndEnglishFilterUseCase executeOcrAndEnglishFilterUseCase;
  final PublishVerifiedNoteUseCase publishVerifiedNoteUseCase;

  /// Creates a [NoteUploadCubit] with its required Domain use cases.
  NoteUploadCubit({
    required this.getCoursesUseCase,
    required this.pickNoteFileUseCase,
    required this.executeOcrAndEnglishFilterUseCase,
    required this.publishVerifiedNoteUseCase,
  }) : super(NoteUploadState.initial());

  /// Loads available courses and pre-selects the first course if none is set.
  Future<void> initUploadForm() async {
    final Either<Failure, List<CourseEntity>> result = await getCoursesUseCase();
    result.fold(
      (Failure failure) => emit(
        state.copyWith(
          status: NoteUploadStepStatus.error,
          errorMessage: failure.message,
        ),
      ),
      (List<CourseEntity> courses) {
        final CourseEntity? defaultCourse = state.selectedCourse ??
            (courses.isNotEmpty ? courses.first : null);
        final UploadDraftEntity? syncedDraft =
            defaultCourse != null && state.currentDraft != null
            ? state.currentDraft!.copyWith(
                courseId: defaultCourse.id,
                courseCode: defaultCourse.code,
              )
            : state.currentDraft;
        final OcrPipelineResultEntity? syncedResult =
            syncedDraft != null && state.pipelineResult != null
            ? state.pipelineResult!.copyWith(draft: syncedDraft)
            : state.pipelineResult;
        emit(
          state.copyWith(
            availableCourses: courses,
            selectedCourse: defaultCourse,
            currentDraft: syncedDraft,
            pipelineResult: syncedResult,
            clearErrorMessage: true,
          ),
        );
      },
    );
  }

  /// Updates the currently selected course and syncs [currentDraft] /
  /// [pipelineResult] so publishing uses the updated course metadata.
  void selectCourse(CourseEntity course) {
    final UploadDraftEntity? syncedDraft = state.currentDraft?.copyWith(
      courseId: course.id,
      courseCode: course.code,
    );
    final OcrPipelineResultEntity? existingResult = state.pipelineResult;
    final OcrPipelineResultEntity? syncedResult = existingResult?.copyWith(
      draft: existingResult.draft.copyWith(
        courseId: course.id,
        courseCode: course.code,
      ),
    );
    emit(
      state.copyWith(
        selectedCourse: course,
        currentDraft: syncedDraft,
        pipelineResult: syncedResult,
        clearErrorMessage: true,
      ),
    );
  }

  /// Updates note title and lecture week metadata and keeps [currentDraft] /
  /// [pipelineResult] in sync if a file is already selected.
  void updateMetadata({String? title, String? weekLabel}) {
    final String nextTitle = title ?? state.noteTitle;
    final String nextWeek = weekLabel ?? state.weekLabel;
    final UploadDraftEntity? syncedDraft = state.currentDraft?.copyWith(
      title: nextTitle.trim(),
      weekLabel: nextWeek.trim(),
    );
    final OcrPipelineResultEntity? existingResult = state.pipelineResult;
    final OcrPipelineResultEntity? syncedResult = existingResult?.copyWith(
      draft: existingResult.draft.copyWith(
        title: nextTitle.trim(),
        weekLabel: nextWeek.trim(),
      ),
    );
    emit(
      state.copyWith(
        noteTitle: nextTitle,
        weekLabel: nextWeek,
        currentDraft: syncedDraft,
        pipelineResult: syncedResult,
        clearErrorMessage: true,
      ),
    );
  }

  /// Picks and validates a handwritten image or PDF from the device.
  Future<void> pickFile({
    required FilePickSource source,
    required String ownerId,
    required String ownerName,
    required String ownerEmail,
  }) async {
    final CourseEntity? course = state.selectedCourse;
    if (course == null) {
      emit(
        state.copyWith(
          status: NoteUploadStepStatus.error,
          errorMessage: 'Please select a course first.',
        ),
      );
      return;
    }

    final Either<Failure, UploadDraftEntity?> result =
        await pickNoteFileUseCase.pickFromDevice(
          source: source,
          courseId: course.id,
          courseCode: course.code,
          title: state.noteTitle,
          weekLabel: state.weekLabel,
          ownerId: ownerId,
          ownerName: ownerName,
          ownerEmail: ownerEmail,
        );

    result.fold(
      (Failure failure) => emit(
        state.copyWith(
          status: NoteUploadStepStatus.error,
          errorMessage: failure.message,
        ),
      ),
      (UploadDraftEntity? draft) {
        if (draft == null) {
          return;
        }
        emit(
          state.copyWith(
            status: NoteUploadStepStatus.fileSelected,
            currentDraft: draft,
            processingStageLabel: '',
            processingProgress: 0.0,
            clearPipelineResult: true,
            editableOcrText: '',
            clearPublishedNote: true,
            clearErrorMessage: true,
          ),
        );
      },
    );
  }

  /// Builds a validated offline demo draft so evaluators can test both
  /// English-valid and non-English-blocked flows without hardware cameras.
  void selectDemoSampleFile({
    required bool isEnglishSample,
    required bool isPdfSample,
    required String ownerId,
    required String ownerName,
    required String ownerEmail,
  }) {
    final CourseEntity? course = state.selectedCourse;
    final String courseId = course?.id ?? 'course_comp305';
    final String courseCode = course?.code ?? 'COMP305';
    final String extension = isPdfSample ? 'pdf' : 'jpg';
    final String languageSuffix = isEnglishSample ? 'en' : 'tr';
    final String fileName = 'demo_${languageSuffix}_note.$extension';
    final String title = state.noteTitle.trim().isNotEmpty
        ? state.noteTitle.trim()
        : (isEnglishSample
            ? 'Lecture 4: Process Synchronization'
            : 'Ders 4: Isletim Sistemleri Notlari');
    final String effectiveWeek = state.weekLabel.trim().isNotEmpty
        ? state.weekLabel.trim()
        : 'Week 4';

    final UploadDraftEntity draft = UploadDraftEntity(
      draftId: 'demo_draft_${DateTime.now().millisecondsSinceEpoch}',
      courseId: courseId,
      courseCode: courseCode,
      title: title,
      weekLabel: effectiveWeek,
      ownerId: ownerId,
      ownerName: ownerName,
      ownerEmail: ownerEmail,
      filePath: '/demo_samples/$fileName',
      fileName: fileName,
      extension: extension,
      fileSizeBytes: 1024 * 512,
      fileType: isPdfSample
          ? NoteFileType.pdfDocument
          : NoteFileType.handwrittenImage,
    );

    emit(
      state.copyWith(
        status: NoteUploadStepStatus.fileSelected,
        noteTitle: title,
        weekLabel: effectiveWeek,
        currentDraft: draft,
        processingStageLabel: '',
        processingProgress: 0.0,
        clearPipelineResult: true,
        editableOcrText: '',
        clearPublishedNote: true,
        clearErrorMessage: true,
      ),
    );
  }

  /// Executes PDF conversion, ML Kit OCR, and the Rule 3 English Language gate.
  Future<void> runOcrAndLanguageGate({String? simulatedOcrText}) async {
    final UploadDraftEntity? rawDraft = state.currentDraft;
    if (rawDraft == null) {
      emit(
        state.copyWith(
          status: NoteUploadStepStatus.error,
          errorMessage: 'Please select an image or PDF file before processing.',
        ),
      );
      return;
    }

    final UploadDraftEntity draft = _syncDraftWithStateMetadata(rawDraft);

    emit(
      state.copyWith(
        status: NoteUploadStepStatus.processingOcr,
        currentDraft: draft,
        processingStageLabel: draft.isPdf
            ? 'Rendering PDF pages via pdfx...'
            : 'Preparing handwritten image...',
        processingProgress: 0.3,
        clearErrorMessage: true,
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 10));

    emit(
      state.copyWith(
        status: NoteUploadStepStatus.processingOcr,
        processingStageLabel: 'Extracting text with Google ML Kit...',
        processingProgress: 0.7,
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 10));

    emit(
      state.copyWith(
        status: NoteUploadStepStatus.processingOcr,
        processingStageLabel: 'Verifying English language...',
        processingProgress: 0.95,
      ),
    );

    final Either<Failure, OcrPipelineResultEntity> result =
        await executeOcrAndEnglishFilterUseCase(
          draft: draft,
          simulatedOcrTextOverride: simulatedOcrText,
        );

    result.fold(
      (Failure failure) => emit(
        state.copyWith(
          status: NoteUploadStepStatus.error,
          processingProgress: 0.0,
          errorMessage: failure.message,
        ),
      ),
      (OcrPipelineResultEntity pipelineResult) {
        if (pipelineResult.isEnglishValid) {
          emit(
            state.copyWith(
              status: NoteUploadStepStatus.englishValid,
              processingProgress: 1.0,
              pipelineResult: pipelineResult,
              editableOcrText: pipelineResult.extractedOcrText,
              clearErrorMessage: true,
            ),
          );
        } else {
          emit(
            state.copyWith(
              status: NoteUploadStepStatus.englishBlocked,
              processingProgress: 1.0,
              pipelineResult: pipelineResult,
              clearErrorMessage: true,
            ),
          );
        }
      },
    );
  }

  /// Stores user edits made to the extracted OCR text in Split-View review.
  void updateReviewedOcrText(String updatedText) {
    emit(state.copyWith(editableOcrText: updatedText));
  }

  /// Publishes an English-verified note to Hive after Split-View review.
  Future<void> publishVerifiedNote() async {
    final OcrPipelineResultEntity? rawPipelineResult = state.pipelineResult;
    if (rawPipelineResult == null) {
      emit(
        state.copyWith(
          status: NoteUploadStepStatus.error,
          errorMessage: 'OCR verification must complete before publishing.',
        ),
      );
      return;
    }

    final UploadDraftEntity syncedDraft = _syncDraftWithStateMetadata(
      state.currentDraft ?? rawPipelineResult.draft,
    );
    final OcrPipelineResultEntity pipelineResult = rawPipelineResult.copyWith(
      draft: syncedDraft,
    );

    emit(
      state.copyWith(
        status: NoteUploadStepStatus.publishing,
        currentDraft: syncedDraft,
        pipelineResult: pipelineResult,
        clearErrorMessage: true,
      ),
    );

    final Either<Failure, NoteEntity> result = await publishVerifiedNoteUseCase(
      pipelineResult: pipelineResult,
      finalReviewedOcrText: state.editableOcrText,
    );

    result.fold(
      (Failure failure) => emit(
        state.copyWith(
          status: NoteUploadStepStatus.error,
          errorMessage: failure.message,
        ),
      ),
      (NoteEntity note) => emit(
        state.copyWith(
          status: NoteUploadStepStatus.publishSuccess,
          publishedNote: note,
          clearErrorMessage: true,
        ),
      ),
    );
  }

  /// Clears the selected draft file and OCR pipeline state while preserving
  /// existing form metadata (`availableCourses`, `selectedCourse`, `noteTitle`,
  /// and `weekLabel`).
  void changeFile() {
    emit(
      state.copyWith(
        status: NoteUploadStepStatus.initial,
        clearCurrentDraft: true,
        processingStageLabel: '',
        processingProgress: 0.0,
        clearPipelineResult: true,
        editableOcrText: '',
        clearPublishedNote: true,
        clearErrorMessage: true,
      ),
    );
  }

  /// Alias for [changeFile] matching `FileDropzonePicker.onClearSelection`.
  void clearFileSelection() => changeFile();

  /// Resets the upload flow back to initial state while preserving loaded courses.
  void resetForAnotherNote() {
    emit(
      state.copyWith(
        status: NoteUploadStepStatus.initial,
        noteTitle: '',
        weekLabel: 'Week 1',
        clearCurrentDraft: true,
        processingStageLabel: '',
        processingProgress: 0.0,
        clearPipelineResult: true,
        editableOcrText: '',
        clearPublishedNote: true,
        clearErrorMessage: true,
      ),
    );
  }

  UploadDraftEntity _syncDraftWithStateMetadata(UploadDraftEntity draft) {
    final CourseEntity? course = state.selectedCourse;
    final String effectiveTitle = state.noteTitle.trim().isNotEmpty
        ? state.noteTitle.trim()
        : draft.title;
    final String effectiveWeek = state.weekLabel.trim().isNotEmpty
        ? state.weekLabel.trim()
        : draft.weekLabel;
    return draft.copyWith(
      courseId: course?.id ?? draft.courseId,
      courseCode: course?.code ?? draft.courseCode,
      title: effectiveTitle,
      weekLabel: effectiveWeek,
    );
  }
}
