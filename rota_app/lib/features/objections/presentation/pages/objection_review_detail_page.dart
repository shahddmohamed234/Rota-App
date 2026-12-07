import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/enums/objection_status.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/widgets/state_views/empty_state_view.dart';
import '../../../../core/widgets/state_views/error_state_view.dart';
import '../../../../core/widgets/state_views/loading_state_view.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../courses/domain/entities/note_entity.dart';
import '../../domain/entities/objection_entity.dart';
import '../cubit/objections_cubit.dart';
import '../cubit/objections_state.dart';
import '../widgets/objection_status_badge.dart';
import '../widgets/owner_approval_action_bar.dart';
import '../widgets/text_diff_previes_box.dart';

class ObjectionReviewDetailPage extends StatefulWidget {
  final String objectionId;

  const ObjectionReviewDetailPage({super.key, required this.objectionId});

  @override
  State<ObjectionReviewDetailPage> createState() =>
      _ObjectionReviewDetailPageState();
}

class _ObjectionReviewDetailPageState extends State<ObjectionReviewDetailPage> {
  bool _isLoading = false;
  bool _hasLoaded = false;
  bool _isReviewing = false;

  String? _reviewingUserId;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _loadObjection();
      }
    });
  }

  bool _isActionInProgress(ObjectionsState state) {
    return state.status == ObjectionsCubitStatus.reviewing ||
        state.status == ObjectionsCubitStatus.submitting;
  }

  Future<void> _loadObjection() async {
    if (!mounted || _isLoading || _isReviewing) {
      return;
    }

    final cubit = context.read<ObjectionsCubit>();

    if (_isActionInProgress(cubit.state)) {
      return;
    }

    setState(() {
      _isLoading = true;
      _hasLoaded = false;
    });

    try {
      await cubit.loadObjectionDetail(widget.objectionId);

      if (!mounted) return;

      _hasLoaded =
          cubit.state.status == ObjectionsCubitStatus.loaded &&
          cubit.state.selectedObjection?.id == widget.objectionId;
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _reviewObjection({
    required bool approve,
    String? comment,
  }) async {
    if (!mounted || _isLoading || !_hasLoaded || _isReviewing) {
      return;
    }

    final cubit = context.read<ObjectionsCubit>();
    final state = cubit.state;
    final objection = state.selectedObjection;
    final note = state.targetNote;

    final user = context.read<AuthCubit>().state.currentUser;

    if (_isActionInProgress(state) ||
        state.status == ObjectionsCubitStatus.loading ||
        objection == null ||
        objection.id != widget.objectionId ||
        note == null ||
        note.id != objection.noteId ||
        user == null ||
        note.ownerId != user.id ||
        !objection.canBeReviewedBy(user.id)) {
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      _isReviewing = true;
      _reviewingUserId = user.id;
    });

    final trimmedComment = comment?.trim();

    try {
      await cubit.reviewObjectionAsOwner(
        objectionId: objection.id,
        actingUserId: user.id,
        approve: approve,
        ownerReviewComment: trimmedComment == null || trimmedComment.isEmpty
            ? null
            : trimmedComment,
      );
    } finally {
      if (mounted) {
        setState(() => _isReviewing = false);
      }
    }
  }

  void _handleState(ObjectionsState state) {
    if (!mounted ||
        !_isReviewing ||
        ModalRoute.of(context)?.isCurrent != true) {
      return;
    }

    final user = context.read<AuthCubit>().state.currentUser;

    if (user == null || user.id != _reviewingUserId) {
      return;
    }

    final objection = state.selectedObjection;

    if (state.status == ObjectionsCubitStatus.reviewSuccess &&
        objection != null &&
        objection.id == widget.objectionId) {
      final String message;

      if (objection.status == ObjectionStatus.resolved) {
        message = 'Objection approved and OCR text patched in Hive!';
      } else if (objection.status == ObjectionStatus.rejected) {
        message = 'Objection rejected successfully.';
      } else {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.successGreen,
          content: Text(message),
        ),
      );
    } else if (state.status == ObjectionsCubitStatus.error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.errorRed,
          content: Text(
            state.errorMessage ?? 'Unable to review the objection.',
          ),
        ),
      );
    }
  }

  String _formatSubmittedDate(DateTime date) {
    final localDate = date.toLocal();
    final localizations = MaterialLocalizations.of(context);

    final formattedDate = localizations.formatMediumDate(localDate);

    final formattedTime = localizations.formatTimeOfDay(
      TimeOfDay.fromDateTime(localDate),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );

    return '$formattedDate - $formattedTime';
  }

  static const Color _resolvedText = Color(0xFF065F46);

  Widget _metaRow(BuildContext context, String label, String value) {
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 88,
            child: Text(
              label,
              style: textTheme.bodySmall?.copyWith(
                color: AppColors.textMuted,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(width: AppDimensions.spaceXS),
          Expanded(
            child: Text(
              value,
              style: textTheme.bodySmall?.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetadataCard(BuildContext context, ObjectionEntity objection) {
    final textTheme = Theme.of(context).textTheme;
    final explanation = objection.explanation?.trim();

    return DecoratedBox(
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.all(Radius.circular(16)),
        boxShadow: AppColors.softCardShadows,
      ),
      child: Card(
        margin: EdgeInsets.zero,
        color: AppColors.cardSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
          side: BorderSide(color: AppColors.dividerBorder),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  ObjectionStatusBadge(status: objection.status),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3.5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.accentSkySurface,
                      borderRadius: const BorderRadius.all(Radius.circular(7)),
                      border: Border.all(color: const Color(0xFFBAE6FD)),
                    ),
                    child: Text(
                      objection.courseCode,
                      style: textTheme.labelSmall?.copyWith(
                        color: AppColors.accentSky,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              _metaRow(context, 'Submitter', objection.submitterName),
              _metaRow(context, 'Email', objection.submitterEmail),
              _metaRow(context, 'Note Owner', objection.noteOwnerName),
              _metaRow(
                context,
                'Submitted',
                _formatSubmittedDate(objection.createdAt),
              ),
              const Divider(height: 16, color: AppColors.dividerBorder),
              Text(
                'Submitter Explanation',
                style: textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                explanation == null || explanation.isEmpty
                    ? 'No explanation provided.'
                    : explanation,
                style: textTheme.bodyMedium?.copyWith(
                  fontSize: 13.5,
                  color: AppColors.textPrimary,
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUpdatedOcrCard(BuildContext context, NoteEntity note) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const ExcludeSemantics(
              child: Icon(
                Icons.check_circle_outline_rounded,
                size: 17,
                color: _resolvedText,
              ),
            ),
            const SizedBox(width: 7),
            Expanded(
              child: Text(
                'Current Lecture Note OCR Text',
                style: textTheme.titleMedium?.copyWith(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.25,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        DecoratedBox(
          decoration: const BoxDecoration(
            borderRadius: BorderRadius.all(Radius.circular(16)),
            boxShadow: AppColors.softCardShadows,
          ),
          child: Card(
            margin: EdgeInsets.zero,
            color: AppColors.cardSurface,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: const BorderRadius.all(Radius.circular(16)),
              side: BorderSide(
                color: AppColors.successGreen.withValues(alpha: 0.35),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 180),
                child: Scrollbar(
                  child: SingleChildScrollView(
                    child: SelectableText(
                      note.ocrText,
                      style: textTheme.bodyMedium?.copyWith(
                        fontSize: 13.5,
                        color: AppColors.textPrimary,
                        height: 1.5,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _openLectureNote(ObjectionEntity objection) async {
    if (_isLoading ||
        _isReviewing ||
        _isActionInProgress(context.read<ObjectionsCubit>().state)) {
      return;
    }

    await context.push(RouteNames.noteReader(objection.noteId));

    if (mounted) {
      await _loadObjection();
    }
  }

  void _goToProfileSwitcher() {
    if (_isReviewing ||
        _isActionInProgress(context.read<ObjectionsCubit>().state)) {
      return;
    }

    context.go(RouteNames.profilePath);
  }

  Widget _buildReviewContent({
    required BuildContext context,
    required ObjectionEntity objection,
    required NoteEntity note,
    required String currentUserId,
    required bool busy,
  }) {
    final textTheme = Theme.of(context).textTheme;
    final isResolved = objection.status == ObjectionStatus.resolved;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildMetadataCard(context, objection),
        const SizedBox(height: 12),
        TextDiffPreviewBox(
          fullNoteOcrText: note.ocrText,
          erroneousSnippet: objection.erroneousSnippet,
          proposedCorrection: objection.proposedCorrection,
          isAlreadyPatched: isResolved,
          matchingMode: TextDiffMatchingMode.normalized,
        ),
        if (isResolved) ...[
          const SizedBox(height: 12),
          _buildUpdatedOcrCard(context, note),
        ],
        const SizedBox(height: 12),
        DecoratedBox(
          decoration: const BoxDecoration(
            borderRadius: BorderRadius.all(Radius.circular(14)),
            boxShadow: AppColors.softCardShadows,
          ),
          child: Card(
            margin: EdgeInsets.zero,
            color: AppColors.cardSurface,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            clipBehavior: Clip.antiAlias,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(14)),
              side: BorderSide(color: AppColors.dividerBorder),
            ),
            child: InkWell(
              onTap: busy ? null : () => _openLectureNote(objection),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    ExcludeSemantics(
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: AppColors.accentSkySurface,
                          borderRadius: const BorderRadius.all(
                            Radius.circular(9),
                          ),
                          border: Border.all(color: const Color(0xFFBAE6FD)),
                        ),
                        child: const Icon(
                          Icons.menu_book_outlined,
                          size: 17,
                          color: AppColors.accentSky,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Open Full Lecture Note in Split-View Reader',
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppDimensions.spaceXS),
                    const Icon(
                      Icons.chevron_right_rounded,
                      size: 20,
                      color: AppColors.accentSky,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        OwnerApprovalActionBar(
          key: ValueKey('${objection.id}-$currentUserId'),
          objection: objection,
          currentUserId: currentUserId,
          isProcessing: busy,
          onApproveAndPatch: (comment) {
            _reviewObjection(approve: true, comment: comment);
          },
          onReject: (comment) {
            _reviewObjection(approve: false, comment: comment);
          },
          onGoToProfileSwitcher: busy ? null : _goToProfileSwitcher,
        ),
      ],
    );
  }

  Widget _buildContent(BuildContext context, ObjectionsState state) {
    final user = context.watch<AuthCubit>().state.currentUser;

    if (user == null) {
      return const EmptyStateView(
        icon: Icons.person_outline,
        title: 'No Active Student',
        message: 'Please sign in to review OCR objections.',
      );
    }

    if (_isLoading ||
        state.status == ObjectionsCubitStatus.initial ||
        state.status == ObjectionsCubitStatus.loading) {
      return const LoadingStateView(message: 'Loading objection details...');
    }

    final objection = state.selectedObjection;
    final note = state.targetNote;

    if (!_hasLoaded ||
        objection == null ||
        objection.id != widget.objectionId ||
        note == null ||
        note.id != objection.noteId) {
      return ErrorStateView(
        message:
            state.errorMessage ??
            'Unable to load the objection '
                'and its reference note.',
        onRetry: _isActionInProgress(state) ? null : _loadObjection,
      );
    }

    if (note.ownerId != objection.noteOwnerId) {
      return ErrorStateView(
        message:
            'The objection and reference note have '
            'inconsistent ownership information.',
        onRetry: _loadObjection,
      );
    }

    return _buildReviewContent(
      context: context,
      objection: objection,
      note: note,
      currentUserId: user.id,
      busy: _isReviewing || _isActionInProgress(state),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final navigator = Navigator.maybeOf(context);
    final canPop =
        ModalRoute.of(context)?.canPop ?? navigator?.canPop() ?? false;

    return BlocConsumer<ObjectionsCubit, ObjectionsState>(
      listener: (context, state) => _handleState(state),
      builder: (context, state) {
        final objection = state.selectedObjection;

        final hasMatchingObjection =
            _hasLoaded &&
            objection != null &&
            objection.id == widget.objectionId;

        final busy = _isReviewing || _isActionInProgress(state);

        return PopScope(
          canPop: !busy,
          child: Scaffold(
            backgroundColor: AppColors.scaffoldBackground,
            body: SafeArea(
              child: Column(
                children: [
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFFFFFFFF), Color(0xFFEAF4FC)],
                      ),
                      border: Border(
                        bottom: BorderSide(color: AppColors.dividerBorder),
                      ),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimensions.pageHorizontalPadding,
                      vertical: AppDimensions.spaceSM,
                    ),
                    child: Row(
                      children: [
                        if (!busy) ...[
                          IconButton(
                            tooltip: MaterialLocalizations.of(
                              context,
                            ).backButtonTooltip,
                            onPressed: canPop
                                ? () => navigator?.maybePop()
                                : null,
                            style: IconButton.styleFrom(
                              backgroundColor: AppColors.cardSurface,
                              foregroundColor: AppColors.textPrimary,
                              side: const BorderSide(
                                color: AppColors.dividerBorder,
                              ),
                              shape: const RoundedRectangleBorder(
                                borderRadius: BorderRadius.all(
                                  Radius.circular(11),
                                ),
                              ),
                              minimumSize: const Size(40, 40),
                              tapTargetSize: MaterialTapTargetSize.padded,
                            ),
                            icon: const BackButtonIcon(),
                          ),
                          const SizedBox(width: AppDimensions.spaceSM),
                        ],
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Semantics(
                                header: true,
                                child: Text(
                                  'Objection Review Detail',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: -0.35,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                              Text(
                                hasMatchingObjection
                                    ? '${objection.courseCode} • ${objection.noteTitle}'
                                    : 'Note Owner approval and OCR correction',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.bodySmall?.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(
                        AppDimensions.spaceMD,
                        12,
                        AppDimensions.spaceMD,
                        20,
                      ),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 680),
                          child: _buildContent(context, state),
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