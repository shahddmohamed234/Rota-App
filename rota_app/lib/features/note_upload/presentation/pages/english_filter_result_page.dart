import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/widgets/rota_primary_button.dart';
import '../cubit/note_upload_cubit.dart';
import '../cubit/note_upload_state.dart';
import '../widgets/english_filter_status_banner_card.dart';

class EnglishFilterResultPage extends StatelessWidget {
  const EnglishFilterResultPage({super.key});

  void _uploadAnotherNote(BuildContext context) {
    context.read<NoteUploadCubit>().resetForAnotherNote();
    context.go(RouteNames.uploadPath);
  }

  void _proceedToReview(BuildContext context) {
    final state = context.read<NoteUploadCubit>().state;

    if (state.status != NoteUploadStepStatus.englishValid ||
        state.pipelineResult?.isEnglishValid != true) {
      return;
    }

    context.push(RouteNames.ocrSplitReviewPath);
  }

  Widget _buildHeader(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFFFFF), Color(0xFFEAF4FC)],
        ),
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
              Semantics(
                header: true,
                child: Text(
                  'Language Gate Verdict',
                  style: textTheme.headlineSmall?.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.45,
                  ),
                ),
              ),
              const SizedBox(height: 3),
              Text(
                'On-Device English Language Filter Gate',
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

  Widget _buildWarningNotice(String message) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.errorSurface,
        borderRadius: const BorderRadius.all(Radius.circular(12)),
        border: Border.all(color: AppColors.errorRed.withValues(alpha: 0.28)),
        boxShadow: AppColors.softCardShadows,
      ),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ExcludeSemantics(
              child: Padding(
                padding: EdgeInsets.only(top: 1),
                child: Icon(
                  Icons.warning_amber_rounded,
                  size: 20,
                  color: Color(0xFF991B1B),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: Color(0xFF991B1B),
                  fontSize: 13.5,
                  fontWeight: FontWeight.w500,
                  height: 1.45,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUploadAnotherButton(BuildContext context) {
    return RotaPrimaryButton(
      label: AppStrings.btnUploadAnotherNote,
      icon: Icons.refresh_rounded,
      backgroundColor: AppColors.primaryNavy,
      onPressed: () => _uploadAnotherNote(context),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NoteUploadCubit, NoteUploadState>(
      builder: (context, state) {
        final result = state.pipelineResult;

        final isValid =
            state.status == NoteUploadStepStatus.englishValid &&
            result?.isEnglishValid == true;

        final isBlocked =
            state.status == NoteUploadStepStatus.englishBlocked &&
            result != null &&
            !result.isEnglishValid;

        final isProcessing =
            state.status == NoteUploadStepStatus.processingOcr ||
            state.status == NoteUploadStepStatus.publishing;

        return Scaffold(
          backgroundColor: AppColors.scaffoldBackground,
          body: SafeArea(
            child: Column(
              children: [
                _buildHeader(context),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(
                      AppDimensions.pageHorizontalPadding,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 560),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (isProcessing) ...[
                              const SizedBox(height: 32),
                              const Center(
                                child: CircularProgressIndicator(
                                  color: AppColors.accentSky,
                                ),
                              ),
                              const SizedBox(height: 16),
                              const Text(
                                'Please wait until processing is complete.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ] else if (result == null ||
                                (!isValid && !isBlocked)) ...[
                              _buildWarningNotice(
                                'No completed language verification '
                                'result is available. Review and '
                                'publication remain blocked.',
                              ),
                              const SizedBox(height: 22),
                              _buildUploadAnotherButton(context),
                            ] else ...[
                              EnglishFilterStatusBannerCard(result: result),
                              const SizedBox(height: 20),
                              if (isValid)
                                RotaPrimaryButton(
                                  label: AppStrings.btnProceedToSplitReview,
                                  icon: Icons.vertical_split_rounded,
                                  backgroundColor: AppColors.successGreen,
                                  onPressed: () => _proceedToReview(context),
                                )
                              else ...[
                                _buildWarningNotice(
                                  AppStrings.languageInvalidMessage,
                                ),
                                const SizedBox(height: 20),
                                _buildUploadAnotherButton(context),
                              ],
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}