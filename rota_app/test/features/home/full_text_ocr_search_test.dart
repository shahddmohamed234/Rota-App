/*
 * ============================================================================
 * FILE: test/features/home/full_text_ocr_search_test.dart
 * OWNER: Developer 6 (Feature Screens & QA Lead)
 * PHASE: Phase 4 — QA & Business Rule Tests
 * ============================================================================
 *
 * PURPOSE:
 * Unit/Integration test suite verifying offline full-text search across course
 * metadata and lecture note `ocrText` via `SearchLibraryUseCase` /
 * `HomeLocalDataSource`, including verifying that owner-approved OCR objection
 * patches immediately update full-text search results.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `package:flutter_test/flutter_test.dart`
 * - `lib/features/courses/domain/entities/note_entity.dart`
 * - `lib/features/home/domain/entities/search_result_entity.dart`
 * - `lib/features/home/domain/usecases/search_library_usecase.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 3, Rule 4 & Rule 5: All published English lecture notes are indexed by
 *   their full `ocrText` (`NoteEntity` from `features/courses`), and once a Note
 *   Owner approves an OCR objection patch, searching for the corrected term
 *   returns the note while searching for the old typo returns zero matches.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `void main()` with `group('Full-Text Offline OCR Search Tests', () { ... })`.
 * 2. Test Cases to Implement:
 *    - Test 1 (Deep OCR Body Keyword Match): Searching for a phrase that only
 *      appears deep inside `note.ocrText` (e.g., `'backpropagation gradients'`
 *      or `'dependency inversion principle'`) returns the matching `NoteOcrMatchItem`
 *      with `matchedInOcrBody == true` and a non-empty `matchedSnippetPreview`.
 *    - Test 2 (Case-Insensitive Course & Title Match): Searching `'comp301'`
 *      matches both `CourseEntity` (`COMP301`) and its associated lecture notes.
 *    - Test 3 (Search Reflects Patched OCR Text After Rule 4 Owner Approval):
 *      Given a note whose `ocrText` originally contained typo `'backpropogation'`
 *      and is patched via `TextPatchHelper.applyApprovedPatch` to `'backpropagation'`,
 *      searching `'backpropagation'` finds the note while searching `'backpropogation'`
 *      returns 0 hits.
 *    - Test 4 (Empty or Non-Matching Query): Searching `''` or `'xyznonexistent999'`
 *      returns `SearchResultEntity` with `isEmpty == true` and `totalHits == 0`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement tests for deep `ocrText` keyword matching, snippet extraction, and post-objection-patch search accuracy.
 * ============================================================================
 */
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:mocktail/mocktail.dart';

import 'package:rota_app/core/enums/language_filter_status.dart';
import 'package:rota_app/core/enums/note_file_type.dart';
import 'package:rota_app/core/services/hive_init_service.dart';
import 'package:rota_app/core/utils/text_patch_helper.dart';
import 'package:rota_app/features/courses/data/models/course_model.dart';
import 'package:rota_app/features/courses/data/models/note_model.dart';
import 'package:rota_app/features/courses/domain/entities/course_entity.dart';
import 'package:rota_app/features/courses/domain/entities/note_entity.dart';
import 'package:rota_app/features/home/data/datasources/home_local_datasource.dart';
import 'package:rota_app/features/home/data/repositories/home_repository_impl.dart';
import 'package:rota_app/features/home/domain/entities/search_result_entity.dart';
import 'package:rota_app/features/home/domain/usecases/search_library_usecase.dart';

class MockHiveInitService extends Mock implements HiveInitService {}

void main() {
  late Directory temporaryDirectory;
  late Box<dynamic> coursesBox;
  late Box<dynamic> notesBox;
  late MockHiveInitService hiveService;
  late SearchLibraryUseCase searchLibraryUseCase;

  final testDate = DateTime(2026, 11, 28);

  CourseEntity createCourse() {
    return CourseEntity(
      id: 'course_comp301',
      code: 'COMP301',
      title: 'Clean Architecture & Mobile Systems',
      department: 'Computer Engineering',
      instructorName: 'Prof. Dr. Alan Turing',
      semester: 5,
      summaryDescription: 'Software architecture lecture.',
      keyTopics: const ['Software Architecture'],
      notesCount: 1,
      discussionsCount: 0,
      updatedAt: testDate,
    );
  }

  NoteEntity createNote(String ocrText) {
    return NoteEntity(
      id: 'note_1',
      courseId: 'course_comp301',
      courseCode: 'COMP301',
      title: 'Week 4 Lecture Notes',
      weekLabel: 'Week 4',
      ownerId: 'user_student_a',
      ownerName: 'Student A',
      ownerEmail: 'student.a@rota.edu.tr',
      fileType: NoteFileType.handwrittenImage,
      originalFileName: 'lecture.jpg',
      originalFilePath: 'lecture.jpg',
      renderedImagePaths: const ['lecture.jpg'],
      fileSizeBytes: 1024 * 1024,
      ocrText: ocrText,
      detectedLanguageCode: 'en',
      languageConfidence: 0.95,
      languageStatus: LanguageFilterStatus.validEnglish,
      appliedObjectionPatchesCount: 0,
      createdAt: testDate,
      updatedAt: testDate,
    );
  }

  Future<void> storeNote(NoteEntity note) async {
    await notesBox.put(note.id, NoteModel.fromEntity(note).toMap());
  }

  Future<SearchResultEntity> search(String query) async {
    final result = await searchLibraryUseCase(query: query);

    expect(result.isRight, isTrue);

    return result.rightOrNull!;
  }

  setUp(() async {
    temporaryDirectory = await Directory.systemTemp.createTemp(
      'rota_search_test_',
    );

    Hive.init(temporaryDirectory.path);

    coursesBox = await Hive.openBox<dynamic>('rota_test_courses');

    notesBox = await Hive.openBox<dynamic>('rota_test_notes');

    hiveService = MockHiveInitService();

    when(() => hiveService.coursesBox).thenReturn(coursesBox);
    when(() => hiveService.notesBox).thenReturn(notesBox);

    final localDataSource = HomeLocalDataSourceImpl(hiveService: hiveService);

    final repository = HomeRepositoryImpl(localDataSource: localDataSource);

    searchLibraryUseCase = SearchLibraryUseCase(repository);

    final course = createCourse();

    await coursesBox.put(course.id, CourseModel.fromEntity(course).toMap());
  });

  tearDown(() async {
    await Hive.close();

    if (await temporaryDirectory.exists()) {
      await temporaryDirectory.delete(recursive: true);
    }
  });

  group('Full-Text Offline OCR Search Tests', () {
    test('Test 1: Deep OCR body keyword match', () async {
      await storeNote(
        createNote(
          'This lecture introduces software engineering. '
          'Students examine architecture and system design. '
          'The following section explains backpropagation gradients '
          'and their role in neural network training.',
        ),
      );

      final result = await search('backpropagation gradients');

      expect(result.matchedCourses, isEmpty);
      expect(result.matchedNotes, hasLength(1));

      final match = result.matchedNotes.single;

      expect(match.note.id, 'note_1');
      expect(match.matchedInOcrBody, isTrue);
      expect(match.matchedInTitleOrCourse, isFalse);
      expect(match.matchedSnippetPreview, isNotEmpty);
      expect(
        match.matchedSnippetPreview.toLowerCase(),
        contains('backpropagation gradients'),
      );
    });

    test('Test 2: Case-insensitive course and title match', () async {
      await storeNote(
        createNote('This lecture explains software architecture.'),
      );

      final result = await search('comp301');

      expect(result.matchedCourses, hasLength(1));
      expect(result.matchedCourses.single.code, 'COMP301');
      expect(result.matchedNotes, hasLength(1));
      expect(result.matchedNotes.single.note.id, 'note_1');
      expect(result.matchedNotes.single.matchedInTitleOrCourse, isTrue);
    });

    test('Test 3: Search reflects approved OCR patch', () async {
      final originalNote = createNote(
        'This lecture explains backpropogation gradients.',
      );

      await storeNote(originalNote);

      final beforePatch = await search('backpropogation');

      expect(beforePatch.matchedNotes, hasLength(1));

      final correctedBeforePatch = await search('backpropagation');

      expect(correctedBeforePatch.totalHits, 0);

      final patchedText = TextPatchHelper.applyApprovedPatch(
        originalOcrText: originalNote.ocrText,
        erroneousSnippet: 'backpropogation',
        proposedCorrection: 'backpropagation',
      );

      final patchedNote = originalNote.copyWith(
        ocrText: patchedText,
        appliedObjectionPatchesCount: 1,
      );

      await storeNote(patchedNote);

      final correctedResult = await search('backpropagation');

      expect(correctedResult.matchedNotes, hasLength(1));
      expect(correctedResult.matchedNotes.single.note.id, 'note_1');
      expect(correctedResult.matchedNotes.single.matchedInOcrBody, isTrue);

      final oldResult = await search('backpropogation');

      expect(oldResult.isEmpty, isTrue);
      expect(oldResult.totalHits, 0);
    });

    test('Test 4: Empty or non-matching query', () async {
      await storeNote(
        createNote('This lecture explains software architecture.'),
      );

      for (final query in ['', 'xyznonexistent999']) {
        final result = await search(query);

        expect(result.isEmpty, isTrue);
        expect(result.totalHits, 0);
        expect(result.matchedCourses, isEmpty);
        expect(result.matchedNotes, isEmpty);
      }
    });
  });
}
