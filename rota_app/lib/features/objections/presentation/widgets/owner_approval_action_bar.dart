/*
 * ============================================================================
 * FILE: lib/features/objections/presentation/widgets/owner_approval_action_bar.dart
 * OWNER: Developer 2 (UI/UX & Design Lead)
 * PHASE: Phase 2 — Local Data Layer, Cubits, Feature Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Enforces **Business Rule 4 (Note Owner Approval Gate)** in the UI on
 * `ObjectionReviewDetailPage`:
 * - If the current user IS the **Note Owner** (`objection.canBeReviewedBy(currentUserId)`),
 *   renders the interactive **Approve & Patch OCR (`Resolved`)** and
 *   **Reject (`Rejected`)** buttons with an optional review comment input.
 * - If the current user is the **Submitter** or any non-owner student, hides/disables
 *   the approval controls and displays a clear read-only permission explanation banner
 *   with a shortcut hint to test Note Owner approval via the Profile Demo Account Switcher.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/constants/app_colors.dart`
 * - `lib/core/constants/app_dimensions.dart`
 * - `lib/core/constants/app_strings.dart`
 * - `lib/core/enums/objection_status.dart`
 * - `lib/core/widgets/rota_primary_button.dart`
 * - `lib/features/objections/domain/entities/objection_entity.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 4 (Human-in-the-Loop OCR Objections & Note Owner Approval):
 *   - Only `note.ownerId == currentUser.id` (and `submitterId != currentUser.id`)
 *     sees enabled Approve / Reject action buttons when `status == ObjectionStatus.inReview`.
 *   - Submitters and third-party students see an explicit read-only banner.
 *   - Already finalized objections (`Resolved` or `Rejected`) show the final
 *     verdict summary and timestamp.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class OwnerApprovalActionBar extends StatefulWidget`:
 *    - Properties:
 *      - `final ObjectionEntity objection;`
 *      - `final String currentUserId;`
 *      - `final bool isProcessing;`
 *      - `final void Function(String? comment) onApproveAndPatch;`
 *      - `final void Function(String? comment) onReject;`
 *      - `final VoidCallback? onGoToProfileSwitcher;`
 * 2. Conditional Rendering Cases:
 *    - **Case A (`objection.status != ObjectionStatus.inReview`):**
 *      - Renders a finalized verdict card showing whether the Note Owner
 *        Approved (and automatically patched the note's searchable OCR text in
 *        Hive) or Rejected the objection, along with `ownerReviewComment`.
 *    - **Case B (`objection.canBeReviewedBy(currentUserId) == true` — Active Note Owner):**
 *      - Renders an elevated owner control panel:
 *        - Header: `"Note Owner Decision Panel (Automatic OCR Patching)"`
 *        - Optional comment `TextField` (`_commentController`).
 *        - Side-by-side buttons:
 *          - Reject (`RotaPrimaryButton(label: 'Reject', isOutlined: true, backgroundColor: AppColors.errorRed, onPressed: () => onReject(_commentController.text))`)
 *          - Approve & Patch (`RotaPrimaryButton(label: 'Approve & Patch OCR', backgroundColor: AppColors.successGreen, icon: Icons.auto_fix_high_rounded, isLoading: isProcessing, onPressed: () => onApproveAndPatch(_commentController.text))`)
 *    - **Case C (`!objection.canBeReviewedBy(currentUserId)` — Submitter or Non-Owner Viewer):**
 *      - Renders a read-only lock banner (`Icons.lock_outline_rounded`):
 *        - If `objection.isSubmittedBy(currentUserId)`: `"You submitted this objection. Rule 4: Submitters cannot approve their own objection. Waiting for Note Owner (${objection.noteOwnerName})."`
 *        - Else: `AppStrings.ownerOnlyApprovalNotice` (`"Only the Note Owner (${objection.noteOwnerName}) can approve or reject this OCR objection."`)
 *        - Includes a helper button `"Switch to ${objection.noteOwnerName} in Profile Demo Switcher"` calling `onGoToProfileSwitcher`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [x] Implement `OwnerApprovalActionBar` covering Case A (Finalized), Case B (Active Note Owner), and Case C (Submitter/Non-Owner Read-Only Lock).
 * ============================================================================
 */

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

  @override
  Widget build(BuildContext context) {
    final objection = widget.objection;
    final finalized = objection.status != ObjectionStatus.inReview;
    final eligible = objection.canBeReviewedBy(widget.currentUserId);
    final surface = finalized
        ? (objection.status == ObjectionStatus.resolved
              ? AppColors.successSurface
              : AppColors.errorSurface)
        : eligible
        ? Theme.of(context).colorScheme.surface
        : AppColors.accentTurquoiseSurface;

    return Card(
      color: surface,
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.spaceMD),
        child: DefaultTextStyle.merge(
          style: const TextStyle(color: AppColors.textPrimary),
          child: finalized
              ? _finalVerdict(context)
              : eligible
              ? _decisionPanel(context)
              : _readOnlyNotice(context),
        ),
      ),
    );
  }

  Widget _heading(BuildContext context, String value) => Semantics(
    header: true,
    child: Text(
      value,
      style: Theme.of(context).textTheme.titleMedium
          ?.copyWith(color: AppColors.textPrimary),
    ),
  );

  Widget _finalVerdict(BuildContext context) {
    final objection = widget.objection;
    final reviewedAt = objection.reviewedAt?.toLocal();
    final comment = objection.ownerReviewComment;
    final localizations = MaterialLocalizations.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppDimensions.spaceXS,
      children: [
        _heading(
          context,
          objection.status == ObjectionStatus.resolved
              ? 'Resolved — OCR Patched'
              : 'Rejected',
        ),
        if (reviewedAt != null)
          Text(
            'Reviewed on ${localizations.formatMediumDate(reviewedAt)} • '
            '${localizations.formatTimeOfDay(TimeOfDay.fromDateTime(reviewedAt), alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context))}',
          ),
        if (comment != null && comment.trim().isNotEmpty)
          Text('Review comment: $comment'),
      ],
    );
  }

  Widget _decisionPanel(BuildContext context) {
    final disabled = widget.isProcessing || _pendingDispatch != null;
    final reject = RotaPrimaryButton(
      label: 'Reject',
      isOutlined: true,
      backgroundColor: AppColors.errorRed,
      foregroundColor: AppColors.primaryNavy,
      onPressed: disabled ? null : () => _dispatch(widget.onReject),
    );
    final approve = RotaPrimaryButton(
      label: 'Approve & Patch OCR',
      backgroundColor: AppColors.successGreen,
      foregroundColor: AppColors.primaryNavy,
      icon: Icons.auto_fix_high_rounded,
      isLoading: widget.isProcessing,
      onPressed: disabled ? null : () => _dispatch(widget.onApproveAndPatch),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppDimensions.spaceSM,
      children: [
        _heading(context, 'Note Owner Decision Panel (Automatic OCR Patching)'),
        const ExcludeSemantics(child: Text('Review comment (optional)')),
        Semantics(
          container: true,
          label: 'Review comment (optional)',
          child: TextField(
            controller: _commentController,
            readOnly: widget.isProcessing,
            keyboardType: TextInputType.multiline,
            minLines: 2,
            maxLines: 4,
          ),
        ),
        LayoutBuilder(
          builder: (context, constraints) {
            final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
            if (constraints.maxWidth >= 420 * scale) {
              return Row(
                spacing: AppDimensions.spaceXS,
                children: [
                  Expanded(child: reject),
                  Expanded(child: approve),
                ],
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppDimensions.spaceXS,
              children: [reject, approve],
            );
          },
        ),
      ],
    );
  }

  Widget _readOnlyNotice(BuildContext context) {
    final objection = widget.objection;
    final userId = widget.currentUserId;
    final submittedByUser = objection.isSubmittedBy(userId);
    final submittedByOwner = objection.isSubmittedBy(objection.noteOwnerId);
    final switchAccount = widget.onGoToProfileSwitcher;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppDimensions.spaceXS,
      children: [
        const Align(
          alignment: AlignmentDirectional.centerStart,
          child: ExcludeSemantics(
            child: Icon(
              Icons.lock_outline_rounded,
              color: AppColors.primaryNavy,
            ),
          ),
        ),
        _heading(context, 'Read-only review'),
        Text(
          submittedByOwner
              ? 'Submitters cannot review their own objections. The note owner submitted this objection.'
              : submittedByUser
              ? 'You submitted this objection. Submitters cannot review their own objections. '
                    'Waiting for the note owner (${objection.noteOwnerName}).'
              : '${AppStrings.ownerOnlyApprovalNotice}\nNote owner: ${objection.noteOwnerName}',
        ),
        if (!submittedByOwner && switchAccount != null)
          RotaPrimaryButton(
            label:
                'Switch to ${objection.noteOwnerName} in Profile Demo Switcher',
            isOutlined: true,
            onPressed: switchAccount,
          ),
      ],
    );
  }
}
