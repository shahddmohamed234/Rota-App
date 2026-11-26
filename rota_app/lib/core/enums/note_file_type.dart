/*
 * ============================================================================
 * FILE: lib/core/enums/note_file_type.dart
 * OWNER: Developer 1 (Team Lead & Core Architecture)
 * PHASE: Phase 0 — Foundation
 * ============================================================================
 *
 * PURPOSE:
 * Distinguishes between the two supported student note source file formats:
 * Handwritten Images (`.jpg`, `.jpeg`, `.png`) and PDF Documents (`.pdf`).
 *
 * DEPENDS ON (Must be ready before implementing):
 * - None (Pure Dart enum)
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 2 (Dual File Format & 20 MB Cap): Determines whether an uploaded file
 *   goes directly into `OcrEngineService` (`handwrittenImage`) or first passes
 *   through `PdfToImageService` via `pdfx` (`pdfDocument`).
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Define `enum NoteFileType`:
 *    - `handwrittenImage` — Represents camera captures or gallery images (`.jpg`, `.jpeg`, `.png`).
 *    - `pdfDocument` — Represents `.pdf` lecture documents that require `pdfx` page rendering.
 * 2. Add properties and helper methods:
 *    - `final String label;` (`'Handwritten Image'`, `'PDF Document'`)
 *    - `final List<String> extensions;`
 *    - `bool get requiresPdfRendering => this == NoteFileType.pdfDocument;`
 *    - `static NoteFileType? fromExtension(String extension)`: normalizes the
 *      extension (lowercase, strips leading dot) and returns `handwrittenImage`
 *      for `jpg`/`jpeg`/`png`, `pdfDocument` for `pdf`, or `null` if unsupported.
 *    - `static NoteFileType fromKey(String key)` for Hive serialization.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Define `NoteFileType` enum with `handwrittenImage` and `pdfDocument`.
 * - [ ] Implement `fromExtension(String ext)` and `fromKey(String key)` factory helpers.
 * ============================================================================
 */
