// ============================================================================
// FILE: lib/features/note_upload/data/repositories/note_upload_repository_impl.dart
// OWNER: Developer 3 (Local Persistence & On-Device ML/OCR Lead)
// PHASE: Phase 2 – Local Data Layer, Cubits, Feature Widgets
// ============================================================================

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../courses/data/models/note_model.dart';
import '../../../courses/domain/entities/note_entity.dart';
import '../../domain/entities/ocr_pipeline_result_entity.dart';
import '../../domain/entities/upload_draft_entity.dart';
import '../../domain/repositories/note_upload_repository.dart';
import '../datasources/note_upload_local_datasource.dart';

/// Concrete [NoteUploadRepository] backed by [NoteUploadLocalDataSource].
class NoteUploadRepositoryImpl implements NoteUploadRepository {
  /// Data source coordinating file picking, PDF rendering, OCR, and storage.
  final NoteUploadLocalDataSource localDataSource;

  /// Creates a [NoteUploadRepositoryImpl] delegating to [localDataSource].
  const NoteUploadRepositoryImpl({required this.localDataSource});

  @override
  Future<Either<Failure, UploadDraftEntity?>> pickAndValidateNoteFile({
    required FilePickSource source,
    required String courseId,
    required String courseCode,
    required String title,
    required String weekLabel,
    required String ownerId,
    required String ownerName,
    required String ownerEmail,
  }) async {
    return _guardAsync(
      () => localDataSource.pickAndValidateNoteFile(
        source: source,
        courseId: courseId,
        courseCode: courseCode,
        title: title,
        weekLabel: weekLabel,
        ownerId: ownerId,
        ownerName: ownerName,
        ownerEmail: ownerEmail,
      ),
    );
  }

  @override
  Either<Failure, UploadDraftEntity> validateRawFileCandidate({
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
    try {
      final UploadDraftEntity draft = localDataSource.validateRawFileCandidate(
        filePath: filePath,
        fileName: fileName,
        fileSizeBytes: fileSizeBytes,
        courseId: courseId,
        courseCode: courseCode,
        title: title,
        weekLabel: weekLabel,
        ownerId: ownerId,
        ownerName: ownerName,
        ownerEmail: ownerEmail,
      );
      return Right<Failure, UploadDraftEntity>(draft);
    } on FileSizeLimitExceededException catch (e) {
      return Left<Failure, UploadDraftEntity>(
        FileSizeExceededFailure(e.message),
      );
    } on UnsupportedFileFormatException catch (e) {
      return Left<Failure, UploadDraftEntity>(
        UnsupportedFileFormatFailure(e.message),
      );
    } on LocalCacheException catch (e) {
      return Left<Failure, UploadDraftEntity>(LocalStorageFailure(e.message));
    } catch (e) {
      return Left<Failure, UploadDraftEntity>(
        LocalStorageFailure(e.toString()),
      );
    }
  }

  @override
  Future<Either<Failure, OcrPipelineResultEntity>>
      executeOcrAndLanguagePipeline({
    required UploadDraftEntity draft,
    String? simulatedOcrTextOverride,
  }) async {
    return _guardAsync(
      () => localDataSource.executeOcrAndLanguagePipeline(
        draft: draft,
        simulatedOcrTextOverride: simulatedOcrTextOverride,
      ),
    );
  }

  @override
  Future<Either<Failure, NoteEntity>> publishVerifiedNote({
    required OcrPipelineResultEntity pipelineResult,
    required String finalReviewedOcrText,
  }) async {
    return _guardAsync(() async {
      final NoteModel model = await localDataSource.publishVerifiedNote(
        pipelineResult: pipelineResult,
        finalReviewedOcrText: finalReviewedOcrText,
      );
      return model.toEntity();
    });
  }

  Future<Either<Failure, T>> _guardAsync<T>(Future<T> Function() action) async {
    try {
      return Right<Failure, T>(await action());
    } on FileSizeLimitExceededException catch (e) {
      return Left<Failure, T>(FileSizeExceededFailure(e.message));
    } on UnsupportedFileFormatException catch (e) {
      return Left<Failure, T>(UnsupportedFileFormatFailure(e.message));
    } on PdfenderException catch (e) {
      return Left<Failure, T>(PdfConversionFailure(e.message));
    } on OcrProcessingException catch (e) {
      return Left<Failure, T>(OcrExtractionFailure(e.message));
    } on NonEnglishNoteException catch (e) {
      return Left<Failure, T>(
        NonEnglishLanguageFailure(
          e.message,
          detectedLanguage: e.detectedLanguageCode,
        ),
      );
    } on LocalCacheException catch (e) {
      return Left<Failure, T>(LocalStorageFailure(e.message));
    } catch (e) {
      return Left<Failure, T>(OcrExtractionFailure(e.toString()));
    }
  }
}
