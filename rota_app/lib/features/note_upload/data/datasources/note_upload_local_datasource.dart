// ============================================================================
// FILE: lib/features/note_upload/data/datasources/note_upload_local_datasource.dart
// OWNER: Developer 3 (Local Persistence & On-Device ML/OCR Lead)
// PHASE: Phase 2 – Local Data Layer, Cubits, Feature Widgets
// ============================================================================
import 'dart:io';

import '../../../../core/config/app_config.dart';
import '../../../../core/enums/language_filter_status.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/services/file_picker_service.dart';
import '../../../../core/services/hive_init_service.dart';
import '../../../../core/services/language_filter_service.dart';
import '../../../../core/services/ocr_engine_service.dart';
import '../../../../core/services/pdf_to_image_service.dart';
import '../../../courses/data/models/course_model.dart';
import '../../../courses/data/models/note_model.dart';
import '../../domain/entities/ocr_pipeline_result_entity.dart';
import '../../domain/entities/upload_draft_entity.dart';
import '../../domain/repositories/note_upload_repository.dart';

/// Contract for executing the offline note upload, OCR, English filter, and
/// Hive publication pipeline.
abstract class NoteUploadLocalDataSource {
  /// Picks a handwritten image or PDF from [source], validates Rule 2 limits,
  /// and builds an [UploadDraftEntity]. Returns `null` if cancelled.
  Future<UploadDraftEntity?> pickAndValidateNoteFile({
    required FilePickSource source,
    required String courseId,
    required String courseCode,
    required String title,
    required String weekLabel,
    required String ownerId,
    required String ownerName,
    required String ownerEmail,
  });

  /// Validates an already-known local file candidate against Rule 2 bounds.
  UploadDraftEntity validateRawFileCandidate({
    required String filePath,
    required String fileName,
    required int fileSizeBytes,
    required String courseId,
    required String courseCode,
    required String title,
    required String weekLabel,
    required String ownerId,
    required String ownerName,
    required String ownerEmail,
  });

  /// Runs the `pdfx` -> ML Kit Text Recognition -> ML Kit Language ID pipeline.
  Future<OcrPipelineResultEntity> executeOcrAndLanguagePipeline({
    required UploadDraftEntity draft,
    String? simulatedOcrTextOverride,
  });

  /// Enforces Rule 3 English verification and publishes the reviewed note to
  /// `notesBox` while updating the parent course in `coursesBox`.
  Future<NoteModel> publishVerifiedNote({
    required OcrPipelineResultEntity pipelineResult,
    required String finalReviewedOcrText,
  });
}

/// [NoteUploadLocalDataSource] implementation coordinating local storage and
/// on-device ML/OCR services.
class NoteUploadLocalDataSourceImpl implements NoteUploadLocalDataSource {
  /// Creates a [NoteUploadLocalDataSourceImpl] with all required services.
  const NoteUploadLocalDataSourceImpl({
    required this._filePickerService,
    required this._pdfToImageService,
    required this._ocrEngineService,
    required this._languageFilterService,
    required this._hiveService,
  });

  final FilePickerService _filePickerService;
  final PdfToImageService _pdfToImageService;
  final OcrEngineService _ocrEngineService;
  final LanguageFilterService _languageFilterService;
  final HiveInitService _hiveService;

  @override
  Future<UploadDraftEntity?> pickAndValidateNoteFile({
    required FilePickSource source,
    required String courseId,
    required String courseCode,
    required String title,
    required String weekLabel,
    required String ownerId,
    required String ownerName,
    required String ownerEmail,
  }) async {
    final PickedNoteFile? picked;
    switch (source) {
      case FilePickSource.cameraImage:
        picked = await _filePickerService.pickImageFromCamera();
      case FilePickSource.galleryImage:
        picked = await _filePickerService.pickImageFromGallery();
      case FilePickSource.documentOrImageFile:
        picked = await _filePickerService.pickDocumentOrImageFile();
    }

    if (picked == null) {
      return null;
    }

    return _buildDraft(
      picked: picked,
      courseId: courseId,
      courseCode: courseCode,
      title: title,
      weekLabel: weekLabel,
      ownerId: ownerId,
      ownerName: ownerName,
      ownerEmail: ownerEmail,
    );
  }

  @override
  UploadDraftEntity validateRawFileCandidate({
    required String filePath,
    required String fileName,
    required int fileSizeBytes,
    required String courseId,
    required String courseCode,
    required String title,
    required String weekLabel,
    required String ownerId,
    required String ownerName,
    required String ownerEmail,
  }) {
    final PickedNoteFile picked = _filePickerService.validateAndBuildPickedFile(
      filePath: filePath,
      fileName: fileName,
      fileSizeBytes: fileSizeBytes,
    );

    return _buildDraft(
      picked: picked,
      courseId: courseId,
      courseCode: courseCode,
      title: title,
      weekLabel: weekLabel,
      ownerId: ownerId,
      ownerName: ownerName,
      ownerEmail: ownerEmail,
    );
  }

  @override
  Future<OcrPipelineResultEntity> executeOcrAndLanguagePipeline({
    required UploadDraftEntity draft,
    String? simulatedOcrTextOverride,
  }) async {
    List<String> renderedTempPaths = const <String>[];

    try {
      final List<String> imagePaths;
      if (simulatedOcrTextOverride != null) {
        imagePaths = <String>[draft.filePath];
      } else if (draft.isPdf) {
        renderedTempPaths = await _pdfToImageService.renderPdfToImagePaths(
          draft.filePath,
        );
        imagePaths = renderedTempPaths;
      } else {
        imagePaths = <String>[draft.filePath];
      }

      final String extractedText;
      final int totalPagesProcessed;
      if (simulatedOcrTextOverride != null) {
        extractedText = simulatedOcrTextOverride.trim();
        totalPagesProcessed = 1;
      } else {
        final OcrExtractionOutput ocrOutput = await _ocrEngineService
            .extractTextFromImages(imagePaths);
        extractedText = ocrOutput.fullExtractedText;
        totalPagesProcessed = ocrOutput.totalPagesProcessed;
      }

      final LanguageIdentificationVerdict verdict = await _languageFilterService
          .verifyEnglishText(extractedText);

      return OcrPipelineResultEntity(
        draft: draft,
        renderedImagePaths: List<String>.unmodifiable(imagePaths),
        totalPagesProcessed: totalPagesProcessed,
        extractedOcrText: extractedText,
        detectedLanguageCode: verdict.detectedLanguageCode,
        languageConfidence: verdict.confidence,
        languageStatus: verdict.status,
        verdictReasonMessage: verdict.reasonMessage,
      );
    } on RotaAppException {
      if (renderedTempPaths.isNotEmpty) {
        await _pdfToImageService.cleanupRenderedImages(renderedTempPaths);
      }
      rethrow;
    } catch (e) {
      if (renderedTempPaths.isNotEmpty) {
        await _pdfToImageService.cleanupRenderedImages(renderedTempPaths);
      }
      throw OcrProcessingException('OCR pipeline execution failed: $e');
    }
  }

  @override
  Future<NoteModel> publishVerifiedNote({
    required OcrPipelineResultEntity pipelineResult,
    required String finalReviewedOcrText,
  }) async {
    try {
      if (!pipelineResult.isEnglishValid) {
        throw NonEnglishNoteException(
          pipelineResult.verdictReasonMessage,
          detectedLanguageCode: pipelineResult.detectedLanguageCode,
          confidence: pipelineResult.languageConfidence,
        );
      }

      final String trimmedText = finalReviewedOcrText.trim();
      if (trimmedText.isEmpty ||
          trimmedText.length < AppConfig.minOcrTextCharacters) {
        throw NonEnglishNoteException(
          'OCR text is too short (${trimmedText.length} chars). '
          'Minimum required is ${AppConfig.minOcrTextCharacters}.',
          detectedLanguageCode: 'und',
          confidence: 0.0,
        );
      }

      String verifiedLanguageCode = pipelineResult.detectedLanguageCode;
      double verifiedConfidence = pipelineResult.languageConfidence;

      // Re-verify with ML Kit if the student edited the OCR text in Split-View.
      if (trimmedText != pipelineResult.extractedOcrText.trim()) {
        final LanguageIdentificationVerdict recheck =
            await _languageFilterService.verifyEnglishText(trimmedText);
        if (!recheck.isEnglishValid ||
            recheck.detectedLanguageCode != AppConfig.requiredLanguageCode) {
          throw NonEnglishNoteException(
            recheck.reasonMessage,
            detectedLanguageCode: recheck.detectedLanguageCode,
            confidence: recheck.confidence,
          );
        }
        verifiedLanguageCode = recheck.detectedLanguageCode;
        verifiedConfidence = recheck.confidence;
      }

      final DateTime now = DateTime.now();
      final UploadDraftEntity draft = pipelineResult.draft;
      final List<String> persistedImagePaths = draft.isPdf
          ? await _persistRenderedPdfPages(
              draftFilePath: draft.filePath,
              renderedPaths: pipelineResult.renderedImagePaths,
            )
          : pipelineResult.renderedImagePaths;
      final NoteModel note = NoteModel(
        id: 'note_${now.millisecondsSinceEpoch}',
        courseId: draft.courseId,
        courseCode: draft.courseCode,
        title: draft.title.trim(),
        weekLabel: draft.weekLabel.trim(),
        ownerId: draft.ownerId,
        ownerName: draft.ownerName,
        ownerEmail: draft.ownerEmail,
        fileType: draft.fileType,
        originalFileName: draft.fileName,
        originalFilePath: draft.filePath,
        renderedImagePaths: persistedImagePaths,
        fileSizeBytes: draft.fileSizeBytes,
        ocrText: trimmedText,
        detectedLanguageCode: verifiedLanguageCode,
        languageConfidence: verifiedConfidence,
        languageStatus: LanguageFilterStatus.validEnglish,
        appliedObjectionPatchesCount: 0,
        createdAt: now,
        updatedAt: now,
      );

      await _hiveService.notesBox.put(note.id, note.toMap());

      final dynamic rawCourse = _hiveService.coursesBox.get(draft.courseId);
      if (rawCourse != null) {
        final CourseModel course = CourseModel.fromMap(
          rawCourse as Map<dynamic, dynamic>,
        );
        final CourseModel updatedCourse = CourseModel(
          id: course.id,
          code: course.code,
          title: course.title,
          department: course.department,
          instructorName: course.instructorName,
          semester: course.semester,
          summaryDescription: course.summaryDescription,
          keyTopics: course.keyTopics,
          notesCount: course.notesCount + 1,
          discussionsCount: course.discussionsCount,
          updatedAt: now,
        );
        await _hiveService.coursesBox.put(course.id, updatedCourse.toMap());
      }

      return note;
    } on RotaAppException {
      rethrow;
    } catch (e) {
      throw LocalCacheException('Failed to publish verified note: $e');
    }
  }

  UploadDraftEntity _buildDraft({
    required PickedNoteFile picked,
    required String courseId,
    required String courseCode,
    required String title,
    required String weekLabel,
    required String ownerId,
    required String ownerName,
    required String ownerEmail,
  }) {
    return UploadDraftEntity(
      draftId: 'draft_${DateTime.now().millisecondsSinceEpoch}',
      courseId: courseId,
      courseCode: courseCode,
      title: title.trim(),
      weekLabel: weekLabel.trim(),
      ownerId: ownerId,
      ownerName: ownerName,
      ownerEmail: ownerEmail,
      filePath: picked.filePath,
      fileName: picked.fileName,
      extension: picked.extension,
      fileSizeBytes: picked.fileSizeBytes,
      fileType: picked.fileType,
    );
  }

  Future<List<String>> _persistRenderedPdfPages({
    required String draftFilePath,
    required List<String> renderedPaths,
  }) async {
    if (renderedPaths.isEmpty) {
      return renderedPaths;
    }

    final Directory baseDir = File(draftFilePath).parent;
    final Directory targetDir = Directory(
      '${baseDir.path}${Platform.pathSeparator}rendered_pages',
    );
    final List<String> persistedPaths = <String>[];
    final List<String> tempPathsToDelete = <String>[];

    for (final String path in renderedPaths) {
      final File sourceFile = File(path);
      if (!await sourceFile.exists()) {
        persistedPaths.add(path);
        continue;
      }

      if (path.startsWith(targetDir.path)) {
        persistedPaths.add(path);
        continue;
      }

      if (!await targetDir.exists()) {
        await targetDir.create(recursive: true);
      }

      final String fileName = path.split(RegExp(r'[/\\]')).last;
      final String destinationPath =
          '${targetDir.path}${Platform.pathSeparator}$fileName';
      final File copied = await sourceFile.copy(destinationPath);
      persistedPaths.add(copied.path);
      tempPathsToDelete.add(path);
    }

    if (tempPathsToDelete.isNotEmpty) {
      await _pdfToImageService.cleanupRenderedImages(tempPathsToDelete);
    }

    return List<String>.unmodifiable(persistedPaths);
  }
}
