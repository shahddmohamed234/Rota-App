import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/enums/objection_status.dart';
import '../../../../core/widgets/rota_primary_button.dart';
import '../../domain/entities/objection_entity.dart';

class OwnerApprovalActionBar extends StatefulWidget {
  const OwnerApprovalActionBar({
    super.key,
    required this.objection,
    required this.currentUserId,
    required this.isProcessing,
    required this.onApproveAndPatch,
    required this.onReject,
    this.onGoToProfileSwitcher,
  });

  final ObjectionEntity objection;
  final String currentUserId;
  final bool isProcessing;
  final void Function(String? comment) onApproveAndPatch;
  final void Function(String? comment) onReject;
  final VoidCallback? onGoToProfileSwitcher;

  @override
  State<OwnerApprovalActionBar> createState() => _OwnerApprovalActionBarState();
}

class _OwnerApprovalActionBarState extends State<OwnerApprovalActionBar> {
  final _commentController = TextEditingController();
  Object? _pendingDispatch;

  @override
  void didUpdateWidget(covariant OwnerApprovalActionBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.objection != widget.objection ||
        oldWidget.currentUserId != widget.currentUserId) {
      _commentController.clear();
      _pendingDispatch = null;
    } else if (oldWidget.isProcessing && !widget.isProcessing) {
      _pendingDispatch = null;
    }
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  String? get _comment {
    final trimmed = _commentController.text.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  // This closes the gap before the parent rebuilds with isProcessing.
  // The Cubit still needs a single-flight guard for concurrent callers.
  void _dispatch(void Function(String?) callback) {
    if (widget.isProcessing || _pendingDispatch != null) return;

    final ticket = Object();
    setState(() => _pendingDispatch = ticket);
    try {
      callback(_comment);
    } catch (_) {
      if (mounted && identical(_pendingDispatch, ticket)) {
        setState(() => _pendingDispatch = null);
      }
      rethrow;
    }

    // A callback may fail or finish without publishing a busy frame.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted &&
          !widget.isProcessing &&
          identical(_pendingDispatch, ticket)) {
        setState(() => _pendingDispatch = null);
      }
    });
  }

  static const Color _approveGreen = Color(0xFF059669);
  static const Color _resolvedText = Color(0xFF065F46);
  static const Color _rejectedText = Color(0xFF991B1B);

  @override
  Widget build(BuildContext context) {
    final objection = widget.objection;
    final finalized = objection.status != ObjectionStatus.inReview;
    final eligible = objection.canBeReviewedBy(widget.currentUserId);
    final borderColor = finalized
        ? (objection.status == ObjectionStatus.resolved
              ? AppColors.successGreen.withValues(alpha: 0.35)
              : AppColors.errorRed.withValues(alpha: 0.3))
        : eligible
        ? const Color(0xFFBAE6FD)
        : AppColors.dividerBorder;

    return DecoratedBox(
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.all(Radius.circular(AppDimensions.radiusMD)),
        boxShadow: AppColors.softCardShadows,
      ),
      child: Card(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: AppColors.cardSurface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: const BorderRadius.all(
            Radius.circular(AppDimensions.radiusMD),
          ),
          side: BorderSide(color: borderColor),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: DefaultTextStyle.merge(
            style: const TextStyle(color: AppColors.textPrimary),
            child: finalized
                ? _finalVerdict(context)
                : eligible
                ? _decisionPanel(context)
                : _readOnlyNotice(context),
          ),
        ),
      ),
    );
  }

  Widget _heading(BuildContext context, String value) => Semantics(
    header: true,
    child: Text(
      value,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.25,
        color: AppColors.textPrimary,
      ),
    ),
  );

  Widget _finalVerdict(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final objection = widget.objection;
    final isResolved = objection.status == ObjectionStatus.resolved;
    final reviewedAt = objection.reviewedAt?.toLocal();
    final comment = objection.ownerReviewComment;
    final localizations = MaterialLocalizations.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        Row(
          children: [
            Icon(
              isResolved
                  ? Icons.check_circle_outline_rounded
                  : Icons.cancel_outlined,
              size: 20,
              color: isResolved ? _resolvedText : _rejectedText,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _heading(
                    context,
                    isResolved ? 'Resolved — OCR Patched' : 'Rejected',
                  ),
                  if (reviewedAt != null)
                    Text(
                      'Reviewed on ${localizations.formatMediumDate(reviewedAt)} • '
                      '${localizations.formatTimeOfDay(TimeOfDay.fromDateTime(reviewedAt), alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context))}',
                      style: textTheme.bodySmall?.copyWith(
                        color: AppColors.textMuted,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
        if (comment != null && comment.trim().isNotEmpty) ...[
          const Divider(height: 1, color: AppColors.dividerBorder),
          Text(
            'Review comment: $comment',
            style: textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
              height: 1.42,
            ),
          ),
        ],
      ],
    );
  }

  Widget _decisionPanel(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final disabled = widget.isProcessing || _pendingDispatch != null;
    final reject = OutlinedButton(
      onPressed: disabled ? null : () => _dispatch(widget.onReject),
      style: OutlinedButton.styleFrom(
        foregroundColor: _rejectedText,
        side: BorderSide(color: AppColors.errorRed.withValues(alpha: 0.45)),
        minimumSize: const Size(0, 46),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
        ),
      ),
      child: const Text(
        'Reject',
        maxLines: 1,
        softWrap: false,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
      ),
    );
    final approve = FilledButton(
      onPressed: disabled ? null : () => _dispatch(widget.onApproveAndPatch),
      style: FilledButton.styleFrom(
        backgroundColor: _approveGreen,
        foregroundColor: Colors.white,
        disabledBackgroundColor: _approveGreen.withValues(alpha: 0.5),
        disabledForegroundColor: Colors.white,
        minimumSize: const Size(0, 46),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
        ),
      ),
      child: widget.isProcessing
          ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2.2,
                color: Colors.white,
              ),
            )
          : const Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ExcludeSemantics(
                  child: Icon(
                    Icons.auto_fix_high_rounded,
                    size: 16,
                    color: Colors.white,
                  ),
                ),
                SizedBox(width: 6),
                Flexible(
                  child: Text(
                    'Approve & Patch OCR',
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        Row(
          children: [
            const ExcludeSemantics(
              child: Icon(
                Icons.verified_user_outlined,
                size: 18,
                color: AppColors.accentSky,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _heading(
                context,
                'Note Owner Decision Panel (Automatic OCR Patching)',
              ),
            ),
          ],
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ExcludeSemantics(
              child: Text(
                'Review comment (optional)',
                style: textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Semantics(
              container: true,
              label: 'Review comment (optional)',
              child: TextField(
                controller: _commentController,
                readOnly: widget.isProcessing,
                keyboardType: TextInputType.multiline,
                minLines: 1,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: 'Add an optional review note...',
                  alignLabelWithHint: true,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 11,
                  ),
                ),
              ),
            ),
          ],
        ),
        LayoutBuilder(
          builder: (context, constraints) {
            final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
            if (constraints.maxWidth >= 290 * scale) {
              return Row(
                spacing: 10,
                children: [
                  Expanded(flex: 3, child: reject),
                  Expanded(flex: 5, child: approve),
                ],
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppDimensions.spaceXS,
              children: [approve, reject],
            );
          },
        ),
      ],
    );
  }

  Widget _readOnlyNotice(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final objection = widget.objection;
    final userId = widget.currentUserId;
    final submittedByUser = objection.isSubmittedBy(userId);
    final submittedByOwner = objection.isSubmittedBy(objection.noteOwnerId);
    final switchAccount = widget.onGoToProfileSwitcher;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Row(
          children: [
            const ExcludeSemantics(
              child: Icon(
                Icons.lock_outline_rounded,
                size: 18,
                color: AppColors.primaryNavy,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(child: _heading(context, 'Read-only review')),
          ],
        ),
        Text(
          submittedByOwner
              ? 'Submitters cannot review their own objections. The note owner submitted this objection.'
              : submittedByUser
              ? 'You submitted this objection. Submitters cannot review their own objections. '
                    'Waiting for the note owner (${objection.noteOwnerName}).'
              : '${AppStrings.ownerOnlyApprovalNotice}\nNote owner: ${objection.noteOwnerName}',
          style: textTheme.bodySmall?.copyWith(
            color: AppColors.textSecondary,
            height: 1.45,
          ),
        ),
        if (!submittedByOwner && switchAccount != null) ...[
          const SizedBox(height: 2),
          RotaPrimaryButton(
            label:
                'Switch to ${objection.noteOwnerName} in Profile Demo Switcher',
            isOutlined: true,
            onPressed: switchAccount,
          ),
        ],
      ],
    );
  }
}