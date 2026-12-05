/*
 * ============================================================================
 * FILE: lib/features/objections/presentation/pages/objection_review_detail_page.dart
 * OWNER: Developer 6 (Feature Screens & QA Lead)
 * PHASE: Phase 3 — Screens & App Wiring
 * ============================================================================
 *
 * PURPOSE:
 * Detailed inspection and Note Owner decision screen for a single
 * `ObjectionEntity` (`objectionId`), combining `ObjectionStatusBadge`,
 * `TextDiffPreviewBox`, a link to open the target lecture note, and
 * `OwnerApprovalActionBar` to enforce **Business Rule 4**.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/constants/app_colors.dart`
 * - `lib/core/constants/app_dimensions.dart`
 * - `lib/core/router/route_names.dart`
 * - `lib/core/utils/date_time_helper.dart`
 * - `lib/core/widgets/rota_wave_header.dart`
 * - `lib/core/widgets/state_views/error_state_view.dart`
 * - `lib/core/widgets/state_views/loading_state_view.dart`
 * - `lib/features/auth/presentation/cubit/auth_cubit.dart`
 * - `lib/features/objections/presentation/cubit/objections_cubit.dart`
 * - `lib/features/objections/presentation/cubit/objections_state.dart`
 * - `lib/features/objections/presentation/widgets/objection_status_badge.dart`
 * - `lib/features/objections/presentation/widgets/owner_approval_action_bar.dart`
 * - `lib/features/objections/presentation/widgets/text_diff_previes_box.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 4 (Human-in-the-Loop OCR Objections & Note Owner Approval):
 *   - Checks `currentUser.id` from `AuthCubit`.
 *   - Only when `objection.canBeReviewedBy(currentUser.id)` is `true` (`noteOwnerId == currentUser.id && submitterId != currentUser.id && status == ObjectionStatus.inReview`) does `OwnerApprovalActionBar` allow tapping **"Approve & Patch OCR"** or **"Reject"**.
 *   - When the Note Owner taps **"Approve & Patch OCR"**, `ObjectionsCubit.reviewObjectionAsOwner(..., approve: true)` automatically patches `targetNote.ocrText` in Hive, transitions the badge to `Resolved (Patched)`, and displays the updated note OCR text immediately.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class ObjectionReviewDetailPage extends StatefulWidget`:
 *    - Property: `final String objectionId;`
 *    - In `initState()`, calls `context.read<ObjectionsCubit>().loadObjectionDetail(widget.objectionId)`.
 * 2. UI Sections inside `BlocConsumer<ObjectionsCubit, ObjectionsState>`:
 *    - Listener: on `ObjectionsCubitStatus.reviewSuccess`, shows a green confirmation `SnackBar` (`"Objection updated and OCR text patched in Hive!"`).
 *    - Builder:
 *      - `RotaWaveHeader(title: 'Objection Review Detail', subtitle: '${objection.courseCode} • ${objection.noteTitle}', showBackButton: true)`
 *      - Metadata Card: `ObjectionStatusBadge`, Submitter (`objection.submitterName`, `objection.submitterEmail`), Note Owner (`objection.noteOwnerName`), Submitted timestamp, and Submitter's explanation (`objection.explanation`).
 *      - `TextDiffPreviewBox(fullNoteOcrText: targetNote.ocrText, erroneousSnippet: objection.erroneousSnippet, proposedCorrection: objection.proposedCorrection, isAlreadyPatched: objection.status == ObjectionStatus.resolved)`
 *      - `"Open Full Lecture Note in Split-View Reader"` action tile navigating to `/courses/note/${objection.noteId}`.
 *      - `OwnerApprovalActionBar` wired to `cubit.reviewObjectionAsOwner(objectionId: objection.id, actingUserId: currentUser.id, approve: true / false, ownerReviewComment: comment)` and `onGoToProfileSwitcher: () => context.go(RouteNames.profilePath)`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `ObjectionReviewDetailPage` composing metadata card, `TextDiffPreviewBox`, and `OwnerApprovalActionBar`.
 * - [ ] Verify live UI refresh when Note Owner approves and patches `targetNote.ocrText`.
 * ============================================================================
 */

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/enums/objection_status.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/widgets/rota_wave_header.dart';
import '../../../../core/widgets/state_views/error_state_view.dart';
import '../../../../core/widgets/state_views/loading_state_view.dart';
import '../../../../core/widgets/state_views/empty_state_view.dart';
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

  Widget _buildMetadataCard(ObjectionEntity objection) {
    final explanation = objection.explanation?.trim();

    return Card(
      color: AppColors.cardSurface,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ObjectionStatusBadge(status: objection.status),
            const SizedBox(height: 16),
            Text('Submitter: ${objection.submitterName}'),
            const SizedBox(height: 6),
            Text(objection.submitterEmail),
            const Divider(),
            Text('Note Owner: ${objection.noteOwnerName}'),
            const SizedBox(height: 8),
            Text(
              'Submitted: '
              '${_formatSubmittedDate(objection.createdAt)}',
            ),
            const Divider(),
            const Text(
              'Submitter Explanation',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: AppColors.primaryNavy,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              explanation == null || explanation.isEmpty
                  ? 'No explanation provided.'
                  : explanation,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUpdatedOcrCard(NoteEntity note) {
    return Card(
      color: AppColors.successSurface,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Row(
              children: [
                Icon(Icons.check_circle_outline, color: AppColors.successGreen),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Current Lecture Note OCR Text',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryNavy,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SelectableText(
              note.ocrText,
              style: const TextStyle(color: AppColors.textPrimary),
            ),
          ],
        ),
      ),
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
    required ObjectionEntity objection,
    required NoteEntity note,
    required String currentUserId,
    required bool busy,
  }) {
    final isResolved = objection.status == ObjectionStatus.resolved;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildMetadataCard(objection),
        const SizedBox(height: 16),
        TextDiffPreviewBox(
          fullNoteOcrText: note.ocrText,
          erroneousSnippet: objection.erroneousSnippet,
          proposedCorrection: objection.proposedCorrection,
          isAlreadyPatched: isResolved,
          matchingMode: TextDiffMatchingMode.normalized,
        ),
        if (isResolved) ...[
          const SizedBox(height: 16),
          _buildUpdatedOcrCard(note),
        ],
        const SizedBox(height: 16),
        Card(
          child: ListTile(
            leading: const Icon(
              Icons.menu_book_outlined,
              color: AppColors.primaryNavy,
            ),
            title: const Text(
              'Open Full Lecture Note '
              'in Split-View Reader',
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: busy ? null : () => _openLectureNote(objection),
          ),
        ),
        const SizedBox(height: 16),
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

  Widget _buildContent(ObjectionsState state) {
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
      objection: objection,
      note: note,
      currentUserId: user.id,
      busy: _isReviewing || _isActionInProgress(state),
    );
  }

  @override
  Widget build(BuildContext context) {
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
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    RotaWaveHeader(
                      title: 'Objection Review Detail',
                      subtitle: hasMatchingObjection
                          ? '${objection.courseCode} - '
                                '${objection.noteTitle}'
                          : 'Note Owner approval '
                                'and OCR correction',
                      showBackButton: !busy,
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: _buildContent(state),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
