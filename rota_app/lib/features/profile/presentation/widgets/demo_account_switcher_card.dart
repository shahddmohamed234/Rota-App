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

  static const Color _activeText = Color(0xFF065F46);

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final seenIds = {currentUser.id};
    final alternatives = [
      for (final account in availableDemoAccounts)
        if (account.id.trim().isNotEmpty && seenIds.add(account.id)) account,
    ];

    return DecoratedBox(
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.all(Radius.circular(AppDimensions.radiusMD)),
        boxShadow: AppColors.softCardShadows,
      ),
      child: Card(
        elevation: 0,
        color: AppColors.cardSurface,
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(
            Radius.circular(AppDimensions.radiusMD),
          ),
          side: BorderSide(color: Color(0xFFBAE6FD)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.spaceMD),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 10,
            children: [
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: const BoxDecoration(
                    color: AppColors.accentSkySurface,
                    borderRadius: BorderRadius.all(Radius.circular(6)),
                    border: Border.fromBorderSide(
                      BorderSide(color: Color(0xFFBAE6FD)),
                    ),
                  ),
                  child: Text(
                    'LIVE EVALUATION TOOL • RULE 4',
                    style: textTheme.labelSmall?.copyWith(
                      fontSize: 10.5,
                      color: AppColors.accentSky,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ),
              Semantics(
                container: true,
                header: true,
                child: Text(
                  AppStrings.demoSwitcherTitle,
                  style: textTheme.titleMedium?.copyWith(
                    fontSize: 16,
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.25,
                  ),
                ),
              ),
              Text(
                AppStrings.demoSwitcherSubtitle,
                style: textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                  height: 1.42,
                ),
              ),
              _accountTile(context, currentUser),
              for (final account in alternatives)
                _accountTile(context, account),
              if (alternatives.isEmpty)
                Text(
                  'No other demo accounts available.',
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

  Widget _accountTile(BuildContext context, UserEntity account) {
    final textTheme = Theme.of(context).textTheme;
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

    final statusControl = isActive
        ? Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.successSurface,
              borderRadius: const BorderRadius.all(
                Radius.circular(AppDimensions.radiusPill),
              ),
              border: Border.all(
                color: AppColors.successGreen.withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const ExcludeSemantics(
                  child: Icon(
                    Icons.check_circle_rounded,
                    size: 13,
                    color: _activeText,
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  'Active',
                  style: textTheme.labelSmall?.copyWith(
                    color: _activeText,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          )
        : FilledButton(
            onPressed: () => onSwitchAccount(account.id),
            style: FilledButton.styleFrom(
              minimumSize: const Size(74, 38),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              visualDensity: VisualDensity.standard,
              tapTargetSize: MaterialTapTargetSize.padded,
              backgroundColor: AppColors.primaryNavy,
              foregroundColor: AppColors.textOnNavy,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(10)),
              ),
              textStyle: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
            child: Text(
              'Switch',
              semanticsLabel: 'Switch to $actionLabel',
              textAlign: TextAlign.center,
            ),
          );

    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.scaffoldBackground,
        borderRadius: const BorderRadius.all(Radius.circular(12)),
        border: Border.all(
          color: isActive
              ? AppColors.successGreen.withValues(alpha: 0.35)
              : AppColors.dividerBorder,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.spaceSM),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: MergeSemantics(
                child: Semantics(
                  selected: isActive,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ExcludeSemantics(
                        child: Container(
                          width: 38,
                          height: 38,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: isActive
                                ? AppColors.primaryNavy
                                : AppColors.elevatedSurface,
                            borderRadius: const BorderRadius.all(
                              Radius.circular(10),
                            ),
                          ),
                          child: initials.isEmpty
                              ? Icon(
                                  Icons.person_outline_rounded,
                                  size: 18,
                                  color: isActive
                                      ? AppColors.textOnNavy
                                      : AppColors.primaryNavy,
                                )
                              : Padding(
                                  padding: const EdgeInsets.all(4),
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      initials,
                                      style: textTheme.labelMedium?.copyWith(
                                        color: isActive
                                            ? AppColors.textOnNavy
                                            : AppColors.primaryNavy,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 2,
                          children: [
                            Text(
                              label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.titleSmall?.copyWith(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            if (email.isNotEmpty && email != label)
                              Text(
                                email,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.bodySmall?.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            if (role != null && role != label)
                              Text(
                                role,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.labelSmall?.copyWith(
                                  color: AppColors.textMuted,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppDimensions.spaceXS),
            statusControl,
          ],
        ),
      ),
    );
  }
}