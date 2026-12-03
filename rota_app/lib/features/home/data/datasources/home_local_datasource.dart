// ============================================================================
// FILE: lib/features/home/data/datasources/home_local_datasource.dart
// OWNER: Developer 3 (Local Persistence & On-Device ML/OCR Lead)
// PHASE: Phase 2 – Local Data Layer, Cubits, Feature Widgets
// ============================================================================

import '../../../../core/enums/language_filter_status.dart';
import '../../../../core/enums/objection_status.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/services/hive_init_service.dart';
import '../../../courses/data/models/course_model.dart';
import '../../../courses/data/models/note_model.dart';
import '../../../courses/domain/entities/course_entity.dart';
import '../../../courses/domain/entities/note_entity.dart';
import '../../../objections/data/models/objection_model.dart';
import '../../domain/entities/dashboard_summary_entity.dart';
import '../../domain/entities/search_result_entity.dart';

/// Contract for local Hive reads aggregating dashboard metrics and executing
/// full-text OCR search across courses and lecture notes.
abstract class HomeLocalDataSource {
  /// Aggregates courses, recent notes, user library counters, and pending
  /// owner objections into a [DashboardSummaryEntity].
  Future<DashboardSummaryEntity> getDashboardSummary({
    required String currentUserId,
  });

  /// Executes a case-insensitive full-text search across courses and published
  /// lecture notes (including `ocrText`).
  Future<SearchResultEntity> searchLibraryFullText({
    required String query,
    String? courseIdFilter,
  });
}

/// [HomeLocalDataSource] implementation backed by [HiveInitService].
class HomeLocalDataSourceImpl implements HomeLocalDataSource {
  /// Creates a [HomeLocalDataSourceImpl] with the required [hiveService].
  const HomeLocalDataSourceImpl({required this._hiveService});

  final HiveInitService _hiveService;

  @override
  Future<DashboardSummaryEntity> getDashboardSummary({
    required String currentUserId,
  }) async {
    try {
      final List<CourseEntity> courses = _hiveService.coursesBox.values
          .whereType<Map>()
          .map(
            (dynamic raw) =>
                CourseModel.fromMap(raw as Map<dynamic, dynamic>).toEntity(),
          )
          .toList()
        ..sort((CourseEntity a, CourseEntity b) => a.code.compareTo(b.code));

      final List<NoteEntity> notes = _hiveService.notesBox.values
          .whereType<Map>()
          .map(
            (dynamic raw) =>
                NoteModel.fromMap(raw as Map<dynamic, dynamic>).toEntity(),
          )
          .toList()
        ..sort(
          (NoteEntity a, NoteEntity b) => b.updatedAt.compareTo(a.updatedAt),
        );

      final int totalVerifiedNotesCount = notes
          .where(
            (NoteEntity n) =>
                n.languageStatus == LanguageFilterStatus.validEnglish,
          )
          .length;

      final int myUploadedNotesCount =
          notes.where((NoteEntity n) => n.ownerId == currentUserId).length;

      final List<dynamic>? savedRaw =
          _hiveService.savedNotesBox.get(currentUserId) as List<dynamic>?;
      final int mySavedNotesCount = savedRaw?.length ?? 0;

      final int pendingObjectionsOnMyNotesCount = _hiveService
          .objectionsBox.values
          .whereType<Map>()
          .map(
            (dynamic raw) =>
                ObjectionModel.fromMap(raw as Map<dynamic, dynamic>),
          )
          .where(
            (ObjectionModel obj) =>
                obj.noteOwnerId == currentUserId &&
                obj.status == ObjectionStatus.inReview,
          )
          .length;

      return DashboardSummaryEntity(
        featuredCourses: List<CourseEntity>.unmodifiable(courses),
        recentNotes: List<NoteEntity>.unmodifiable(notes),
        totalVerifiedNotesCount: totalVerifiedNotesCount,
        myUploadedNotesCount: myUploadedNotesCount,
        mySavedNotesCount: mySavedNotesCount,
        pendingObjectionsOnMyNotesCount: pendingObjectionsOnMyNotesCount,
      );
    } catch (e) {
      throw LocalCacheException('Failed to load dashboard summary: $e');
    }
  }

  @override
  Future<SearchResultEntity> searchLibraryFullText({
    required String query,
    String? courseIdFilter,
  }) async {
    try {
      final String normalizedQuery = query.trim().toLowerCase();
      if (normalizedQuery.isEmpty) {
        return SearchResultEntity(
          query: query,
          matchedCourses: const <CourseEntity>[],
          matchedNotes: const <NoteOcrMatchItem>[],
        );
      }

      final List<CourseEntity> matchedCourses = _hiveService.coursesBox.values
          .whereType<Map>()
          .map(
            (dynamic raw) =>
                CourseModel.fromMap(raw as Map<dynamic, dynamic>).toEntity(),
          )
          .where((CourseEntity c) {
            if (courseIdFilter != null && c.id != courseIdFilter) {
              return false;
            }
            return c.code.toLowerCase().contains(normalizedQuery) ||
                c.title.toLowerCase().contains(normalizedQuery) ||
                c.department.toLowerCase().contains(normalizedQuery);
          })
          .toList(growable: false);

      final List<NoteOcrMatchItem> matchedNotes = _hiveService.notesBox.values
          .whereType<Map>()
          .map(
            (dynamic raw) =>
                NoteModel.fromMap(raw as Map<dynamic, dynamic>).toEntity(),
          )
          .where((NoteEntity n) {
            if (courseIdFilter != null && n.courseId != courseIdFilter) {
              return false;
            }
            return n.title.toLowerCase().contains(normalizedQuery) ||
                n.courseCode.toLowerCase().contains(normalizedQuery) ||
                n.weekLabel.toLowerCase().contains(normalizedQuery) ||
                n.ocrText.toLowerCase().contains(normalizedQuery);
          })
          .map((NoteEntity note) {
            final bool matchedInOcrBody =
                note.ocrText.toLowerCase().contains(normalizedQuery);
            final bool matchedInTitleOrCourse =
                note.title.toLowerCase().contains(normalizedQuery) ||
                note.courseCode.toLowerCase().contains(normalizedQuery) ||
                note.weekLabel.toLowerCase().contains(normalizedQuery);

            final String snippet = _extractContextSnippet(
              ocrText: note.ocrText,
              normalizedQuery: normalizedQuery,
            );

            return NoteOcrMatchItem(
              note: note,
              matchedSnippetPreview: snippet,
              matchedInOcrBody: matchedInOcrBody,
              matchedInTitleOrCourse: matchedInTitleOrCourse,
            );
          })
          .toList(growable: false);

      return SearchResultEntity(
        query: query,
        matchedCourses: List<CourseEntity>.unmodifiable(matchedCourses),
        matchedNotes: List<NoteOcrMatchItem>.unmodifiable(matchedNotes),
      );
    } catch (e) {
      throw LocalCacheException('Full-text library search failed: $e');
    }
  }

  String _extractContextSnippet({
    required String ocrText,
    required String normalizedQuery,
    int windowRadius = 45,
  }) {
    final String cleaned = ocrText.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (cleaned.isEmpty) {
      return '';
    }

    final int matchIndex = cleaned.toLowerCase().indexOf(normalizedQuery);
    if (matchIndex == -1) {
      return cleaned.length <= 90 ? cleaned : '${cleaned.substring(0, 90)}...';
    }

    final int start = (matchIndex - windowRadius).clamp(0, cleaned.length);
    final int end =
        (matchIndex + normalizedQuery.length + windowRadius).clamp(
      0,
      cleaned.length,
    );

    final String prefix = start > 0 ? '...' : '';
    final String suffix = end < cleaned.length ? '...' : '';
    return '$prefix${cleaned.substring(start, end)}$suffix';
  }
}
