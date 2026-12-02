// ============================================================================
// FILE: lib/features/objections/data/repositories/objections_repository_impl.dart
// OWNER: Developer 3 (Local Persistence & On-Device ML/OCR Lead)
// PHASE: Phase 2 – Local Data Layer, Cubits, Feature Widgets
// ============================================================================

import '../../../../core/enums/objection_status.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/objection_entity.dart';
import '../../domain/repositories/objections_repository.dart';
import '../datasources/objections_local_datasource.dart';
import '../models/objection_model.dart';

/// Concrete [ObjectionsRepository] backed by [ObjectionsLocalDataSource].
class ObjectionsRepositoryImpl implements ObjectionsRepository {
  /// Data source executing Hive reads and transactional objection reviews.
  final ObjectionsLocalDataSource localDataSource;

  /// Creates an [ObjectionsRepositoryImpl] delegating to [localDataSource].
  const ObjectionsRepositoryImpl({required this.localDataSource});

  @override
  Future<Either<Failure, List<ObjectionEntity>>> getObjections({
    ObjectionStatus? statusFilter,
    String? noteIdFilter,
  }) async {
    return _guard(() async {
      final List<ObjectionModel> models = await localDataSource.getObjections(
        statusFilter: statusFilter,
        noteIdFilter: noteIdFilter,
      );
      return models
          .map((ObjectionModel m) => m.toEntity())
          .toList(growable: false);
    });
  }

  @override
  Future<Either<Failure, ObjectionEntity>> getObjectionById(
    String objectionId,
  ) async {
    return _guard(() async {
      final ObjectionModel model =
          await localDataSource.getObjectionById(objectionId);
      return model.toEntity();
    });
  }

  @override
  Future<Either<Failure, ObjectionEntity>> submitOcrObjection({
    required String noteId,
    required String submitterId,
    required String submitterName,
    required String submitterEmail,
    required String erroneousSnippet,
    required String proposedCorrection,
    String? explanation,
  }) async {
    return _guard(() async {
      final ObjectionModel model = await localDataSource.submitOcrObjection(
        noteId: noteId,
        submitterId: submitterId,
        submitterName: submitterName,
        submitterEmail: submitterEmail,
        erroneousSnippet: erroneousSnippet,
        proposedCorrection: proposedCorrection,
        explanation: explanation,
      );
      return model.toEntity();
    });
  }

  @override
  Future<Either<Failure, ObjectionReviewOutcome>> reviewObjectionByOwner({
    required String objectionId,
    required String actingUserId,
    required bool approve,
    String? ownerReviewComment,
  }) async {
    return _guard(
      () => localDataSource.reviewObjectionByOwner(
        objectionId: objectionId,
        actingUserId: actingUserId,
        approve: approve,
        ownerReviewComment: ownerReviewComment,
      ),
    );
  }

  Future<Either<Failure, T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Right<Failure, T>(await action());
    } on UnauthorizedObjectionApprovalException catch (e) {
      return Left<Failure, T>(ObjectionPermissionFailure(e.message));
    } on TextPatchException catch (e) {
      return Left<Failure, T>(NotePatchFailure(e.message));
    } on LocalCacheException catch (e) {
      return Left<Failure, T>(LocalStorageFailure(e.message));
    } catch (e) {
      return Left<Failure, T>(LocalStorageFailure(e.toString()));
    }
  }
}
