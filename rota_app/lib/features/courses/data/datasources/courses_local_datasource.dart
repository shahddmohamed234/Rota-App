// ============================================================================
// FILE: lib/features/courses/data/datasources/courses_local_datasource.dart
// OWNER: Developer 3 (Local Persistence & On-Device ML/OCR Lead)
// PHASE: Phase 2 – Local Data Layer, Cubits, Feature Widgets
// ============================================================================

import '../../../../core/enums/course_sort_option.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/services/hive_init_service.dart';
import '../models/course_model.dart';
import '../models/discussion_post_model.dart';
import '../models/note_model.dart';

/// Contract for local Hive reads and writes for the courses feature.
abstract class CoursesLocalDataSource {
  /// Returns all courses, optionally filtered by [searchQuery] and sorted
  /// by [sortOption].
  Future<List<CourseModel>> getCourses({
    String? searchQuery,
    CourseSortOption sortOption = CourseSortOption.codeAscending,
  });

  /// Returns the [CourseModel] with [courseId], throwing [LocalCacheException]
  /// if not found.
  Future<CourseModel> getCourseById(String courseId);

  /// Returns all published notes for [courseId], optionally filtered by
  /// [searchQuery], sorted descending by `createdAt`.
  Future<List<NoteModel>> getNotesByCourseId(
    String courseId, {
    String? searchQuery,
  });

  /// Returns the [NoteModel] with [noteId], throwing [LocalCacheException]
  /// if not found.
  Future<NoteModel> getNoteById(String noteId);

  /// Returns the list of note IDs bookmarked by [userId].
  Future<List<String>> getSavedNoteIds({required String userId});

  /// Returns the full [NoteModel] list of notes bookmarked by [userId].
  Future<List<NoteModel>> getSavedNotes({required String userId});

  /// Toggles the bookmark state for [noteId] under [userId].
  /// Returns `true` if the note is now saved, `false` if it was removed.
  Future<bool> toggleSaveNote({required String userId, required String noteId});

  /// Returns all discussion posts for [courseId], sorted ascending by
  /// `createdAt`.
  Future<List<DiscussionPostModel>> getCourseDiscussions(String courseId);

  /// Creates and persists a new discussion post, incrementing the course's
  /// `discussionsCount`. Returns the saved [DiscussionPostModel].
  Future<DiscussionPostModel> addCourseDiscussionPost({
    required String courseId,
    required String authorId,
    required String authorName,
    required String authorEmail,
    required String content,
  });

  Future<CourseModel> addCourse({
    required String code,
    required String title,
    required String department,
    required String instructorName,
    required int semester,
    String summaryDescription = '',
  });
}

/// [CoursesLocalDataSource] implementation backed by [HiveInitService].
class CoursesLocalDataSourceImpl implements CoursesLocalDataSource {
  /// Creates a [CoursesLocalDataSourceImpl] with the required [hiveService].
  const CoursesLocalDataSourceImpl({required this._hiveService});

  final HiveInitService _hiveService;

  // ---------------------------------------------------------------------------
  // Courses
  // ---------------------------------------------------------------------------

  @override
  Future<List<CourseModel>> getCourses({
    String? searchQuery,
    CourseSortOption sortOption = CourseSortOption.codeAscending,
  }) async {
    try {
      final List<CourseModel> courses = _hiveService.coursesBox.values
          .whereType<Map>()
          .map(
            (dynamic raw) => CourseModel.fromMap(raw as Map<dynamic, dynamic>),
          )
          .toList();

      if (searchQuery != null && searchQuery.trim().isNotEmpty) {
        final String q = searchQuery.trim().toLowerCase();
        courses.retainWhere(
          (CourseModel c) =>
              c.code.toLowerCase().contains(q) ||
              c.title.toLowerCase().contains(q) ||
              c.department.toLowerCase().contains(q) ||
              c.instructorName.toLowerCase().contains(q),
        );
      }

      _sortCourses(courses, sortOption);
      return courses;
    } catch (e) {
      throw LocalCacheException('Failed to load courses: $e');
    }
  }

  void _sortCourses(List<CourseModel> courses, CourseSortOption option) {
    switch (option) {
      case CourseSortOption.codeAscending:
        courses.sort(
          (CourseModel a, CourseModel b) => a.code.compareTo(b.code),
        );
      case CourseSortOption.titleAscending:
        courses.sort(
          (CourseModel a, CourseModel b) => a.title.compareTo(b.title),
        );
      case CourseSortOption.mostNotes:
        courses.sort(
          (CourseModel a, CourseModel b) =>
              b.notesCount.compareTo(a.notesCount),
        );
      case CourseSortOption.recentlyUpdated:
        courses.sort(
          (CourseModel a, CourseModel b) => b.updatedAt.compareTo(a.updatedAt),
        );
    }
  }

  @override
  Future<CourseModel> getCourseById(String courseId) async {
    try {
      final dynamic raw = _hiveService.coursesBox.get(courseId);
      if (raw == null) {
        throw LocalCacheException('Course not found: $courseId');
      }
      return CourseModel.fromMap(raw as Map<dynamic, dynamic>);
    } on RotaAppException {
      rethrow;
    } catch (e) {
      throw LocalCacheException('Failed to load course $courseId: $e');
    }
  }

  // ---------------------------------------------------------------------------
  // Notes
  // ---------------------------------------------------------------------------

  @override
  Future<List<NoteModel>> getNotesByCourseId(
    String courseId, {
    String? searchQuery,
  }) async {
    try {
      final List<NoteModel> notes = _hiveService.notesBox.values
          .whereType<Map>()
          .map((dynamic raw) => NoteModel.fromMap(raw as Map<dynamic, dynamic>))
          .where((NoteModel n) => n.courseId == courseId)
          .toList();

      if (searchQuery != null && searchQuery.trim().isNotEmpty) {
        final String q = searchQuery.trim().toLowerCase();
        notes.retainWhere(
          (NoteModel n) =>
              n.title.toLowerCase().contains(q) ||
              n.weekLabel.toLowerCase().contains(q) ||
              n.ocrText.toLowerCase().contains(q),
        );
      }

      notes.sort(
        (NoteModel a, NoteModel b) => b.createdAt.compareTo(a.createdAt),
      );
      return notes;
    } catch (e) {
      throw LocalCacheException(
        'Failed to load notes for course $courseId: $e',
      );
    }
  }

  @override
  Future<NoteModel> getNoteById(String noteId) async {
    try {
      final dynamic raw = _hiveService.notesBox.get(noteId);
      if (raw == null) {
        throw LocalCacheException('Note not found: $noteId');
      }
      return NoteModel.fromMap(raw as Map<dynamic, dynamic>);
    } on RotaAppException {
      rethrow;
    } catch (e) {
      throw LocalCacheException('Failed to load note $noteId: $e');
    }
  }

  // ---------------------------------------------------------------------------
  // Saved Notes (Bookmarks)
  // ---------------------------------------------------------------------------

  @override
  Future<List<String>> getSavedNoteIds({required String userId}) async {
    try {
      final dynamic raw = _hiveService.savedNotesBox.get(userId);
      return List<String>.from(raw as List? ?? const <String>[]);
    } catch (e) {
      throw LocalCacheException(
        'Failed to load saved note IDs for $userId: $e',
      );
    }
  }

  @override
  Future<List<NoteModel>> getSavedNotes({required String userId}) async {
    try {
      final List<String> ids = await getSavedNoteIds(userId: userId);
      final List<NoteModel> results = <NoteModel>[];
      for (final String id in ids) {
        final dynamic raw = _hiveService.notesBox.get(id);
        if (raw != null) {
          results.add(NoteModel.fromMap(raw as Map<dynamic, dynamic>));
        }
      }
      return results;
    } catch (e) {
      throw LocalCacheException('Failed to load saved notes for $userId: $e');
    }
  }

  @override
  Future<bool> toggleSaveNote({
    required String userId,
    required String noteId,
  }) async {
    try {
      final List<String> ids = await getSavedNoteIds(userId: userId);
      final bool wasSaved = ids.contains(noteId);

      if (wasSaved) {
        ids.remove(noteId);
      } else {
        ids.add(noteId);
      }

      await _hiveService.savedNotesBox.put(userId, ids);
      return !wasSaved; // true = now saved, false = was removed
    } catch (e) {
      throw LocalCacheException(
        'Failed to toggle save state for note $noteId: $e',
      );
    }
  }

  // ---------------------------------------------------------------------------
  // Discussions
  // ---------------------------------------------------------------------------

  @override
  Future<List<DiscussionPostModel>> getCourseDiscussions(
    String courseId,
  ) async {
    try {
      final List<DiscussionPostModel> posts = _hiveService.discussionsBox.values
          .whereType<Map>()
          .map(
            (dynamic raw) =>
                DiscussionPostModel.fromMap(raw as Map<dynamic, dynamic>),
          )
          .where((DiscussionPostModel p) => p.courseId == courseId)
          .toList();

      posts.sort(
        (DiscussionPostModel a, DiscussionPostModel b) =>
            a.createdAt.compareTo(b.createdAt),
      );
      return posts;
    } catch (e) {
      throw LocalCacheException(
        'Failed to load discussions for course $courseId: $e',
      );
    }
  }

  @override
  Future<DiscussionPostModel> addCourseDiscussionPost({
    required String courseId,
    required String authorId,
    required String authorName,
    required String authorEmail,
    required String content,
  }) async {
    try {
      final String postId = 'post_${DateTime.now().millisecondsSinceEpoch}';
      final DiscussionPostModel post = DiscussionPostModel(
        id: postId,
        courseId: courseId,
        authorId: authorId,
        authorName: authorName,
        authorEmail: authorEmail,
        content: content.trim(),
        createdAt: DateTime.now(),
      );

      await _hiveService.discussionsBox.put(postId, post.toMap());

      // Increment discussionsCount on the parent course.
      final dynamic rawCourse = _hiveService.coursesBox.get(courseId);
      if (rawCourse != null) {
        final CourseModel course = CourseModel.fromMap(
          rawCourse as Map<dynamic, dynamic>,
        );
        final CourseModel updated = CourseModel(
          id: course.id,
          code: course.code,
          title: course.title,
          department: course.department,
          instructorName: course.instructorName,
          semester: course.semester,
          summaryDescription: course.summaryDescription,
          keyTopics: course.keyTopics,
          notesCount: course.notesCount,
          discussionsCount: course.discussionsCount + 1,
          updatedAt: DateTime.now(),
        );
        await _hiveService.coursesBox.put(courseId, updated.toMap());
      }

      return post;
    } catch (e) {
      throw LocalCacheException(
        'Failed to add discussion post to course $courseId: $e',
      );
    }
  }

  @override
  Future<CourseModel> addCourse({
    required String code,
    required String title,
    required String department,
    required String instructorName,
    required int semester,
    String summaryDescription = '',
  }) async {
    try {
      final String normalizedCode = code.trim().toUpperCase();
      bool exists = false;
      for (final dynamic raw in _hiveService.coursesBox.values) {
        if (raw is Map) {
          final String existingCode = (raw['code'] as String? ?? '')
              .trim()
              .toUpperCase();
          if (existingCode == normalizedCode) {
            exists = true;
            break;
          }
        }
      }
      if (exists) {
        throw LocalCacheException(
          'Course code $normalizedCode already exists.',
        );
      }

      final String cleanTitle = title.trim();
      final String cleanDepartment = department.trim();
      final String cleanInstructor = instructorName.trim();
      final String cleanSummary = summaryDescription.trim().isEmpty
          ? 'Custom course instructed by $cleanInstructor.'
          : summaryDescription.trim();
      final String slug = normalizedCode.toLowerCase().replaceAll(
        RegExp(r'[^a-z0-9]'),
        '',
      );
      final String id =
          'course_${slug.isEmpty ? 'custom' : slug}_${DateTime.now().millisecondsSinceEpoch}';

      final CourseModel course = CourseModel(
        id: id,
        code: normalizedCode,
        title: cleanTitle,
        department: cleanDepartment,
        instructorName: cleanInstructor,
        semester: semester,
        summaryDescription: cleanSummary,
        keyTopics: const <String>[],
        notesCount: 0,
        discussionsCount: 0,
        updatedAt: DateTime.now().toUtc(),
      );

      await _hiveService.coursesBox.put(course.id, course.toMap());
      return course;
    } on RotaAppException {
      rethrow;
    } catch (e) {
      throw LocalCacheException('Failed to add course: $e');
    }
  }
}
