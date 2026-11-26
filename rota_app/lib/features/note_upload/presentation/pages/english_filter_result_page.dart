/*
 * ============================================================================
 * FILE: lib/features/note_upload/presentation/pages/english_filter_result_page.dart
 * OWNER: Developer 6 (Feature Screens & QA Lead)
 * PHASE: Phase 3 — Screens & App Wiring
 * ============================================================================
 *
 * PURPOSE:
 * Enforces **Business Rule 3 (On-Device English Language Filter Gate)** in the
 * UI: displays `EnglishFilterStatusBannerCard` and either:
 * - **Blocks** non-English notes on the `"Not Valid"` screen with an `"Upload Another Note"`
 *   button that resets the draft and returns to `UploadNotePage`, OR
 * - **Permits** verified English (`en`) notes to proceed to `OcrSplitReviewPage`.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/constants/app_colors.dart`
 * - `lib/core/constants/app_dimensions.dart`
 * - `lib/core/constants/app_strings.dart`
 * - `lib/core/router/route_names.dart`
 * - `lib/core/widgets/rota_primary_button.dart`
 * - `lib/core/widgets/rota_wave_header.dart`
 * - `lib/features/note_upload/presentation/cubit/note_upload_cubit.dart`
 * - `lib/features/note_upload/presentation/cubit/note_upload_state.dart`
 * - `lib/features/note_upload/presentation/widgets/english_filter_status_banner_card.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 3 (On-Device English Language Filter Gate):
 *   - When `pipelineResult.isEnglishValid == false` (`LanguageFilterStatus.invalidNonEnglish`
 *     or `insufficientText`), there is NO button to bypass or publish the note.
 *     The only available action is `"Upload Another Note"`, which calls
 *     `cubit.resetForAnotherNote()` and navigates back to `RouteNames.uploadPath`.
 *   - When `pipelineResult.isEnglishValid == true`, displays the primary button
 *     `"Review OCR in Split-View"` navigating to `RouteNames.ocrSplitReviewPath`.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class EnglishFilterResultPage extends StatelessWidget`:
 *    - Reads `NoteUploadState` via `BlocBuilder<NoteUploadCubit, NoteUploadState>`.
 * 2. UI Layout:
 *    - `RotaWaveHeader` titled `'Language Gate Verdict'`.
 *    - `EnglishFilterStatusBannerCard(result: state.pipelineResult!)`.
 *    - Conditional Bottom Action Section:
 *      - If `state.pipelineResult!.isEnglishValid`:
 *        - `RotaPrimaryButton(label: AppStrings.btnProceedToSplitReview, icon: Icons.vertical_split_rounded, backgroundColor: AppColors.successGreen, onPressed: () => context.push(RouteNames.ocrSplitReviewPath))`
 *      - If `!state.pipelineResult!.isEnglishValid` ("Not Valid" blocking gate):
 *        - Red warning notice box reiterating Rule 3 (`AppStrings.languageInvalidMessage`).
 *        - `RotaPrimaryButton(label: AppStrings.btnUploadAnotherNote, icon: Icons.refresh_rounded, backgroundColor: AppColors.primaryNavy, onPressed: () { context.read<NoteUploadCubit>().resetForAnotherNote(); context.go(RouteNames.uploadPath); })`
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `EnglishFilterResultPage` enforcing the hard Rule 3 block for non-English notes.
 * - [ ] Connect `"Review OCR in Split-View"` for valid English notes and `"Upload Another Note"` for blocked notes.
 * ============================================================================
 */
