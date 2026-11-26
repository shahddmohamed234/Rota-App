/*
 * ============================================================================
 * FILE: lib/features/objections/presentation/widgets/text_diff_previes_box.dart
 * OWNER: Developer 2 (UI/UX & Design Lead)
 * PHASE: Phase 2 — Local Data Layer, Cubits, Feature Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Renders the visual side-by-side / stacked red-vs-green OCR text diff preview
 * card on `ObjectionReviewDetailPage` and `SubmitObjectionPage`, showing the
 * erroneous OCR snippet in red (`AppColors.diffRemovedBg`), the proposed
 * correction in green (`AppColors.diffAddedBg`), and surrounding note context
 * computed via `TextPatchHelper.buildDiffPreview`.
 * (Note: Keep exact filename `text_diff_previes_box.dart` as committed in repo.)
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/constants/app_colors.dart`
 * - `lib/core/constants/app_dimensions.dart`
 * - `lib/core/utils/text_patch_helper.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 4 (Human-in-the-Loop OCR Objections & Automatic Patch Preview):
 *   Shows the Note Owner and reviewers the exact before-and-after effect that
 *   approving the objection will have on the note's searchable `ocrText`.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class TextDiffPreviewBox extends StatelessWidget`:
 *    - Properties:
 *      - `final String fullNoteOcrText;`
 *      - `final String erroneousSnippet;`
 *      - `final String proposedCorrection;`
 *      - `final bool isAlreadyPatched;`
 * 2. Layout:
 *    - Rounded card with header `"OCR Patch Diff Comparison"`.
 *    - Block 1 ("Erroneous OCR Snippet — Before"): red background (`AppColors.diffRemovedBg`), minus icon (`Icons.remove_circle_outline`), strikethrough monospace/serif text of `erroneousSnippet`.
 *    - Block 2 ("Proposed Correction — After Patch"): green background (`AppColors.diffAddedBg`), plus icon (`Icons.add_circle_outline`), bold green text of `proposedCorrection`.
 *    - Block 3 ("In-Context Note OCR Preview"): uses `TextPatchHelper.buildDiffPreview(...)` to render `RichText` showing surrounding paragraph text with the highlighted replacement inline.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `TextDiffPreviewBox` rendering Before (red), After (green), and in-context `RichText` preview.
 * ============================================================================
 */
