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

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/widgets/rota_primary_button.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../cubit/note_upload_cubit.dart';
import '../cubit/note_upload_state.dart';
import '../widgets/split_view_comparator_card.dart';

class OcrSplitReviewPage extends StatefulWidget {
  const OcrSplitReviewPage({super.key});

  @override
  State<OcrSplitReviewPage> createState() => _OcrSplitReviewPageState();
}

class _OcrSplitReviewPageState extends State<OcrSplitReviewPage> {
  late final TextEditingController _ocrController;
  late final String? _draftId;

  bool _isPublishing = false;
  bool _hasNavigated = false;

  @override
  void initState() {
    super.initState();

    final state = context.read<NoteUploadCubit>().state;

    _draftId = state.pipelineResult?.draft.draftId;

    _ocrController = TextEditingController(text: state.editableOcrText);
  }

  bool _canReview(NoteUploadState state) {
    final result = state.pipelineResult;
    final user = context.read<AuthCubit>().state.currentUser;

    return result != null &&
        result.isEnglishValid &&
        result.draft.draftId == _draftId &&
        state.currentDraft?.draftId == _draftId &&
        user != null &&
        result.draft.ownerId == user.id &&
        (state.status == NoteUploadStepStatus.englishValid ||
            state.status == NoteUploadStepStatus.publishing ||
            state.status == NoteUploadStepStatus.error);
  }

  void _onOcrTextChanged(String updatedText) {
    final cubit = context.read<NoteUploadCubit>();

    if (!_canReview(cubit.state) ||
        _isPublishing ||
        cubit.state.status == NoteUploadStepStatus.publishing) {
      return;
    }

    cubit.updateReviewedOcrText(updatedText);
  }

  Future<void> _publishNote() async {
    final cubit = context.read<NoteUploadCubit>();

    if (_isPublishing ||
        _hasNavigated ||
        !_canReview(cubit.state) ||
        cubit.state.status == NoteUploadStepStatus.publishing) {
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() => _isPublishing = true);

    try {
      cubit.updateReviewedOcrText(_ocrController.text);
      await cubit.publishVerifiedNote();
    } finally {
      if (mounted) {
        setState(() => _isPublishing = false);
      }
    }
  }

  void _handleState(NoteUploadState state) {
    if (!mounted ||
        _hasNavigated ||
        !_isPublishing ||
        ModalRoute.of(context)?.isCurrent != true) {
      return;
    }

    final user = context.read<AuthCubit>().state.currentUser;

    if (user == null ||
        state.pipelineResult?.draft.ownerId != user.id ||
        state.pipelineResult?.draft.draftId != _draftId) {
      return;
    }

    if (state.status == NoteUploadStepStatus.publishSuccess &&
        state.publishedNote != null) {
      _hasNavigated = true;
      context.go(RouteNames.uploadSuccessPath);
    } else if (state.status == NoteUploadStepStatus.error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            state.errorMessage ??
                'Unable to publish the note. Please try again.',
          ),
          backgroundColor: AppColors.errorRed,
        ),
      );
    }
  }

  Widget _buildVerificationBadge() {
    return const Chip(
      backgroundColor: AppColors.successGreen,
      label: Text(
        'EN Verified',
        style: TextStyle(
          color: AppColors.primaryNavy,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _buildBlockedView() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.block_rounded,
              color: AppColors.errorRed,
              size: 56,
            ),
            const SizedBox(height: 16),
            const Text(
              'OCR Review Unavailable',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const Text(
              'A verified English OCR result belonging '
              'to your account is required before '
              'reviewing or publishing a note.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            RotaPrimaryButton(
              label: 'Return to Upload',
              icon: Icons.arrow_back_rounded,
              onPressed: () => context.go(RouteNames.uploadPath),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _ocrController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    context.watch<AuthCubit>();

    return BlocConsumer<NoteUploadCubit, NoteUploadState>(
      listener: (context, state) => _handleState(state),
      builder: (context, state) {
        final canReview = _canReview(state);

        final isPublishing =
            _isPublishing || state.status == NoteUploadStepStatus.publishing;

        return PopScope(
          canPop: !isPublishing,
          child: Scaffold(
            backgroundColor: AppColors.scaffoldBackground,
            appBar: AppBar(
              backgroundColor: AppColors.primaryNavy,
              foregroundColor: AppColors.textOnNavy,
              automaticallyImplyLeading: !isPublishing,
              title: const Text(
                'Split-View OCR Review',
                style: TextStyle(fontSize: 18),
              ),
              actions: [
                if (canReview)
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: _buildVerificationBadge(),
                  ),
              ],
            ),
            body: SafeArea(
              child: canReview
                  ? Column(
                      children: [
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: AbsorbPointer(
                              absorbing: isPublishing,
                              child: SplitViewComparatorCard(
                                pipelineResult: state.pipelineResult!,
                                ocrTextController: _ocrController,
                                onOcrTextChanged: _onOcrTextChanged,
                              ),
                            ),
                          ),
                        ),
                      ],
                    )
                  : _buildBlockedView(),
            ),
            bottomNavigationBar: canReview
                ? SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            'Reviewed OCR text must remain '
                            'in English before publication.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 12),
                          RotaPrimaryButton(
                            label: 'Publish Verified English Note',
                            backgroundColor: AppColors.successGreen,
                            isLoading: isPublishing,
                            onPressed: isPublishing ? null : _publishNote,
                          ),
                        ],
                      ),
                    ),
                  )
                : null,
          ),
        );
      },
    );
  }
}
