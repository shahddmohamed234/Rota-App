/*
 * ============================================================================
 * FILE: lib/features/note_upload/presentation/pages/upload_sucess_page.dart
 * OWNER: Developer 6 (Feature Screens & QA Lead)
 * PHASE: Phase 3 — Screens & App Wiring
 * ============================================================================
 *
 * PURPOSE:
 * Displays the post-publication confirmation screen (`UploadedNoteSummaryCard`)
 * after a verified English lecture note has been saved to Hive, offering
 * actions to open the note in the Split-View Reader or upload another note.
 * (Note: Keep exact filename `upload_sucess_page.dart` as committed in repo.)
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/constants/app_colors.dart`
 * - `lib/core/constants/app_dimensions.dart`
 * - `lib/core/router/route_names.dart`
 * - `lib/core/widgets/rota_primary_button.dart`
 * - `lib/core/widgets/rota_wave_header.dart`
 * - `lib/features/note_upload/presentation/cubit/note_upload_cubit.dart`
 * - `lib/features/note_upload/presentation/cubit/note_upload_state.dart`
 * - `lib/features/note_upload/presentation/widgets/uploaded_note_summary_card.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rules 2, 3, 5: Confirms the published `NoteEntity` is stored locally in
 *   Hive and immediately searchable via full-text OCR search.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class UploadSuccessPage extends StatelessWidget`:
 *    - Reads `state.publishedNote` from `NoteUploadCubit`.
 * 2. UI Layout:
 *    - `RotaWaveHeader(title: 'Note Published!', subtitle: 'Indexed in ROTA offline OCR library')`
 *    - Large green checkmark badge + `UploadedNoteSummaryCard(note: state.publishedNote!)`.
 *    - Primary CTA: `RotaPrimaryButton(label: 'Open Note in Reader', onPressed: () { final id = state.publishedNote!.id; context.read<NoteUploadCubit>().resetForAnotherNote(); context.go('/courses/note/$id'); })`
 *    - Secondary Outlined CTA: `RotaPrimaryButton(label: 'Upload Another Note', isOutlined: true, onPressed: () { context.read<NoteUploadCubit>().resetForAnotherNote(); context.go(RouteNames.uploadPath); })`
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `UploadSuccessPage` displaying `UploadedNoteSummaryCard` and navigation actions.
 * ============================================================================
 */
