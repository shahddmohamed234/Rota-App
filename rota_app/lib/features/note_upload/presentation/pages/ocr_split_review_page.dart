/*
 * ============================================================================
 * FILE: lib/features/note_upload/presentation/pages/ocr_split_review_page.dart
 * OWNER: Developer 6 (Feature Screens & QA Lead)
 * PHASE: Phase 3 — Screens & App Wiring
 * ============================================================================
 *
 * PURPOSE:
 * Displays the Split-View OCR review screen (`SplitViewComparatorCard`) for a
 * note that passed the English Language Filter Gate, allowing the student to
 * compare their original Handwritten Image / `pdfx`-rendered PDF pages against
 * the extracted English OCR text, make final edits, and publish the note to Hive.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/constants/app_colors.dart`
 * - `lib/core/constants/app_dimensions.dart`
 * - `lib/core/router/route_names.dart`
 * - `lib/core/widgets/rota_primary_button.dart`
 * - `lib/features/note_upload/presentation/cubit/note_upload_cubit.dart`
 * - `lib/features/note_upload/presentation/cubit/note_upload_state.dart`
 * - `lib/features/note_upload/presentation/widgets/split_view_comparator_card.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rules 2, 3, 5: Ensures the student can inspect the rendered image/PDF pages
 *   and verify the extracted English OCR text before persisting a canonical
 *   `NoteEntity` into `HiveBoxes.notesBox`.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class OcrSplitReviewPage extends StatefulWidget`:
 *    - Initializes `late final TextEditingController _ocrController` with `context.read<NoteUploadCubit>().state.editableOcrText`.
 * 2. `BlocConsumer<NoteUploadCubit, NoteUploadState>`:
 *    - Listener:
 *      - When `state.status == NoteUploadStepStatus.publishSuccess`, navigates via `context.go(RouteNames.uploadSuccessPath)`.
 *      - When `state.status == NoteUploadStepStatus.error`, displays error `SnackBar`.
 *    - Builder:
 *      - `AppBar` with title `'Split-View OCR Review'` and green `'EN Verified'` badge.
 *      - `Expanded(child: SplitViewComparatorCard(pipelineResult: state.pipelineResult!, ocrTextController: _ocrController, onOcrTextChanged: cubit.updateReviewedOcrText))`.
 *      - Bottom Bar with `RotaPrimaryButton(label: 'Publish Verified English Note', isLoading: state.status == NoteUploadStepStatus.publishing, onPressed: cubit.publishVerifiedNote)`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `OcrSplitReviewPage` embedding `SplitViewComparatorCard` and publishing via `NoteUploadCubit.publishVerifiedNote()`.
 * ============================================================================
 */
