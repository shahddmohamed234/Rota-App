import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:pdfx/pdfx.dart';

import '../config/app_config.dart';
import '../error/exceptions.dart';

/// Rasterizes uploaded PDF documents page-by-page into high-contrast temporary
/// PNG files via `pdfx` for Google ML Kit OCR, and cleans up temporary buffers
/// after extraction.
class PdfToImageService {
  final Future<Directory> Function() _tempDirectoryProvider;

  /// Creates a [PdfToImageService] with an optional temporary directory provider.
  PdfToImageService({
    Future<Directory> Function()? tempDirectoryProvider,
  }) : _tempDirectoryProvider = tempDirectoryProvider ?? getTemporaryDirectory;

  /// Renders pages `1..N` (capped by [AppConfig.maxPdfPagesToProcess]) of
  /// [pdfFilePath] into high-resolution PNG files and returns their paths.
  Future<List<String>> renderPdfToImagePaths(
    String pdfFilePath, {
    void Function(int currentPage, int totalPages)? onPageRendered,
  }) async {
    PdfDocument? document;
    final List<String> renderedPaths = <String>[];

    try {
      final File pdfFile = File(pdfFilePath);
      if (!await pdfFile.exists()) {
        throw PdfenderException('PDF file not found at path: $pdfFilePath');
      }

      document = await PdfDocument.openFile(pdfFilePath);
      if (document.pagesCount <= 0) {
        throw const PdfenderException('PDF document contains zero pages.');
      }

      final int pagesCount = document.pagesCount.clamp(
        1,
        AppConfig.maxPdfPagesToProcess,
      );
      final Directory tempDir = await _tempDirectoryProvider();
      final int batchTimestamp = DateTime.now().microsecondsSinceEpoch;

      for (int pageIndex = 1; pageIndex <= pagesCount; pageIndex++) {
        PdfPage? page;
        try {
          page = await document.getPage(pageIndex);
          final PdfPageImage? pageImage = await page.render(
            width: page.width * AppConfig.pdfRenderScale,
            height: page.height * AppConfig.pdfRenderScale,
            format: PdfPageImageFormat.png,
            backgroundColor: '#FFFFFF',
          );

          if (pageImage == null || pageImage.bytes.isEmpty) {
            throw PdfenderException(
              'Rendered image was empty for PDF page $pageIndex.',
            );
          }

          final String outputPath =
              '${tempDir.path}${Platform.pathSeparator}'
              'rota_pdf_page_${batchTimestamp}_$pageIndex.png';
          final File outputFile = File(outputPath);
          await outputFile.writeAsBytes(pageImage.bytes, flush: true);

          renderedPaths.add(outputFile.path);
          onPageRendered?.call(pageIndex, pagesCount);
        } finally {
          await page?.close();
        }
      }

      return renderedPaths;
    } on PdfenderException {
      await cleanupRenderedImages(renderedPaths);
      rethrow;
    } catch (error) {
      await cleanupRenderedImages(renderedPaths);
      throw PdfenderException(
        'Failed to convert PDF pages to images: $error',
      );
    } finally {
      await document?.close();
    }
  }

  /// Deletes temporary rendered PNG files after OCR extraction or cancellation.
  Future<void> cleanupRenderedImages(List<String> tempImagePaths) async {
    for (final String path in tempImagePaths) {
      try {
        final File file = File(path);
        if (await file.exists()) {
          await file.delete();
        }
      } catch (_) {
        // Best-effort cleanup of temporary page buffers.
      }
    }
  }
}
