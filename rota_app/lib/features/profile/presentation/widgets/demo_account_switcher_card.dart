/*
 * ============================================================================
 * FILE: lib/features/profile/presentation/widgets/demo_account_switcher_card.dart
 * OWNER: Developer 2 (UI/UX & Design Lead)
 * PHASE: Phase 2 — Local Data Layer, Cubits, Feature Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Renders the dedicated **Demo Account Switcher** card on `ProfilePage`
 * required by **Business Rule 4**, allowing live demonstration and testing of
 * Human-in-the-Loop OCR Objections by toggling the active session between
 * **Student A (Note Owner)** and **Student B (Objection Submitter / Reviewer)**
 * with a single tap.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/constants/app_colors.dart`
 * - `lib/core/constants/app_dimensions.dart`
 * - `lib/core/constants/app_strings.dart`
 * - `lib/features/auth/domain/entities/user_entity.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 4 (Human-in-the-Loop OCR Objections & Note Owner Approval — Demo Account Switcher):
 *   Enables instant switching between seeded `.edu.tr` accounts (e.g., Student A
 *   `user_student_a` <-> Student B `user_student_b`) so evaluators can submit
 *   an objection as Student B, switch to Student A (Note Owner), approve the
 *   objection, and watch the note's searchable OCR text get patched in Hive.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class DemoAccountSwitcherCard extends StatelessWidget`:
 *    - Properties:
 *      - `final UserEntity currentUser;`
 *      - `final List<UserEntity> availableDemoAccounts;`
 *      - `final ValueChanged<String> onSwitchAccount;`
 * 2. Layout:
 *    - Rounded card with Dark Navy Blue & Turquoise border and a `"LIVE EVALUATION TOOL • RULE 4"` pill badge.
 *    - Title: `AppStrings.demoSwitcherTitle` (`"Demo Account Switcher (Live Evaluation)"`).
 *    - Subtitle: `AppStrings.demoSwitcherSubtitle`.
 *    - Account Selector Tiles for each `UserEntity` in `availableDemoAccounts`:
 *      - Displays avatar initials, `account.fullName`, `account.email`, role hint (`account.id == 'user_student_a' ? 'Student A — Default Note Owner' : 'Student B — Peer Reviewer / Submitter'`), and an `"Active"` green badge or `"Switch"` Turquoise button invoking `onSwitchAccount(account.id)`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [x] Implement `DemoAccountSwitcherCard` listing seeded `.edu` demo accounts and highlighting the active account.
 * ============================================================================
 */

import 'package:flutter/material.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../auth/domain/entities/user_entity.dart';

/// Renders the authenticated account and the demo accounts supplied by the parent.
/// The parent owns authentication changes and refreshes user-specific state
/// after a successful switch.
class DemoAccountSwitcherCard extends StatelessWidget {
  const DemoAccountSwitcherCard({
    super.key,
    required this.currentUser,
    required this.availableDemoAccounts,
    required this.onSwitchAccount,
  });

  final UserEntity currentUser;
  final List<UserEntity> availableDemoAccounts;
  final ValueChanged<String> onSwitchAccount;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final seenIds = {currentUser.id};
    final alternatives = [
      for (final account in availableDemoAccounts)
        if (account.id.trim().isNotEmpty && seenIds.add(account.id)) account,
    ];

    return Card(
      color: AppColors.cardSurface,
      margin: EdgeInsets.zero,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(AppDimensions.radiusMD)),
        side: BorderSide(color: AppColors.accentTurquoise),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.spaceMD),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppDimensions.spaceSM,
          children: [
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: _badge(
                'LIVE EVALUATION TOOL • RULE 4',
                AppColors.accentTurquoiseSurface,
              ),
            ),
            Semantics(
              container: true,
              header: true,
              child: Text(
                AppStrings.demoSwitcherTitle,
                style: textTheme.titleMedium?.copyWith(
                  color: AppColors.primaryNavy,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const Text(
              AppStrings.demoSwitcherSubtitle,
              style: TextStyle(color: AppColors.textSecondary),
            ),
            _accountTile(context, currentUser),
            for (final account in alternatives) _accountTile(context, account),
            if (alternatives.isEmpty)
              const Text(
                'No other demo accounts available.',
                style: TextStyle(color: AppColors.textSecondary),
              ),
          ],
        ),
      ),
    );
  }

  Widget _accountTile(BuildContext context, UserEntity account) {
    final isActive = account.id == currentUser.id;
    final name = account.fullName.trim();
    final email = account.email.trim();
    final initials = account.initials;
    final role = switch (account.id) {
      AppConfig.demoStudentAId => 'Student A — Default Note Owner',
      AppConfig.demoStudentBId => 'Student B — Peer Reviewer / Submitter',
      _ => null,
    };
    final label = name.isNotEmpty
        ? name
        : email.isNotEmpty
        ? email
        : role ?? (isActive ? 'Current account' : 'Demo account');
    final actionLabel = [
      label,
      if (email.isNotEmpty && email != label) email,
      if (email.isEmpty && role != null && role != label) role,
    ].join(', ');
    const secondary = TextStyle(color: AppColors.textSecondary);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.elevatedSurface,
        borderRadius: BorderRadius.circular(AppDimensions.radiusSM),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.spaceSM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppDimensions.spaceXS,
          children: [
            MergeSemantics(
              child: Semantics(
                selected: isActive,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppDimensions.spaceXS,
                  children: [
                    ExcludeSemantics(
                      child: CircleAvatar(
                        radius: AppDimensions.spaceMD,
                        backgroundColor: AppColors.primaryNavy,
                        foregroundColor: AppColors.accentTurquoiseLight,
                        child: initials.isEmpty
                            ? const Icon(
                                Icons.person_outline,
                                size: AppDimensions.iconSM,
                              )
                            : Padding(
                                padding: const EdgeInsets.all(
                                  AppDimensions.spaceXXS,
                                ),
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(initials),
                                ),
                              ),
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: AppDimensions.spaceXXS,
                        children: [
                          Text(
                            label,
                            style: Theme.of(context).textTheme.titleSmall
                                ?.copyWith(
                                  color: AppColors.primaryNavy,
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          if (email.isNotEmpty && email != label)
                            Text(email, style: secondary),
                          if (role != null && role != label)
                            Text(role, style: secondary),
                          if (isActive)
                            _badge('Active', AppColors.successSurface),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (!isActive)
              FilledButton(
                onPressed: () => onSwitchAccount(account.id),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.square(kMinInteractiveDimension),
                  visualDensity: VisualDensity.standard,
                  tapTargetSize: MaterialTapTargetSize.padded,
                  backgroundColor: AppColors.accentTurquoise,
                  foregroundColor: AppColors.primaryNavy,
                ),
                child: Text(
                  'Switch',
                  semanticsLabel: 'Switch to $actionLabel',
                  textAlign: TextAlign.center,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _badge(String label, Color color) {
    return DecoratedBox(
      decoration: ShapeDecoration(color: color, shape: const StadiumBorder()),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.spaceSM,
          vertical: AppDimensions.spaceXXS,
        ),
        child: Text(
          label,
          style: const TextStyle(
            color: AppColors.primaryNavy,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
