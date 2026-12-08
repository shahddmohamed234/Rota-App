import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/enums/objection_status.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/widgets/rota_primary_button.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../domain/entities/objection_entity.dart';
import '../cubit/objections_cubit.dart';
import '../cubit/objections_state.dart';
import '../widgets/objection_status_badge.dart';

class ObjectionConfirmationPage extends StatelessWidget {
  const ObjectionConfirmationPage({super.key});

  bool _hasConfirmedSubmission(BuildContext context, ObjectionsState state) {
    final user = context.read<AuthCubit>().state.currentUser;
    final objection = state.selectedObjection;

    return state.status == ObjectionsCubitStatus.submitSuccess &&
        objection != null &&
        user != null &&
        objection.submitterId == user.id &&
        objection.status == ObjectionStatus.inReview;
  }

  void _goToObjectionsHub(BuildContext context) {
    context.go(RouteNames.objectionsPath);
  }

  void _openObjectionDetail(BuildContext context) {
    final state = context.read<ObjectionsCubit>().state;

    if (!_hasConfirmedSubmission(context, state)) {
      return;
    }

    context.push(RouteNames.objectionDetail(state.selectedObjection!.id));
  }

  static const Color _removedText = Color(0xFF991B1B);
  static const Color _addedText = Color(0xFF065F46);

  Widget _buildTopBar(
    BuildContext context, {
    required String title,
    required String subtitle,
  }) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFFFFF), Color(0xFFEAF4FC)],
        ),
        border: Border(bottom: BorderSide(color: AppColors.dividerBorder)),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.pageHorizontalPadding,
        vertical: AppDimensions.spaceMD,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.titleLarge?.copyWith(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.35,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(BuildContext context, String label, String value) {
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 92,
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

  Widget _buildDiffBlock(
    BuildContext context, {
    required String label,
    required String value,
    required bool isRemoved,
  }) {
    final accent = isRemoved ? _removedText : _addedText;
    final borderColor = isRemoved
        ? AppColors.errorRed.withValues(alpha: 0.24)
        : AppColors.successGreen.withValues(alpha: 0.28);
    final textTheme = Theme.of(context).textTheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppDimensions.spaceSM),
      decoration: BoxDecoration(
        color: (isRemoved ? AppColors.diffRemovedBg : AppColors.diffAddedBg)
            .withValues(alpha: 0.72),
        borderRadius: const BorderRadius.all(Radius.circular(11)),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: textTheme.labelMedium?.copyWith(
              color: accent,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: textTheme.bodyMedium?.copyWith(
              color: AppColors.textPrimary,
              fontWeight: isRemoved ? FontWeight.w400 : FontWeight.w600,
              decoration: isRemoved
                  ? TextDecoration.lineThrough
                  : TextDecoration.none,
              decorationColor: accent,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConfirmationCard(
    BuildContext context,
    ObjectionEntity objection,
  ) {
    final textTheme = Theme.of(context).textTheme;
    final explanation = objection.explanation?.trim();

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
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(
            Radius.circular(AppDimensions.radiusMD),
          ),
          side: BorderSide(color: AppColors.dividerBorder),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.pageHorizontalPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Text(
                    'Objection Summary',
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.25,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const Spacer(),
                  ObjectionStatusBadge(status: objection.status),
                ],
              ),
              const SizedBox(height: 12),
              _summaryRow(context, 'Course', objection.courseCode),
              _summaryRow(context, 'Note', objection.noteTitle),
              _summaryRow(context, 'Note Owner', objection.noteOwnerName),
              const Divider(height: 22, color: AppColors.dividerBorder),
              _buildDiffBlock(
                context,
                label: 'Erroneous OCR Snippet',
                value: objection.erroneousSnippet,
                isRemoved: true,
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 6),
                child: Icon(
                  Icons.arrow_downward_rounded,
                  size: 18,
                  color: AppColors.textMuted,
                ),
              ),
              _buildDiffBlock(
                context,
                label: 'Proposed Correction',
                value: objection.proposedCorrection,
                isRemoved: false,
              ),
              if (explanation != null && explanation.isNotEmpty) ...[
                const SizedBox(height: AppDimensions.spaceMD),
                Text(
                  'Your Explanation',
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.all(AppDimensions.spaceSM),
                  decoration: const BoxDecoration(
                    color: AppColors.scaffoldBackground,
                    borderRadius: BorderRadius.all(Radius.circular(10)),
                    border: Border.fromBorderSide(
                      BorderSide(color: AppColors.dividerBorder),
                    ),
                  ),
                  child: Text(
                    explanation,
                    style: textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                      height: 1.45,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: AppDimensions.spaceMD),
              Text(
                'Your objection is now In Review. '
                'Only the Note Owner, excluding the '
                'submitter, can approve or reject '
                'the proposed correction. The OCR text '
                'has not been patched yet.',
                style: textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDemoTip(BuildContext context, ObjectionEntity objection) {
    final textTheme = Theme.of(context).textTheme;
    final ownerSubmittedObjection =
        objection.noteOwnerId == objection.submitterId;

    return DecoratedBox(
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.all(Radius.circular(14)),
        boxShadow: AppColors.softCardShadows,
      ),
      child: Card(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: AppColors.cardSurface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(14)),
          side: BorderSide(color: AppColors.dividerBorder),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.spaceMD),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: AppColors.accentSkySurface,
                      borderRadius: const BorderRadius.all(Radius.circular(8)),
                      border: Border.all(color: const Color(0xFFBAE6FD)),
                    ),
                    child: const Icon(
                      Icons.lightbulb_outline_rounded,
                      size: 17,
                      color: AppColors.accentSky,
                    ),
                  ),
                  const SizedBox(width: AppDimensions.spaceXS),
                  Expanded(
                    child: Text(
                      'Demo Evaluation Tip',
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                ownerSubmittedObjection
                    ? 'Submitters cannot review their '
                          'own objections, even when they '
                          'are the Note Owner.'
                    : 'Want to test approving this '
                          'objection right now? Switch to '
                          '${objection.noteOwnerName} '
                          'using the Demo Account Switcher '
                          'in Profile.',
                style: textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                  height: 1.45,
                ),
              ),
              if (!ownerSubmittedObjection) ...[
                const SizedBox(height: AppDimensions.spaceSM),
                RotaPrimaryButton(
                  label: 'Open Profile Demo Switcher',
                  isOutlined: true,
                  icon: Icons.switch_account_outlined,
                  onPressed: () {
                    context.go(RouteNames.profilePath);
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUnavailableView(BuildContext context, ObjectionsState state) {
    final textTheme = Theme.of(context).textTheme;
    final busy =
        state.status == ObjectionsCubitStatus.submitting ||
        state.status == ObjectionsCubitStatus.reviewing;

    return Column(
      children: [
        _buildTopBar(
          context,
          title: 'Confirmation Unavailable',
          subtitle: 'Objection submission status',
        ),
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.pageHorizontalPadding,
            vertical: AppDimensions.spaceXL,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  borderRadius: BorderRadius.all(
                    Radius.circular(AppDimensions.radiusMD),
                  ),
                  boxShadow: AppColors.softCardShadows,
                ),
                child: Card(
                  elevation: 0,
                  margin: EdgeInsets.zero,
                  color: AppColors.cardSurface,
                  surfaceTintColor: Colors.transparent,
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.all(
                      Radius.circular(AppDimensions.radiusMD),
                    ),
                    side: BorderSide(color: AppColors.dividerBorder),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(AppDimensions.spaceLG),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (busy)
                          const Center(
                            child: CircularProgressIndicator(
                              color: AppColors.accentSky,
                            ),
                          )
                        else
                          Center(
                            child: Container(
                              width: 68,
                              height: 68,
                              decoration: BoxDecoration(
                                color: AppColors.warningSurface,
                                borderRadius: const BorderRadius.all(
                                  Radius.circular(20),
                                ),
                                border: Border.all(
                                  color: AppColors.warningAmber.withValues(
                                    alpha: 0.35,
                                  ),
                                ),
                              ),
                              child: const Icon(
                                Icons.info_outline_rounded,
                                size: 32,
                                color: Color(0xFF92400E),
                              ),
                            ),
                          ),
                        const SizedBox(height: AppDimensions.spaceMD),
                        Text(
                          busy
                              ? 'An objection operation is currently in progress.'
                              : 'No confirmed objection submission is available for the active account.',
                          textAlign: TextAlign.center,
                          style: textTheme.bodyMedium?.copyWith(
                            color: AppColors.textSecondary,
                            height: 1.45,
                          ),
                        ),
                        const SizedBox(height: AppDimensions.spaceLG),
                        RotaPrimaryButton(
                          label: 'Back to Objections Hub',
                          isOutlined: true,
                          onPressed: busy
                              ? null
                              : () => _goToObjectionsHub(context),
                        ),
                      ],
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

  Widget _buildSuccessView(BuildContext context, ObjectionEntity objection) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      children: [
        _buildTopBar(
          context,
          title: 'Objection Submitted',
          subtitle: 'Queued for Note Owner review',
        ),
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.pageHorizontalPadding,
            vertical: AppDimensions.spaceLG,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 76,
                      height: 76,
                      decoration: BoxDecoration(
                        color: AppColors.successSurface,
                        borderRadius: const BorderRadius.all(
                          Radius.circular(22),
                        ),
                        border: Border.all(
                          color: AppColors.successGreen.withValues(alpha: 0.3),
                        ),
                      ),
                      child: const Icon(
                        Icons.check_circle_outline_rounded,
                        color: _addedText,
                        size: 38,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppDimensions.spaceMD),
                  Text(
                    'Objection Successfully Submitted',
                    textAlign: TextAlign.center,
                    style: textTheme.headlineSmall?.copyWith(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.4,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Your proposed correction has been sent to ${objection.noteOwnerName} for review.',
                    textAlign: TextAlign.center,
                    style: textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: AppDimensions.spaceLG),
                  _buildConfirmationCard(context, objection),
                  const SizedBox(height: 14),
                  _buildDemoTip(context, objection),
                  const SizedBox(height: AppDimensions.spaceLG),
                  RotaPrimaryButton(
                    label: 'View Objection Detail',
                    icon: Icons.fact_check_outlined,
                    onPressed: () => _openObjectionDetail(context),
                  ),
                  const SizedBox(height: 10),
                  RotaPrimaryButton(
                    label: 'Back to Objections Hub',
                    isOutlined: true,
                    onPressed: () => _goToObjectionsHub(context),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    context.watch<AuthCubit>();

    return BlocBuilder<ObjectionsCubit, ObjectionsState>(
      builder: (context, state) {
        final confirmed = _hasConfirmedSubmission(context, state);

        return Scaffold(
          backgroundColor: AppColors.scaffoldBackground,
          body: SafeArea(
            child: SingleChildScrollView(
              child: confirmed
                  ? _buildSuccessView(context, state.selectedObjection!)
                  : _buildUnavailableView(context, state),
            ),
          ),
        );
      },
    );
  }
}