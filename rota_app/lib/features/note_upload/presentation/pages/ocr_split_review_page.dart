import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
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
  bool _awaitingPublishResult = false;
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

    setState(() {
      _isPublishing = true;
      _awaitingPublishResult = true;
    });

    try {
      cubit.updateReviewedOcrText(_ocrController.text);
      await cubit.publishVerifiedNote();

      if (mounted && _awaitingPublishResult) {
        _handleState(cubit.state);
      }
    } catch (_) {
      if (mounted) {
        _awaitingPublishResult = false;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(
              content: Text('Unable to publish the note. Please try again.'),
              backgroundColor: AppColors.errorRed,
            ),
          );
      }
    } finally {
      if (mounted) {
        setState(() => _isPublishing = false);
      }
    }
  }

  void _handleState(NoteUploadState state) {
    if (!mounted ||
        _hasNavigated ||
        !_awaitingPublishResult ||
        ModalRoute.of(context)?.isCurrent != true) {
      return;
    }

    final user = context.read<AuthCubit>().state.currentUser;

    if (user == null ||
        state.pipelineResult?.draft.ownerId != user.id ||
        state.pipelineResult?.draft.draftId != _draftId) {
      _awaitingPublishResult = false;
      return;
    }

    if (state.status == NoteUploadStepStatus.publishSuccess &&
        state.publishedNote != null) {
      _awaitingPublishResult = false;
      _hasNavigated = true;
      context.go(RouteNames.uploadSuccessPath);
    } else if (state.status == NoteUploadStepStatus.error) {
      _awaitingPublishResult = false;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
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
    return Center(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.successSurface,
          borderRadius: BorderRadius.circular(AppDimensions.radiusPill),
          border: Border.all(
            color: AppColors.successGreen.withValues(alpha: 0.35),
          ),
        ),
        child: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ExcludeSemantics(
                child: Icon(
                  Icons.verified_outlined,
                  size: 14,
                  color: Color(0xFF065F46),
                ),
              ),
              SizedBox(width: 5),
              Text(
                'EN Verified',
                style: TextStyle(
                  color: Color(0xFF065F46),
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBlockedView() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppDimensions.pageHorizontalPadding),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: DecoratedBox(
            decoration: const BoxDecoration(
              borderRadius: BorderRadius.all(Radius.circular(16)),
              boxShadow: AppColors.softCardShadows,
            ),
            child: Card(
              elevation: 0,
              surfaceTintColor: Colors.transparent,
              color: AppColors.cardSurface,
              margin: EdgeInsets.zero,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(16)),
                side: BorderSide(color: AppColors.dividerBorder),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ExcludeSemantics(
                      child: Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          color: AppColors.errorSurface,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: AppColors.errorRed.withValues(alpha: 0.25),
                          ),
                        ),
                        alignment: Alignment.center,
                        child: const Icon(
                          Icons.block_rounded,
                          color: Color(0xFF991B1B),
                          size: 32,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'OCR Review Unavailable',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.3,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'A verified English OCR result belonging '
                      'to your account is required before '
                      'reviewing or publishing a note.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        height: 1.48,
                      ),
                    ),
                    const SizedBox(height: 22),
                    RotaPrimaryButton(
                      label: 'Return to Upload',
                      icon: Icons.arrow_back_rounded,
                      onPressed: () => context.go(RouteNames.uploadPath),
                    ),
                  ],
                ),
              ),
            ),
          ),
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
        final isTransitioningToSuccess =
            state.pipelineResult != null &&
            state.status == NoteUploadStepStatus.publishSuccess &&
            (_hasNavigated || _awaitingPublishResult);
        final showReviewBody = canReview || isTransitioningToSuccess;

        final isPublishing =
            _isPublishing ||
            isTransitioningToSuccess ||
            state.status == NoteUploadStepStatus.publishing;

        return PopScope(
          canPop: !isPublishing,
          child: Scaffold(
            backgroundColor: AppColors.scaffoldBackground,
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              foregroundColor: AppColors.textPrimary,
              elevation: 0,
              scrolledUnderElevation: 0,
              surfaceTintColor: Colors.transparent,
              automaticallyImplyLeading: !isPublishing,
              flexibleSpace: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFFFFFFFF), Color(0xFFEAF4FC)],
                  ),
                ),
              ),
              title: const Text(
                'Split-View OCR Review',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                  color: AppColors.textPrimary,
                ),
              ),
              actions: [
                if (showReviewBody)
                  Padding(
                    padding: const EdgeInsets.only(right: 14),
                    child: _buildVerificationBadge(),
                  ),
              ],
              bottom: const PreferredSize(
                preferredSize: Size.fromHeight(1),
                child: Divider(
                  height: 1,
                  thickness: 1,
                  color: AppColors.dividerBorder,
                ),
              ),
            ),
            body: SafeArea(
              child: showReviewBody
                  ? Column(
                      children: [
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(
                              16,
                              14,
                              16,
                              12,
                            ),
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
            bottomNavigationBar: showReviewBody
                ? DecoratedBox(
                    decoration: const BoxDecoration(
                      color: AppColors.cardSurface,
                      border: Border(
                        top: BorderSide(color: AppColors.dividerBorder),
                      ),
                      boxShadow: AppColors.softCardShadows,
                    ),
                    child: SafeArea(
                      top: false,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppDimensions.pageHorizontalPadding,
                          12,
                          AppDimensions.pageHorizontalPadding,
                          14,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text(
                              'Reviewed OCR text must remain '
                              'in English before publication.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 12.5,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 10),
                            RotaPrimaryButton(
                              label: 'Publish Verified English Note',
                              icon: Icons.publish_rounded,
                              backgroundColor: AppColors.successGreen,
                              isLoading: isPublishing,
                              onPressed: isPublishing ? null : _publishNote,
                            ),
                          ],
                        ),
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