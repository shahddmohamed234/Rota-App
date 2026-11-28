import 'package:google_mlkit_language_id/google_mlkit_language_id.dart';

import '../config/app_config.dart';
import '../enums/language_filter_status.dart';
import '../error/exceptions.dart';

/// Structured Rule 3 verification report produced by [LanguageFilterService].
class LanguageIdentificationVerdict {
  final LanguageFilterStatus status;
  final String detectedLanguageCode;
  final double confidence;
  final String reasonMessage;
  final List<String> flaggedExcerpts;

  /// Creates an immutable [LanguageIdentificationVerdict].
  const LanguageIdentificationVerdict({
    required this.status,
    required this.detectedLanguageCode,
    required this.confidence,
    required this.reasonMessage,
    this.flaggedExcerpts = const <String>[],
  });

  /// Whether the OCR text passed the English-only gate and may be published.
  bool get isEnglishValid => status == LanguageFilterStatus.validEnglish;
}

/// Rule 3 Engine: Wraps on-device Google ML Kit Language Identification to
/// inspect OCR text document-wide and block-by-block before persistence.
class LanguageFilterService {
  static const int _minBlockCharsForCheck = 15;

  final double _confidenceThreshold;
  final Future<List<IdentifiedLanguage>> Function(String text)?
  _customIdentifier;
  LanguageIdentifier? _languageIdentifier;

  /// Creates a [LanguageFilterService] using [AppConfig.minEnglishConfidence]
  /// by default, with an optional test identifier override.
  LanguageFilterService({
    double? confidenceThreshold,
    Future<List<IdentifiedLanguage>> Function(String text)? customIdentifier,
  }) : _confidenceThreshold =
           confidenceThreshold ?? AppConfig.minEnglishConfidence,
       _customIdentifier = customIdentifier;

  LanguageIdentifier get _identifier =>
      _languageIdentifier ??= LanguageIdentifier(
        confidenceThreshold: _confidenceThreshold,
      );

  /// Verifies that [extractedOcrText] is English (`en`) document-wide and
  /// contains no high-confidence non-English blocks.
  Future<LanguageIdentificationVerdict> verifyEnglishText(
    String extractedOcrText,
  ) async {
    final String cleaned = extractedOcrText
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();

    if (cleaned.isEmpty || cleaned.length < AppConfig.minOcrTextCharacters) {
      return const LanguageIdentificationVerdict(
        status: LanguageFilterStatus.insufficientText,
        detectedLanguageCode: 'und',
        confidence: 0.0,
        reasonMessage: 'Extracted text is too short to verify language.',
      );
    }

    try {
      final List<IdentifiedLanguage> docCandidates = await _identify(cleaned);
      final IdentifiedLanguage? topDocCandidate = _pickTopCandidate(
        docCandidates,
      );
      final String docCode = topDocCandidate?.languageTag ?? 'und';
      final double docConfidence = topDocCandidate?.confidence ?? 0.0;

      final List<String> flaggedExcerpts = await _findNonEnglishBlocks(
        extractedOcrText,
      );

      final bool docIsEnglish =
          docCode == AppConfig.requiredLanguageCode &&
          docConfidence >= _confidenceThreshold;

      if (!docIsEnglish) {
        return LanguageIdentificationVerdict(
          status: LanguageFilterStatus.invalidNonEnglish,
          detectedLanguageCode: docCode,
          confidence: docConfidence,
          reasonMessage:
              'Detected non-English or undetermined language ($docCode). Only English notes are accepted.',
          flaggedExcerpts: flaggedExcerpts.isNotEmpty
              ? List<String>.unmodifiable(flaggedExcerpts)
              : List<String>.unmodifiable(<String>[_truncateExcerpt(cleaned)]),
        );
      }

      if (flaggedExcerpts.isNotEmpty) {
        return LanguageIdentificationVerdict(
          status: LanguageFilterStatus.invalidNonEnglish,
          detectedLanguageCode: 'mixed',
          confidence: docConfidence,
          reasonMessage:
              'Non-English passages detected in the note. Only English notes are accepted.',
          flaggedExcerpts: List<String>.unmodifiable(flaggedExcerpts),
        );
      }

      return LanguageIdentificationVerdict(
        status: LanguageFilterStatus.validEnglish,
        detectedLanguageCode: AppConfig.requiredLanguageCode,
        confidence: docConfidence,
        reasonMessage: 'Verified English lecture note.',
      );
    } catch (error) {
      throw OcrProcessingException(
        'Failed to identify note language: $error',
      );
    }
  }

  Future<List<IdentifiedLanguage>> _identify(String text) {
    if (_customIdentifier != null) {
      return _customIdentifier(text);
    }
    return _identifier.identifyPossibleLanguages(text);
  }

  Future<List<String>> _findNonEnglishBlocks(String rawText) async {
    final List<String> blocks = rawText
        .split(RegExp(r'\r?\n+'))
        .map((String block) => block.trim())
        .where(
          (String block) =>
              block.length >= _minBlockCharsForCheck &&
              block != '--- Page Break ---',
        )
        .toList(growable: false);

    final List<String> flagged = <String>[];
    for (final String block in blocks) {
      final List<IdentifiedLanguage> candidates = await _identify(block);
      final IdentifiedLanguage? top = _pickTopCandidate(candidates);
      if (top == null) {
        continue;
      }
      final bool isForeignBlock =
          top.languageTag != AppConfig.requiredLanguageCode &&
          top.languageTag != 'und' &&
          top.confidence >= _confidenceThreshold;
      if (isForeignBlock) {
        flagged.add(_truncateExcerpt(block));
      }
    }
    return flagged;
  }

  IdentifiedLanguage? _pickTopCandidate(List<IdentifiedLanguage> candidates) {
    if (candidates.isEmpty) {
      return null;
    }
    IdentifiedLanguage top = candidates.first;
    for (final IdentifiedLanguage candidate in candidates.skip(1)) {
      if (candidate.confidence > top.confidence) {
        top = candidate;
      }
    }
    return top;
  }

  String _truncateExcerpt(String text) {
    const int maxExcerptLength = 120;
    if (text.length <= maxExcerptLength) {
      return text;
    }
    return '${text.substring(0, maxExcerptLength)}...';
  }

  /// Releases native ML Kit [LanguageIdentifier] resources.
  Future<void> dispose() async {
    if (_languageIdentifier != null) {
      await _languageIdentifier!.close();
      _languageIdentifier = null;
    }
  }
}
