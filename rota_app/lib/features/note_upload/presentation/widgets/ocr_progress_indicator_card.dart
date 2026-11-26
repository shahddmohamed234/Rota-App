/*
 * ============================================================================
 * FILE: lib/features/note_upload/presentation/widgets/ocr_progress_indicator_card.dart
 * OWNER: Developer 2 (UI/UX & Design Lead)
 * PHASE: Phase 2 — Local Data Layer, Cubits, Feature Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Renders the animated 3-stage pipeline progress card on `OcrProcessingPage`
 * visualizing:
 * 1) `pdfx` PDF-to-Image / Handwritten Image preparation,
 * 2) On-device Google ML Kit Text Recognition (OCR), and
 * 3) On-device Google ML Kit English Language Identification gate.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/constants/app_colors.dart`
 * - `lib/core/constants/app_dimensions.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rules 2 & 3 Pipeline Transparency: Visualizes each on-device AI stage and
 *   percentage progress.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class OcrProgressIndicatorCard extends StatelessWidget`:
 *    - Properties:
 *      - `final String stageLabel;`
 *      - `final double progress;` (0.0 to 1.0)
 *      - `final bool isPdfSource;`
 * 2. Layout:
 *    - Rounded white card with circular progress indicator (`progress`), bold
 *      percentage label (`"${(progress * 100).toInt()}%"`), `stageLabel`, and a
 *      3-step checklist showing checkmarks as `progress` crosses `0.33`, `0.66`, and `1.0`:
 *      - Step 1: `isPdfSource ? 'Rasterizing PDF pages to images (pdfx)' : 'Preparing handwritten image'`
 *      - Step 2: `'Extracting text with Google ML Kit OCR'`
 *      - Step 3: `'Verifying English language (ML Kit Language ID)'`
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `OcrProgressIndicatorCard` with 3-step pipeline checklist and progress bar.
 * ============================================================================
 */
