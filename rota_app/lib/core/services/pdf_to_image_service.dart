/*
 * ============================================================================
 * FILE: lib/core/services/pdf_to_image_service.dart
 * OWNER: Developer 3 (Local Persistence & On-Device ML/OCR Lead)
 * PHASE: Phase 1 — Core Services, DTOs, Utils, Shared Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Uses `pdfx` (`PdfDocument.openFile`) to rasterize `.pdf` lecture note pages
 * into temporary high-resolution PNG files on disk so they can be fed into
 * Google ML Kit Text Recognition (`OcrEngineService`) and displayed in the
 * Split-View Comparator.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/config/app_config.dart`
 * - `lib/core/error/exceptions.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 2 (Dual File Format & 20 MB Cap): Google ML Kit Text Recognition only
 *   accepts raster image inputs (`InputImage`). Therefore, all uploaded `.pdf`
 *   files (<= 20 MB) MUST be rendered page-by-page to images via `pdfx` before
 *   entering the ML Kit OCR and Language ID pipeline.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class PdfToImageService`:
 *    - Method `Future<List<String>> renderPdfToImagePaths(String pdfFilePath, {void Function(int currentPage, int totalPages)? onPageRendered}) async`:
 *      - Step 1: Open the PDF document via `final PdfDocument doc = await PdfDocument.openFile(pdfFilePath);`.
 *      - Step 2: Determine `final int pagesCount = doc.pagesCount.clamp(1, AppConfig.maxPdfPagesToProcess);`.
 *      - Step 3: Loop `pageIndex` from `1` to `pagesCount` (1-based indexing in `pdfx`):
 *        - `final PdfPage page = await doc.getPage(pageIndex);`
 *        - Render with high-DPI scale (`page.width * AppConfig.pdfRenderScale`, `page.height * AppConfig.pdfRenderScale`, format: `PdfPageImageFormat.png`).
 *        - Write `pageImage.bytes` to a temporary file in system temp directory (`rota_pdf_page_${timestamp}_$pageIndex.png`).
 *        - Always call `await page.close();` inside a `finally` block.
 *        - Trigger `onPageRendered?.call(pageIndex, pagesCount);`.
 *      - Step 4: Call `await doc.close();` in an outer `finally` block.
 *      - Step 5: Return the ordered `List<String>` of rendered image file paths.
 *      - Catch any errors and throw `PdfRenderException('Failed to convert PDF pages to images: $e')`.
 *    - Method `Future<void> cleanupRenderedImages(List<String> tempImagePaths) async` to delete temporary files when a draft is discarded.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `renderPdfToImagePaths` using `pdfx` (`PdfDocument.openFile`, `getPage`, `page.render`).
 * - [ ] Ensure every `PdfPage` and `PdfDocument` is closed in `finally` blocks.
 * - [ ] Implement `cleanupRenderedImages` for temporary file cleanup.
 * ============================================================================
 */
