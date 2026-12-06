/*
 * ============================================================================
 * FILE: lib/features/objections/presentation/pages/objection_confirmation_page.dart
 * OWNER: Developer 6 (Feature Screens & QA Lead)
 * PHASE: Phase 3 — Screens & App Wiring
 * ============================================================================
 *
 * PURPOSE:
 * Post-submission confirmation screen displayed after a student submits an OCR
 * objection (`In Review`), summarizing the submitted diff, naming the Note
 * Owner who must review it, and offering a direct shortcut to test Note Owner
 * approval via the Profile Demo Account Switcher.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/constants/app_colors.dart`
 * - `lib/core/constants/app_dimensions.dart`
 * - `lib/core/router/route_names.dart`
 * - `lib/core/widgets/rota_primary_button.dart`
 * - `lib/core/widgets/rota_wave_header.dart`
 * - `lib/features/objections/presentation/cubit/objections_cubit.dart`
 * - `lib/features/objections/presentation/cubit/objections_state.dart`
 * - `lib/features/objections/presentation/widgets/objection_status_badge.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 4 (Human-in-the-Loop OCR Objections & Note Owner Approval): Explains
 *   that the objection is now `In Review` and can only be approved or rejected
 *   by the Note Owner (`selectedObjection.noteOwnerName`).
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class ObjectionConfirmationPage extends StatelessWidget`:
 *    - Reads `state.selectedObjection` from `ObjectionsCubit`.
 * 2. UI Layout:
 *    - `RotaWaveHeader(title: 'Objection Submitted', subtitle: 'Queued for Note Owner review')`
 *    - Confirmation Card:
 *      - `ObjectionStatusBadge(status: ObjectionStatus.inReview)`
 *      - Note title, Note Owner name (`objection.noteOwnerName`), erroneous snippet -> proposed correction summary.
 *      - Demo Evaluation Tip Box: `"Want to test approving this objection right now? Switch to ${objection.noteOwnerName} using the Demo Account Switcher in Profile."`
 *    - Primary CTA: `RotaPrimaryButton(label: 'View Objection Detail', onPressed: () => context.go('/objections/detail/${objection.id}'))`
 *    - Secondary CTA: `RotaPrimaryButton(label: 'Back to Objections Hub', isOutlined: true, onPressed: () => context.go(RouteNames.objectionsPath))`
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `ObjectionConfirmationPage` displaying the newly created `In Review` objection summary and navigation actions.
 * ============================================================================
 */

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/enums/objection_status.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/widgets/rota_primary_button.dart';
import '../../../../core/widgets/rota_wave_header.dart';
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

  Widget _buildDiffBlock({
    required String label,
    required String value,
    required bool isRemoved,
  }) {
    final color = isRemoved ? AppColors.errorRed : AppColors.successGreen;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isRemoved ? AppColors.diffRemovedBg : AppColors.diffAddedBg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(color: color, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              color: color,
              decoration: isRemoved
                  ? TextDecoration.lineThrough
                  : TextDecoration.none,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConfirmationCard(ObjectionEntity objection) {
    final explanation = objection.explanation?.trim();

    return Card(
      color: AppColors.cardSurface,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(child: ObjectionStatusBadge(status: objection.status)),
            const SizedBox(height: 16),
            const Text(
              'Objection Summary',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.primaryNavy,
              ),
            ),
            const SizedBox(height: 12),
            Text('Course: ${objection.courseCode}'),
            const SizedBox(height: 8),
            Text('Note: ${objection.noteTitle}'),
            const SizedBox(height: 8),
            Text('Note Owner: ${objection.noteOwnerName}'),
            const SizedBox(height: 16),
            _buildDiffBlock(
              label: 'Erroneous OCR Snippet',
              value: objection.erroneousSnippet,
              isRemoved: true,
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Icon(Icons.arrow_downward, color: AppColors.textSecondary),
            ),
            _buildDiffBlock(
              label: 'Proposed Correction',
              value: objection.proposedCorrection,
              isRemoved: false,
            ),
            if (explanation != null && explanation.isNotEmpty) ...[
              const SizedBox(height: 16),
              const Text(
                'Your Explanation',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryNavy,
                ),
              ),
              const SizedBox(height: 8),
              Text(explanation),
            ],
            const SizedBox(height: 16),
            const Text(
              'Your objection is now In Review. '
              'Only the Note Owner, excluding the '
              'submitter, can approve or reject '
              'the proposed correction. The OCR text '
              'has not been patched yet.',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDemoTip(BuildContext context, ObjectionEntity objection) {
    final ownerSubmittedObjection =
        objection.noteOwnerId == objection.submitterId;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.accentTurquoiseSurface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.lightbulb_outline, color: AppColors.primaryNavy),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Demo Evaluation Tip',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryNavy,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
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
            style: const TextStyle(color: AppColors.primaryNavy),
          ),
          if (!ownerSubmittedObjection) ...[
            const SizedBox(height: 12),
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
    );
  }

  Widget _buildUnavailableView(BuildContext context, ObjectionsState state) {
    final busy =
        state.status == ObjectionsCubitStatus.submitting ||
        state.status == ObjectionsCubitStatus.reviewing;

    return Column(
      children: [
        const RotaWaveHeader(
          title: 'Confirmation Unavailable',
          subtitle: 'Objection submission status',
        ),
        Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (busy)
                const Center(child: CircularProgressIndicator())
              else
                const Icon(
                  Icons.info_outline,
                  size: 60,
                  color: AppColors.warningAmber,
                ),
              const SizedBox(height: 16),
              Text(
                busy
                    ? 'An objection operation '
                          'is currently in progress.'
                    : 'No confirmed objection '
                          'submission is available '
                          'for the active account.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 24),
              RotaPrimaryButton(
                label: 'Back to Objections Hub',
                isOutlined: true,
                onPressed: busy ? null : () => _goToObjectionsHub(context),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSuccessView(BuildContext context, ObjectionEntity objection) {
    return Column(
      children: [
        const RotaWaveHeader(
          title: 'Objection Submitted',
          subtitle: 'Queued for Note Owner review',
        ),
        Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: const BoxDecoration(
                    color: AppColors.successSurface,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_circle_outline,
                    color: AppColors.successGreen,
                    size: 60,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Objection Successfully Submitted',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryNavy,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Your proposed correction has been '
                'sent to ${objection.noteOwnerName} '
                'for review.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 24),
              _buildConfirmationCard(objection),
              const SizedBox(height: 16),
              _buildDemoTip(context, objection),
              const SizedBox(height: 24),
              RotaPrimaryButton(
                label: 'View Objection Detail',
                icon: Icons.fact_check_outlined,
                onPressed: () => _openObjectionDetail(context),
              ),
              const SizedBox(height: 12),
              RotaPrimaryButton(
                label: 'Back to Objections Hub',
                isOutlined: true,
                onPressed: () => _goToObjectionsHub(context),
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
