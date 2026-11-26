/*
 * ============================================================================
 * FILE: lib/features/note_upload/presentation/widgets/split_view_comparator_card.dart
 * OWNER: Developer 2 (UI/UX & Design Lead)
 * PHASE: Phase 2 — Local Data Layer, Cubits, Feature Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Renders the pre-publication Split-View Comparator on `OcrSplitReviewPage`,
 * placing the original Handwritten Image / `pdfx`-rendered PDF pages in the top
 * zoomable pane and an editable `TextFormField` containing the verified English
 * OCR text in the bottom pane so the uploading student can fix any minor OCR
 * artifacts before publishing.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/constants/app_colors.dart`
 * - `lib/core/constants/app_dimensions.dart`
 * - `lib/features/note_upload/domain/entities/ocr_pipeline_result_entity.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 2 & Rule 3: Only accessible after a note passes the English Language
 *   Filter Gate (`LanguageFilterStatus.validEnglish`). Displays the rasterized
 *   PDF pages or handwritten image side-by-side / top-and-bottom with the
 *   editable English OCR text.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class SplitViewComparatorCard extends StatefulWidget`:
 *    - Properties:
 *      - `final OcrPipelineResultEntity pipelineResult;`
 *      - `final TextEditingController ocrTextController;`
 *      - `final ValueChanged<String> onOcrTextChanged;`
 * 2. Layout:
 *    - Top Pane ("Original Source Document / Rendered PDF Page"):
 *      - Page navigation bar (`Page 1 of N`) if `pipelineResult.renderedImagePaths.length > 1`.
 *      - `InteractiveViewer` rendering the local image file (or a rich preview card with file metadata when testing with simulated sample drafts).
 *    - Divider bar with `"Split-View OCR Verification • Edit text below before publishing"`.
 *    - Bottom Pane ("Extracted English OCR Text (Editable)"):
 *      - Multi-line `TextFormField` bound to `ocrTextController` and `onChanged: onOcrTextChanged`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `SplitViewComparatorCard` with zoomable top image/PDF page pane and editable bottom OCR text pane.
 * ============================================================================
 */
