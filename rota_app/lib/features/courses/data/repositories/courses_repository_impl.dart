// ============================================================================
// FILE: lib/features/courses/data/repositories/courses_repository_impl.dart
// OWNER: Developer 3 (Local Persistence & On-Device ML/OCR Lead)
// PHASE: Phase 2 – Local Data Layer, Cubits, Feature Widgets
// ============================================================================

import '../../../../core/enums/course_sort_option.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/course_entity.dart';
import '../../domain/entities/discussion_post_entity.dart';
import '../../domain/entities/note_entity.dart';
import '../../domain/repositories/courses_repository.dart';
import '../datasources/courses_local_datasource.dart';
import '../models/course_model.dart';
import '../models/discussion_post_model.dart';
import '../models/note_model.dart';

/// Concrete [CoursesRepository] backed by [CoursesLocalDataSource].
class CoursesRepositoryImpl implements CoursesRepository {
  /// Data source executing Hive reads and writes for courses, notes, and Q&A.
  final CoursesLocalDataSource localDataSource;

  /// Creates a [CoursesRepositoryImpl] delegating to [localDataSource].
  const CoursesRepositoryImpl({required this.localDataSource});

  @override
  Future<Either<Failure, List<CourseEntity>>> getCourses({
    String? searchQuery,
    CourseSortOption sortOption = CourseSortOption.codeAscending,
  }) async {
    return _guard(() async {
      final List<CourseModel> models = await localDataSource.getCourses(
        searchQuery: searchQuery,
        sortOption: sortOption,
      );
      return models
          .map((CourseModel m) => m.toEntity())
          .toList(growable: false);
    });
  }

  @override
  Future<Either<Failure, CourseEntity>> getCourseById(String courseId) async {
    return _guard(() async {
      final CourseModel model = await localDataSource.getCourseById(courseId);
      return model.toEntity();
    });
  }

  @override
  Future<Either<Failure, List<NoteEntity>>> getNotesByCourseId(
    String courseId, {
    String? searchQuery,
  }) async {
    return _guard(() async {
      final List<NoteModel> models = await localDataSource.getNotesByCourseId(
        courseId,
        searchQuery: searchQuery,
      );
      return models.map((NoteModel m) => m.toEntity()).toList(growable: false);
    });
  }

  @override
  Future<Either<Failure, NoteEntity>> getNoteById(String noteId) async {
    return _guard(() async {
      final NoteModel model = await localDataSource.getNoteById(noteId);
      return model.toEntity();
    });
  }

  @override
  Future<Either<Failure, List<NoteEntity>>> getSavedNotes({
    required String userId,
  }) async {
    return _guard(() async {
      final List<NoteModel> models = await localDataSource.getSavedNotes(
        userId: userId,
      );
      return models.map((NoteModel m) => m.toEntity()).toList(growable: false);
    });
  }

  @override
  Future<Either<Failure, List<String>>> getSavedNoteIds({
    required String userId,
  }) async {
    return _guard(() => localDataSource.getSavedNoteIds(userId: userId));
  }

  @override
  Future<Either<Failure, bool>> toggleSaveNote({
    required String userId,
    required String noteId,
  }) async {
    return _guard(
      () => localDataSource.toggleSaveNote(userId: userId, noteId: noteId),
    );
  }

  @override
  Future<Either<Failure, List<DiscussionPostEntity>>> getCourseDiscussions(
    String courseId,
  ) async {
    return _guard(() async {
      final List<DiscussionPostModel> models = await localDataSource
          .getCourseDiscussions(courseId);
      return models
          .map((DiscussionPostModel m) => m.toEntity())
          .toList(growable: false);
    });
  }

  @override
  Future<Either<Failure, DiscussionPostEntity>> addCourseDiscussionPost({
    required String courseId,
    required String authorId,
    required String authorName,
    required String authorEmail,
    required String content,
  }) async {
    return _guard(() async {
      final DiscussionPostModel model = await localDataSource
          .addCourseDiscussionPost(
            courseId: courseId,
            authorId: authorId,
            authorName: authorName,
            authorEmail: authorEmail,
            content: content,
          );
      return model.toEntity();
    });
  }

  @override
  Future<Either<Failure, CourseEntity>> addCourse({
    required String code,
    required String title,
    required String department,
    required String instructorName,
    required int semester,
    String summaryDescription = '',
  }) async {
    return _guard(() async {
      final CourseModel model = await localDataSource.addCourse(
        code: code,
        title: title,
        department: department,
        instructorName: instructorName,
        semester: semester,
        summaryDescription: summaryDescription,
      );
      return model.toEntity();
    });
  }

  Future<Either<Failure, T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Right<Failure, T>(await action());
    } on LocalCacheException catch (e) {
      return Left<Failure, T>(LocalStorageFailure(e.message));
    } catch (e) {
      return Left<Failure, T>(LocalStorageFailure(e.toString()));
    }
  }
}
