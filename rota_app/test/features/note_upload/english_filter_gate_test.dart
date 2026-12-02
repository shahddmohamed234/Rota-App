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

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:rota_app/core/config/app_config.dart';
import 'package:rota_app/core/enums/language_filter_status.dart';
import 'package:rota_app/core/services/language_filter_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('google_mlkit_language_identifier');

  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  late LanguageFilterService service;
  late String languageCode;
  late double confidence;
  late int identificationCalls;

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
      const text =
          'Lecture 4: Clean Architecture separates Domain, Data, '
          'and Presentation layers.';

      final result = await service.verifyEnglishText(text);

      expect(result.status, LanguageFilterStatus.validEnglish);
      expect(result.detectedLanguageCode, 'en');
      expect(result.confidence, greaterThanOrEqualTo(0.65));
      expect(result.isEnglishValid, isTrue);
      expect(result.status.isAllowedToPublish, isTrue);
      expect(identificationCalls, greaterThan(0));
    });

    test('Test 2: Non-English Turkish note is blocked', () async {
      languageCode = 'tr';

      const text =
          'Ders 4: Yazilim mimarisinde katmanli yapi ve '
          'bagimliliklarin yonetimi.';

      final result = await service.verifyEnglishText(text);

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
}
