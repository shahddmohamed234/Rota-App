/*
 * ============================================================================
 * FILE: lib/features/note_upload/presentation/widgets/english_filter_status_banner_card.dart
 * OWNER: Developer 2 (UI/UX & Design Lead)
 * PHASE: Phase 2 — Local Data Layer, Cubits, Feature Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Renders the prominent visual verdict card on `EnglishFilterResultPage`
 * displaying whether Google ML Kit Language ID passed (`English Valid` in
 * semantic green) or blocked (`Not Valid — Non-English Note` in semantic red)
 * the uploaded lecture note.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/constants/app_colors.dart`
 * - `lib/core/constants/app_dimensions.dart`
 * - `lib/core/constants/app_strings.dart`
 * - `lib/features/note_upload/domain/entities/ocr_pipeline_result_entity.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 3 (On-Device English Language Filter Gate): Clearly displays the
 *   detected ISO language code (e.g., `'en'` vs `'tr'`), confidence percentage,
 *   extracted OCR snippet preview, and why the note was approved or blocked.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class EnglishFilterStatusBannerCard extends StatelessWidget`:
 *    - Property: `final OcrPipelineResultEntity result;`
 * 2. Layout:
 *    - Rounded card with top colored status header (`AppColors.successGreen` when
 *      `result.isEnglishValid`, `AppColors.errorRed` when blocked).
 *    - Large status icon (`Icons.verified_rounded` vs `Icons.g_translate_rounded` / `Icons.block_rounded`).
 *    - Title: `result.isEnglishValid ? AppStrings.languageValidTitle : AppStrings.languageInvalidTitle`.
 *    - Metadata pills: `"Detected Language: ${result.detectedLanguageCode.toUpperCase()}"`,
 *      `"Confidence: ${(result.languageConfidence * 100).toStringAsFixed(0)}%"`,
 *      `"Pages Processed: ${result.totalPagesProcessed}"`.
 *    - Explanation message (`result.verdictReasonMessage`) and 4-line preview box of `result.extractedOcrText`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `EnglishFilterStatusBannerCard` for both `validEnglish` and `invalidNonEnglish` states.
 * ============================================================================
 */
