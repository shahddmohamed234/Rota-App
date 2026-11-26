/*
 * ============================================================================
 * FILE: lib/core/services/ocr_engine_service.dart
 * OWNER: Developer 3 (Local Persistence & On-Device ML/OCR Lead)
 * PHASE: Phase 1 — Core Services, DTOs, Utils, Shared Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Executes on-device Optical Character Recognition (OCR) using Google ML Kit
 * Text Recognition (`google_mlkit_text_recognition`) on one or more local image
 * files (either a directly uploaded handwritten image or sequential page images
 * rendered from a PDF via `PdfToImageService`).
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/error/exceptions.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Constraint 3 & Rule 2 (On-Device AI & Dual File Format Pipeline): Processes
 *   handwritten images (`.jpg`, `.jpeg`, `.png`) and rasterized PDF pages
 *   100% offline on the device using `TextRecognizer(script: TextRecognitionScript.latin)`.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Define value class `class OcrExtractionOutput`:
 *    - `final String fullExtractedText;`
 *    - `final List<String> pageTexts;`
 *    - `final int totalPagesProcessed;`
 *    - `final int totalCharacterCount;`
 * 2. Create `class OcrEngineService`:
 *    - Holds lazily initialized `TextRecognizer` instance (`TextRecognitionScript.latin`).
 *    - Supports an optional progress callback `void Function(int currentPage, int totalPages)? onPageProgress`.
 *    - Method `Future<OcrExtractionOutput> extractTextFromImages(List<String> imagePaths, {void Function(int current, int total)? onProgress}) async`:
 *      - Validates `imagePaths.isNotEmpty`; otherwise throws `OcrProcessingException('No image pages provided for OCR.')`.
 *      - Iterates through `imagePaths` sequentially:
 *        - Creates `InputImage.fromFilePath(path)`.
 *        - Calls `final RecognizedText recognized = await _textRecognizer.processImage(inputImage);`.
 *        - Appends `recognized.text.trim()` to `pageTexts` and invokes `onProgress?.call(index + 1, imagePaths.length)`.
 *      - Joins non-empty `pageTexts` with `'\n\n--- Page Break ---\n\n'` (or single page text if 1 page).
 *      - Returns `OcrExtractionOutput`.
 *    - Method `Future<void> dispose() async`:
 *      - Calls `await _textRecognizer.close()` to prevent native memory leaks.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Define `OcrExtractionOutput` class.
 * - [ ] Implement `extractTextFromImages` with multi-page aggregation and progress reporting.
 * - [ ] Implement `dispose()` to close `TextRecognizer`.
 * ============================================================================
 */
