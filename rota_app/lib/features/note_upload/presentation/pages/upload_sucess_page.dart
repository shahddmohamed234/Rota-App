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

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/enums/language_filter_status.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/widgets/rota_primary_button.dart';
import '../../../../core/widgets/rota_wave_header.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../cubit/note_upload_cubit.dart';
import '../cubit/note_upload_state.dart';
import '../widgets/uploaded_note_summary_card.dart';

class UploadSuccessPage extends StatelessWidget {
  const UploadSuccessPage({super.key});

  bool _hasConfirmedPublication(BuildContext context, NoteUploadState state) {
    final note = state.publishedNote;
    final user = context.read<AuthCubit>().state.currentUser;

    return state.status == NoteUploadStepStatus.publishSuccess &&
        note != null &&
        user != null &&
        note.ownerId == user.id &&
        note.languageStatus == LanguageFilterStatus.validEnglish &&
        note.detectedLanguageCode == 'en';
  }

  void _uploadAnotherNote(BuildContext context) {
    final cubit = context.read<NoteUploadCubit>();

    if (cubit.state.status == NoteUploadStepStatus.publishing ||
        cubit.state.status == NoteUploadStepStatus.processingOcr) {
      return;
    }

    cubit.resetForAnotherNote();
    context.go(RouteNames.uploadPath);
  }

  void _openPublishedNote(BuildContext context) {
    final cubit = context.read<NoteUploadCubit>();
    final state = cubit.state;

    if (!_hasConfirmedPublication(context, state)) {
      return;
    }

    final noteId = state.publishedNote!.id;

    cubit.resetForAnotherNote();

    context.go(RouteNames.noteReader(noteId));
  }

  Widget _buildPublicationBadge() {
    return Container(
      width: 100,
      height: 100,
      decoration: const BoxDecoration(
        color: AppColors.successGreen,
        shape: BoxShape.circle,
      ),
      child: const Icon(
        Icons.check_rounded,
        color: AppColors.textOnNavy,
        size: 64,
      ),
    );
  }

  Widget _buildUnavailableView(BuildContext context, NoteUploadState state) {
    final isProcessing =
        state.status == NoteUploadStepStatus.publishing ||
        state.status == NoteUploadStepStatus.processingOcr;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const RotaWaveHeader(
          title: 'Publication Unavailable',
          subtitle: 'ROTA offline OCR library',
        ),
        Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              if (isProcessing)
                const CircularProgressIndicator()
              else
                const Icon(
                  Icons.info_outline_rounded,
                  color: AppColors.warningAmber,
                  size: 56,
                ),
              const SizedBox(height: 20),
              Text(
                isProcessing
                    ? 'Please wait until processing is complete.'
                    : 'No confirmed publication is available '
                          'for your account.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 24),
              if (!isProcessing)
                RotaPrimaryButton(
                  label: 'Return to Upload',
                  icon: Icons.arrow_back_rounded,
                  onPressed: () => context.go(RouteNames.uploadPath),
                ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    context.watch<AuthCubit>();

    return BlocBuilder<NoteUploadCubit, NoteUploadState>(
      builder: (context, state) {
        final hasConfirmedPublication = _hasConfirmedPublication(
          context,
          state,
        );

        return Scaffold(
          backgroundColor: AppColors.scaffoldBackground,
          body: SafeArea(
            child: SingleChildScrollView(
              child: !hasConfirmedPublication
                  ? _buildUnavailableView(context, state)
                  : Column(
                      children: [
                        const RotaWaveHeader(
                          title: 'Note Published!',
                          subtitle: 'Indexed in ROTA offline OCR library',
                        ),
                        Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Center(child: _buildPublicationBadge()),
                              const SizedBox(height: 20),
                              const Text(
                                'Note Successfully Published',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primaryNavy,
                                ),
                              ),
                              const SizedBox(height: 12),
                              const Text(
                                'Your verified English lecture note '
                                'is now available in the ROTA library '
                                'and can be found through full-text '
                                'OCR search.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 24),
                              UploadedNoteSummaryCard(
                                note: state.publishedNote!,
                              ),
                              const SizedBox(height: 24),
                              RotaPrimaryButton(
                                label: 'Open Note in Reader',
                                icon: Icons.menu_book_outlined,
                                onPressed: () => _openPublishedNote(context),
                              ),
                              const SizedBox(height: 12),
                              RotaPrimaryButton(
                                label: 'Upload Another Note',
                                icon: Icons.refresh_rounded,
                                isOutlined: true,
                                onPressed: () => _uploadAnotherNote(context),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        );
      },
    );
  }
}
