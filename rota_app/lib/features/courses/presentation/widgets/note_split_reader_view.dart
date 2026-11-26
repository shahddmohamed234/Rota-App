/*
 * ============================================================================
 * FILE: lib/features/courses/presentation/widgets/note_split_reader_view.dart
 * OWNER: Developer 2 (UI/UX & Design Lead)
 * PHASE: Phase 2 — Local Data Layer, Cubits, Feature Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Renders the dual-pane Split-View Reader on `NoteDetailReaderPage`, allowing
 * students to inspect the original Handwritten Image / rendered PDF pages on top
 * (or side-by-side) and the searchable, selectable English OCR text below, with
 * direct text-selection hook to submit a Human-in-the-Loop OCR Objection.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/constants/app_colors.dart`
 * - `lib/core/constants/app_dimensions.dart`
 * - `lib/features/courses/domain/entities/note_entity.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 2 (Dual File Format): Displays rendered PDF page images (`renderedImagePaths`)
 *   or original handwritten image with pinch-to-zoom (`InteractiveViewer`) and
 *   page switcher.
 * - Rule 4 (Human-in-the-Loop OCR Objections): Provides `SelectableText` for
 *   `note.ocrText` so students can highlight any erroneous OCR snippet and tap
 *   `"Submit OCR Objection"` with that snippet pre-filled.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Define `enum ReaderViewMode { splitView, originalFileOnly, ocrTextOnly }`.
 * 2. Create `class NoteSplitReaderView extends StatefulWidget`:
 *    - Properties:
 *      - `final NoteEntity note;`
 *      - `final String? highlightQuery;`
 *      - `final ValueChanged<String?> onSubmitObjectionWithSnippet;`
 * 3. State & Layout:
 *    - Top view-mode switcher bar (`Split View`, `Original Source`, `OCR Text`) + Page indicator if `note.renderedImagePaths.length > 1`.
 *    - Upper Pane (Original Handwritten Image / Rendered PDF Page):
 *      - Wrapped in `InteractiveViewer`; loads local image file if path exists on disk, or renders a rich styled document page preview placeholder containing the note title, file type (`PDF` / `Handwritten JPG`), and page number for seeded demo notes.
 *    - Lower Pane (Verified English OCR Text):
 *      - Header bar with `"Extracted English OCR Text"`, character count, `"${note.appliedObjectionPatchesCount} Owner-Approved Patches"` badge, and `"Spot a typo? Submit Objection"` action chip.
 *      - `SelectableText(note.ocrText)` tracking `_selectedSnippet` via `onSelectionChanged` so tapping `"Submit OCR Objection"` passes `_selectedSnippet` directly to `onSubmitObjectionWithSnippet`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `NoteSplitReaderView` with `ReaderViewMode` toggle, `InteractiveViewer` source pane, and `SelectableText` OCR pane.
 * - [ ] Pass highlighted/selected OCR text snippet to `onSubmitObjectionWithSnippet`.
 * ============================================================================
 */
