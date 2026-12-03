/*
 * ============================================================================
 * FILE: test/features/note_upload/english_filter_gate_test.dart
 * OWNER: Developer 6 (Feature Screens & QA Lead)
 * PHASE: Phase 4 — QA & Business Rule Tests
 * ============================================================================
 *
 * PURPOSE:
 * Unit test suite verifying **Critical Business Rule 3 (On-Device English
 * Language Filter Gate)** across `LanguageFilterService`,
 * `ExecuteOcrAndEnglishFilterUseCase`, and `PublishVerifiedNoteUseCase`.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `package:flutter_test/flutter_test.dart`
 * - `lib/core/enums/language_filter_status.dart`
 * - `lib/core/error/failures.dart`
 * - `lib/features/note_upload/domain/entities/ocr_pipeline_result_entity.dart`
 * - `lib/features/note_upload/domain/usecases/execute_ocr_and_english_filter_usecase.dart`
 * - `lib/features/note_upload/domain/usecases/publish_verified_note_usecase.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 3 (On-Device English Language Filter Gate):
 *   - Extracted OCR text identified as English (`detectedLanguageCode == 'en'`,
 *     `confidence >= 0.65`, `length >= 20`) receives `LanguageFilterStatus.validEnglish`
 *     and is allowed to proceed to Split-View review and publication.
 *   - Extracted OCR text identified as non-English (e.g., Turkish `'tr'`, German `'de'`,
 *     Spanish `'es'`) receives `LanguageFilterStatus.invalidNonEnglish` and is
 *     strictly blocked from publication (`Left(NonEnglishLanguageFailure)`).
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `void main()` with `group('Rule 3 — On-Device English Language Filter Gate Tests', () { ... })`.
 * 2. Test Cases to Implement:
 *    - Test 1 (Valid English Lecture Note Passes Gate): An OCR text sample in
 *      English (`'Lecture 4: Clean Architecture separates Domain, Data, and Presentation layers...'`)
 *      produces `LanguageFilterStatus.validEnglish`, `isEnglishValid == true`,
 *      and `PublishVerifiedNoteUseCase` succeeds (`Right(NoteEntity)`).
 *    - Test 2 (Non-English Turkish Note Blocked at Gate): A Turkish OCR text
 *      sample (`'Ders 4: Yazılım mimarisinde katmanlı yapı ve bağımlılıkların yönetimi...'`)
 *      produces `LanguageFilterStatus.invalidNonEnglish`, `detectedLanguageCode == 'tr'`,
 *      `isBlockedByLanguageGate == true`.
 *    - Test 3 (Direct Publish Attempt of Non-English Result Strictly Fails):
 *      Calling `PublishVerifiedNoteUseCase` with an `OcrPipelineResultEntity`
 *      whose status is `LanguageFilterStatus.invalidNonEnglish` immediately
 *      returns `Left(NonEnglishLanguageFailure)` and never writes to Hive.
 *    - Test 4 (Insufficient / Blank OCR Text Blocked): OCR text shorter than 20
 *      characters (`'Page 1'`) receives `LanguageFilterStatus.insufficientText`
 *      and is blocked from publishing.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement all 4 test cases covering English approval, non-English blocking, publish rejection, and short/blank text rejection.
 * ============================================================================
 */

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:rota_app/core/config/app_config.dart';
import 'package:rota_app/core/enums/language_filter_status.dart';
import 'package:rota_app/core/enums/note_file_type.dart';
import 'package:rota_app/core/error/failures.dart';
import 'package:rota_app/core/services/file_picker_service.dart';
import 'package:rota_app/core/services/hive_init_service.dart';
import 'package:rota_app/core/services/language_filter_service.dart';
import 'package:rota_app/core/services/ocr_engine_service.dart';
import 'package:rota_app/core/services/pdf_to_image_service.dart';
import 'package:rota_app/features/courses/data/models/course_model.dart';
import 'package:rota_app/features/courses/data/models/note_model.dart';
import 'package:rota_app/features/note_upload/data/datasources/note_upload_local_datasource.dart';
import 'package:rota_app/features/note_upload/data/repositories/note_upload_repository_impl.dart';
import 'package:rota_app/features/note_upload/domain/entities/ocr_pipeline_result_entity.dart';
import 'package:rota_app/features/note_upload/domain/entities/upload_draft_entity.dart';
import 'package:rota_app/features/note_upload/domain/usecases/execute_ocr_and_english_filter_usecase.dart';
import 'package:rota_app/features/note_upload/domain/usecases/publish_verified_note_usecase.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('google_mlkit_language_identifier');

  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  late LanguageFilterService service;
  late String languageCode;
  late double confidence;
  late int identificationCalls;

  const englishText =
      'Lecture 4: Clean Architecture separates Domain, Data, '
      'and Presentation layers.';

  const turkishText =
      'Ders 4: Yazilim mimarisinde katmanli yapi ve '
      'bagimliliklarin yonetimi.';

  setUp(() {
    service = LanguageFilterService();
    languageCode = 'en';
    confidence = 0.95;
    identificationCalls = 0;

    messenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'nlp#startLanguageIdentifier') {
        identificationCalls++;

        return [
          {'language': languageCode, 'confidence': confidence},
        ];
      }

      if (call.method == 'nlp#closeLanguageIdentifier') {
        return null;
      }

      throw MissingPluginException(call.method);
    });
  });

  tearDown(() async {
    await service.dispose();
    messenger.setMockMethodCallHandler(channel, null);
  });

  group('Rule 3 - On-Device English Language Filter Gate Tests', () {
    test('Test 1: Valid English lecture note passes gate', () async {
      final result = await service.verifyEnglishText(englishText);

      expect(result.status, LanguageFilterStatus.validEnglish);
      expect(result.detectedLanguageCode, 'en');
      expect(result.confidence, greaterThanOrEqualTo(0.65));
      expect(result.isEnglishValid, isTrue);
      expect(result.status.isAllowedToPublish, isTrue);
      expect(identificationCalls, greaterThan(0));
    });

    test('Test 2: Non-English Turkish note is blocked', () async {
      languageCode = 'tr';

      final result = await service.verifyEnglishText(turkishText);

      expect(result.status, LanguageFilterStatus.invalidNonEnglish);
      expect(result.detectedLanguageCode, 'tr');
      expect(result.isEnglishValid, isFalse);
      expect(result.status.isBlocked, isTrue);
      expect(result.status.isAllowedToPublish, isFalse);
    });

    test('Test 3: Non-English status does not permit publication', () {
      const status = LanguageFilterStatus.invalidNonEnglish;

      expect(status.isAllowedToPublish, isFalse);
      expect(status.isBlocked, isTrue);
    });

    test('Test 4: Blank OCR text is blocked', () async {
      for (final text in ['', '   ', '\n\t']) {
        final result = await service.verifyEnglishText(text);

        expect(result.status, LanguageFilterStatus.insufficientText);
        expect(result.isEnglishValid, isFalse);
        expect(result.status.isAllowedToPublish, isFalse);
      }

      expect(identificationCalls, 0);
    });

    test('OCR text shorter than 20 characters is blocked', () async {
      expect(AppConfig.minOcrTextCharacters, 20);

      final result = await service.verifyEnglishText('Page 1');

      expect(result.status, LanguageFilterStatus.insufficientText);
      expect(result.isEnglishValid, isFalse);
      expect(result.status.isBlocked, isTrue);
      expect(result.status.isAllowedToPublish, isFalse);
      expect(identificationCalls, 0);
    });

    test('Rejects English confidence below 0.65', () async {
      confidence = 0.64;

      expect(AppConfig.minEnglishConfidence, 0.65);

      final result = await service.verifyEnglishText(
        'This lecture explains software architecture principles.',
      );

      expect(result.status, LanguageFilterStatus.invalidNonEnglish);
      expect(result.isEnglishValid, isFalse);
      expect(result.status.isAllowedToPublish, isFalse);
    });
  });

  group('Rule 3 - OCR Pipeline and Hive Publication Integration Tests', () {
    late Directory tempDirectory;
    late HiveInitService hiveService;
    late ExecuteOcrAndEnglishFilterUseCase executeUseCase;
    late PublishVerifiedNoteUseCase publishUseCase;
    late UploadDraftEntity draft;

    int storedCourseNoteCount() {
      final course = CourseModel.fromMap(
        hiveService.coursesBox.get(draft.courseId) as Map<dynamic, dynamic>,
      );
      return course.notesCount;
    }

    Future<OcrPipelineResultEntity> executePipeline(String text) async {
      final result = await executeUseCase(
        draft: draft,
        simulatedOcrTextOverride: text,
      );

      expect(result.isRight, isTrue);

      return result.rightOrNull!;
    }

    setUp(() async {
      tempDirectory = await Directory.systemTemp.createTemp(
        'rota_english_publication_test_',
      );

      hiveService = HiveInitService();
      await hiveService.initHive(testPath: tempDirectory.path);
      final course = CourseModel(
        id: 'course_comp301',
        code: 'COMP301',
        title: 'Software Engineering',
        department: 'Computer Engineering',
        instructorName: 'Test Instructor',
        semester: 5,
        summaryDescription: 'Software Engineering test course.',
        keyTopics: const ['Clean Architecture'],
        notesCount: 0,
        discussionsCount: 0,
        updatedAt: DateTime(2026, 1, 1),
      );

      await hiveService.coursesBox.put(course.id, course.toMap());

      final localDataSource = NoteUploadLocalDataSourceImpl(
        filePickerService: FilePickerService(),
        pdfToImageService: PdfToImageService(),
        ocrEngineService: OcrEngineService(),
        languageFilterService: service,
        hiveService: hiveService,
      );

      final repository = NoteUploadRepositoryImpl(
        localDataSource: localDataSource,
      );

      executeUseCase = ExecuteOcrAndEnglishFilterUseCase(repository);

      publishUseCase = PublishVerifiedNoteUseCase(repository);

      draft = const UploadDraftEntity(
        draftId: 'draft_1',
        courseId: 'course_comp301',
        courseCode: 'COMP301',
        title: 'Week 4 Lecture Notes',
        weekLabel: 'Week 4',
        ownerId: 'user_student_a',
        ownerName: 'Student A',
        ownerEmail: 'student.a@rota.edu.tr',
        filePath: 'lecture.jpg',
        fileName: 'lecture.jpg',
        extension: 'jpg',
        fileSizeBytes: 1048576,
        fileType: NoteFileType.handwrittenImage,
      );
    });

    tearDown(() async {
      await hiveService.closeAllBoxes();

      if (await tempDirectory.exists()) {
        await tempDirectory.delete(recursive: true);
      }
    });

    test('Valid English OCR passes pipeline and publishes to Hive', () async {
      final pipeline = await executePipeline(englishText);

      expect(pipeline.languageStatus, LanguageFilterStatus.validEnglish);
      expect(pipeline.detectedLanguageCode, 'en');
      expect(pipeline.languageConfidence, greaterThanOrEqualTo(0.65));
      expect(pipeline.isEnglishValid, isTrue);
      expect(pipeline.isBlockedByLanguageGate, isFalse);
      expect(pipeline.extractedOcrText, englishText);
      expect(hiveService.notesBox.isEmpty, isTrue);
      expect(storedCourseNoteCount(), 0);

      final result = await publishUseCase(
        pipelineResult: pipeline,
        finalReviewedOcrText: englishText,
      );

      expect(result.isRight, isTrue);

      final note = result.rightOrNull!;

      expect(note.ocrText, englishText);
      expect(note.languageStatus, LanguageFilterStatus.validEnglish);
      expect(note.detectedLanguageCode, 'en');
      expect(note.ownerId, draft.ownerId);
      expect(note.courseId, draft.courseId);
      expect(note.appliedObjectionPatchesCount, 0);

      expect(hiveService.notesBox.length, 1);
      expect(storedCourseNoteCount(), 1);

      final storedNote = NoteModel.fromMap(
        hiveService.notesBox.get(note.id) as Map<dynamic, dynamic>,
      );

      expect(storedNote.id, note.id);
      expect(storedNote.ocrText, englishText);
      expect(storedNote.languageStatus, LanguageFilterStatus.validEnglish);
      expect(storedNote.ownerId, draft.ownerId);
    });

    test('Turkish OCR is blocked and cannot be published', () async {
      languageCode = 'tr';

      final pipeline = await executePipeline(turkishText);

      expect(pipeline.languageStatus, LanguageFilterStatus.invalidNonEnglish);
      expect(pipeline.detectedLanguageCode, 'tr');
      expect(pipeline.isEnglishValid, isFalse);
      expect(pipeline.isBlockedByLanguageGate, isTrue);

      final result = await publishUseCase(
        pipelineResult: pipeline,
        finalReviewedOcrText: turkishText,
      );

      expect(result.isLeft, isTrue);
      expect(result.leftOrNull, isA<NonEnglishLanguageFailure>());
      expect(hiveService.notesBox.isEmpty, isTrue);
      expect(storedCourseNoteCount(), 0);
    });

    test('Direct publication of invalid English result fails', () async {
      final invalidPipeline = OcrPipelineResultEntity(
        draft: draft,
        renderedImagePaths: const ['lecture.jpg'],
        totalPagesProcessed: 1,
        extractedOcrText: turkishText,
        detectedLanguageCode: 'tr',
        languageConfidence: 0.95,
        languageStatus: LanguageFilterStatus.invalidNonEnglish,
        verdictReasonMessage: 'Non-English content detected.',
      );

      final result = await publishUseCase(
        pipelineResult: invalidPipeline,
        finalReviewedOcrText: turkishText,
      );

      expect(result.isLeft, isTrue);
      expect(result.leftOrNull, isA<NonEnglishLanguageFailure>());
      expect(hiveService.notesBox.isEmpty, isTrue);
      expect(storedCourseNoteCount(), 0);
    });

    test('Insufficient OCR text cannot be published', () async {
      final pipeline = await executePipeline('Page 1');

      expect(pipeline.languageStatus, LanguageFilterStatus.insufficientText);
      expect(pipeline.isEnglishValid, isFalse);
      expect(pipeline.isBlockedByLanguageGate, isTrue);

      final result = await publishUseCase(
        pipelineResult: pipeline,
        finalReviewedOcrText: 'Page 1',
      );

      expect(result.isLeft, isTrue);
      expect(result.leftOrNull, isA<NonEnglishLanguageFailure>());
      expect(hiveService.notesBox.isEmpty, isTrue);
      expect(storedCourseNoteCount(), 0);
      expect(identificationCalls, 0);
    });

    test('Edited non-English OCR is rechecked and blocked', () async {
      final pipeline = await executePipeline(englishText);

      expect(pipeline.isEnglishValid, isTrue);

      final callsBeforePublication = identificationCalls;

      languageCode = 'tr';

      final result = await publishUseCase(
        pipelineResult: pipeline,
        finalReviewedOcrText: turkishText,
      );

      expect(result.isLeft, isTrue);
      expect(result.leftOrNull, isA<NonEnglishLanguageFailure>());
      expect(identificationCalls, greaterThan(callsBeforePublication));
      expect(hiveService.notesBox.isEmpty, isTrue);
      expect(storedCourseNoteCount(), 0);
    });

    test('Reviewed OCR shorter than 20 characters is rejected', () async {
      final pipeline = await executePipeline(englishText);

      expect(pipeline.isEnglishValid, isTrue);

      final result = await publishUseCase(
        pipelineResult: pipeline,
        finalReviewedOcrText: 'Page 1',
      );

      expect(result.isLeft, isTrue);
      expect(result.leftOrNull, isA<ValidationFailure>());
      expect(hiveService.notesBox.isEmpty, isTrue);
      expect(storedCourseNoteCount(), 0);
    });

    test('Low-confidence English OCR cannot be published', () async {
      confidence = 0.64;

      final pipeline = await executePipeline(englishText);

      expect(pipeline.languageStatus, LanguageFilterStatus.invalidNonEnglish);
      expect(pipeline.isEnglishValid, isFalse);

      final result = await publishUseCase(
        pipelineResult: pipeline,
        finalReviewedOcrText: englishText,
      );

      expect(result.isLeft, isTrue);
      expect(result.leftOrNull, isA<NonEnglishLanguageFailure>());
      expect(hiveService.notesBox.isEmpty, isTrue);
      expect(storedCourseNoteCount(), 0);
    });
  });
}
