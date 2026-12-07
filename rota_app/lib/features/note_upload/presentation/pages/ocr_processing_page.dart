/*
 * ============================================================================
 * FILE: lib/features/note_upload/presentation/pages/ocr_processing_page.dart
 * OWNER: Developer 6 (Feature Screens & QA Lead)
 * PHASE: Phase 3 — Screens & App Wiring
 * ============================================================================
 *
 * PURPOSE:
 * Displays the live progress of `NoteUploadCubit.runOcrAndLanguageGate()` using
 * `OcrProgressIndicatorCard` (`pdfx` page rendering -> Google ML Kit Text
 * Recognition -> Google ML Kit Language ID) and automatically transitions to
 * `EnglishFilterResultPage` once complete.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/constants/app_colors.dart`
 * - `lib/core/constants/app_dimensions.dart`
 * - `lib/core/router/route_names.dart`
 * - `lib/core/widgets/rota_wave_header.dart`
 * - `lib/features/note_upload/presentation/cubit/note_upload_cubit.dart`
 * - `lib/features/note_upload/presentation/cubit/note_upload_state.dart`
 * - `lib/features/note_upload/presentation/widgets/ocr_progress_indicator_card.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 2 & Rule 3: Executes the on-device AI pipeline and routes both
 *   `englishValid` and `englishBlocked` outcomes to `RouteNames.englishFilterResultPath`.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class OcrProcessingPage extends StatefulWidget`:
 *    - In `initState()`, triggers `context.read<NoteUploadCubit>().runOcrAndLanguageGate()` if not already running.
 * 2. `BlocConsumer<NoteUploadCubit, NoteUploadState>`:
 *    - Listener:
 *      - When `state.status == NoteUploadStepStatus.englishValid || state.status == NoteUploadStepStatus.englishBlocked`, calls `context.pushReplacement(RouteNames.englishFilterResultPath)`.
 *      - When `state.status == NoteUploadStepStatus.error`, shows error `SnackBar` and pops back to `UploadNotePage`.
 *    - Builder:
 *      - Renders `RotaWaveHeader(title: 'Processing Lecture Note', subtitle: '100% On-Device Google ML Kit Pipeline')` and centered `OcrProgressIndicatorCard`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `OcrProcessingPage` listening for `englishValid` / `englishBlocked` transitions.
 * ============================================================================
 */

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/router/route_names.dart';
import '../cubit/note_upload_cubit.dart';
import '../cubit/note_upload_state.dart';
import '../widgets/ocr_progress_indicator_card.dart';

class OcrProcessingPage extends StatefulWidget {
  const OcrProcessingPage({super.key});

  @override
  State<OcrProcessingPage> createState() => _OcrProcessingPageState();
}

class _OcrProcessingPageState extends State<OcrProcessingPage> {
  bool _hasStarted = false;
  bool _hasNavigated = false;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _startOcrPipeline();
    });
  }

  Future<void> _startOcrPipeline() async {
    if (_hasStarted || !mounted) return;

    _hasStarted = true;

    final cubit = context.read<NoteUploadCubit>();
    final state = cubit.state;

    if (state.status == NoteUploadStepStatus.processingOcr) {
      return;
    }

    if (state.status == NoteUploadStepStatus.englishValid ||
        state.status == NoteUploadStepStatus.englishBlocked) {
      _handleState(state);
      return;
    }

    final draft = state.currentDraft;

    if (draft == null) {
      _returnWithError('Please select an image or PDF file before processing.');
      return;
    }

    String? simulatedOcrText;

    // Simulation is restricted to the Cubit's demo samples.
    if (draft.filePath == '/demo_samples/${draft.fileName}' &&
        draft.draftId.startsWith('demo_draft_')) {
      if (draft.fileName == 'demo_en_note.pdf' ||
          draft.fileName == 'demo_en_note.jpg') {
        simulatedOcrText =
            'Lecture 4: Process Synchronization. '
            'Operating systems use synchronization mechanisms '
            'to coordinate concurrent processes and protect '
            'shared resources from race conditions.';
      } else if (draft.fileName == 'demo_tr_note.pdf' ||
          draft.fileName == 'demo_tr_note.jpg') {
        simulatedOcrText =
            'Ders 4: Isletim sistemlerinde surec '
            'senkronizasyonu. Paylasilan kaynaklara erisim '
            'kontrol edilir ve surecler arasindaki '
            'yarismalar onlenir.';
      }
    }

    await cubit.runOcrAndLanguageGate(simulatedOcrText: simulatedOcrText);
  }

  void _returnWithError(String message) {
    if (!mounted || _hasNavigated) return;

    _hasNavigated = true;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: AppColors.errorRed),
    );

    if (context.canPop()) {
      context.pop();
    } else {
      context.go(RouteNames.uploadPath);
    }
  }

  void _handleState(NoteUploadState state) {
    if (!mounted || _hasNavigated) return;

    if (state.status == NoteUploadStepStatus.englishValid ||
        state.status == NoteUploadStepStatus.englishBlocked) {
      _hasNavigated = true;

      context.pushReplacement(RouteNames.englishFilterResultPath);
    } else if (state.status == NoteUploadStepStatus.error) {
      _returnWithError(
        state.errorMessage ?? 'OCR processing failed. Please try again.',
      );
    }
  }

  Widget _buildHeader(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.cardSurface,
        border: Border(bottom: BorderSide(color: AppColors.dividerBorder)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppDimensions.pageHorizontalPadding,
          18,
          AppDimensions.pageHorizontalPadding,
          16,
        ),
        child: SizedBox(
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Processing Lecture Note',
                style: textTheme.headlineSmall?.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.45,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                '100% On-Device Google ML Kit Pipeline',
                style: textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<NoteUploadCubit, NoteUploadState>(
      listener: (context, state) {
        _handleState(state);
      },
      builder: (context, state) {
        final isProcessing = state.status == NoteUploadStepStatus.processingOcr;

        return PopScope(
          canPop: !isProcessing,
          child: Scaffold(
            backgroundColor: AppColors.scaffoldBackground,
            body: SafeArea(
              child: Column(
                children: [
                  _buildHeader(context),
                  Expanded(
                    child: Center(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(
                          AppDimensions.pageHorizontalPadding,
                        ),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 480),
                          child: Column(
                            children: [
                              OcrProgressIndicatorCard(
                                stageLabel: state.processingStageLabel,
                                progress: state.processingProgress,
                                isPdfSource: state.currentDraft?.isPdf ?? false,
                              ),
                              const SizedBox(height: 18),
                              const Text(
                                'Please wait while your lecture '
                                'note is processed and its '
                                'language is verified.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 13,
                                  height: 1.45,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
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
