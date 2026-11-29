import 'dart:io';

import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

import '../error/exceptions.dart';

/// Aggregated output produced by [OcrEngineService].
class OcrExtractionOutput {
  final String fullExtractedText;
  final List<String> pageTexts;
  final int totalPagesProcessed;
  final int totalCharacterCount;

  /// Creates an immutable [OcrExtractionOutput].
  const OcrExtractionOutput({
    required this.fullExtractedText,
    required this.pageTexts,
    required this.totalPagesProcessed,
    required this.totalCharacterCount,
  });
}

/// Wraps on-device Google ML Kit Text Recognition (`TextRecognitionScript.latin`)
/// to extract handwritten or printed text from single images or rasterized PDF pages.
class OcrEngineService {
  TextRecognizer? _textRecognizer;
  final Future<String> Function(String imagePath)? _customPageExtractor;

  /// Creates an [OcrEngineService] with an optional test extractor override.
  OcrEngineService({
    Future<String> Function(String imagePath)? customPageExtractor,
  }) : _customPageExtractor = customPageExtractor;

  TextRecognizer get _recognizer => _textRecognizer ??= TextRecognizer(
    script: TextRecognitionScript.latin,
  );

  /// Convenience helper for extracting text from a single image file.
  Future<OcrExtractionOutput> extractTextFromImage(
    String imagePath, {
    void Function(int current, int total)? onProgress,
  }) {
    return extractTextFromImages(
      <String>[imagePath],
      onProgress: onProgress,
    );
  }

  /// Sequentially extracts text from [imagePaths], reporting 1-based page progress.
  Future<OcrExtractionOutput> extractTextFromImages(
    List<String> imagePaths, {
    void Function(int current, int total)? onProgress,
  }) async {
    if (imagePaths.isEmpty) {
      throw const OcrProcessingException(
        'No image pages provided for OCR.',
      );
    }

    try {
      final List<String> pageTexts = <String>[];
      final int totalPages = imagePaths.length;

      for (int index = 0; index < totalPages; index++) {
        final String path = imagePaths[index];
        final String extractedPageText;

        if (_customPageExtractor != null) {
          extractedPageText = (await _customPageExtractor(path)).trim();
        } else {
          final File imageFile = File(path);
          if (!await imageFile.exists()) {
            throw OcrProcessingException(
              'Image file not found for OCR at path: $path',
            );
          }
          final InputImage inputImage = InputImage.fromFilePath(path);
          final RecognizedText recognized = await _recognizer.processImage(
            inputImage,
          );
          extractedPageText = recognized.text.trim();
        }

        pageTexts.add(extractedPageText);
        onProgress?.call(index + 1, totalPages);
      }

      final List<String> nonEmptyPages = pageTexts
          .where((String text) => text.isNotEmpty)
          .toList(growable: false);

      final String fullText = nonEmptyPages.length <= 1
          ? (nonEmptyPages.isEmpty ? '' : nonEmptyPages.first)
          : nonEmptyPages.join('\n\n--- Page Break ---\n\n');

      return OcrExtractionOutput(
        fullExtractedText: fullText,
        pageTexts: List<String>.unmodifiable(pageTexts),
        totalPagesProcessed: totalPages,
        totalCharacterCount: fullText.length,
      );
    } on OcrProcessingException {
      rethrow;
    } catch (error) {
      throw OcrProcessingException(
        'On-device OCR recognition failed: $error',
      );
    }
  }

  /// Releases native ML Kit [TextRecognizer] resources.
  Future<void> dispose() async {
    if (_textRecognizer != null) {
      await _textRecognizer!.close();
      _textRecognizer = null;
    }
  }
}
