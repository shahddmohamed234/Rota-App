/*
 * ============================================================================
 * FILE: lib/features/profile/presentation/widgets/settings_menu_tile.dart
 * OWNER: Developer 2 (UI/UX & Design Lead)
 * PHASE: Phase 2 — Local Data Layer, Cubits, Feature Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Reusable rounded navigation menu row for `ProfilePage` settings options
 * (`Edit Profile`, `Change Password`, `Local Notifications`, `Saved Notes`,
 * `About ROTA`, and `Log Out`).
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/constants/app_colors.dart`
 * - `lib/core/constants/app_dimensions.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - UI Identity Constraint: Consistent Dark Navy Blue & Turquoise icon containers
 *   with optional unread count badge or danger styling for Log Out.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class SettingsMenuTile extends StatelessWidget`:
 *    - Properties:
 *      - `final IconData icon;`
 *      - `final String title;`
 *      - `final String? subtitle;`
 *      - `final int? badgeCount;`
 *      - `final bool isDestructive;`
 *      - `final VoidCallback onTap;`
 * 2. Layout:
 *    - `ListTile` inside a rounded card border with leading colored icon box,
 *      bold title (red if `isDestructive`), optional subtitle, optional
 *      Turquoise badge circle when `badgeCount != null && badgeCount! > 0`, and
 *      trailing chevron arrow.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [x] Implement `SettingsMenuTile` supporting badge counts and destructive logout styling.
 * ============================================================================
 */

import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';

class SettingsMenuTile extends StatelessWidget {
  const SettingsMenuTile({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.badgeCount,
    this.isDestructive = false,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final String? subtitle;
  final int? badgeCount;
  final bool isDestructive;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final count = badgeCount ?? 0;
    final description = subtitle;
    final actionColor = isDestructive
        ? colors.onErrorContainer
        : AppColors.primaryNavy;
    const shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(AppDimensions.radiusMD)),
      side: BorderSide(color: AppColors.dividerBorder),
    );

    return Card(
      margin: EdgeInsets.zero,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        shape: shape,
        onTap: onTap,
        minTileHeight: kMinInteractiveDimension,
        minVerticalPadding: AppDimensions.spaceXS,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.spaceSM,
        ),
        horizontalTitleGap: AppDimensions.spaceXS,
        leading: ExcludeSemantics(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: isDestructive
                  ? colors.errorContainer
                  : AppColors.accentTurquoiseSurface,
              borderRadius: BorderRadius.circular(AppDimensions.radiusSM),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppDimensions.spaceXS),
              child: Icon(icon, size: AppDimensions.iconMD, color: actionColor),
            ),
          ),
        ),
        title: Text(title),
        titleTextStyle: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.bold,
          color: actionColor,
        ),
        subtitle: description == null ? null : Text(description),
        subtitleTextStyle: theme.textTheme.bodyMedium?.copyWith(
          color: AppColors.textSecondary,
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (count > 0)
              DecoratedBox(
                decoration: const ShapeDecoration(
                  color: AppColors.accentTurquoise,
                  shape: StadiumBorder(),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.spaceXS,
                    vertical: AppDimensions.spaceXXS,
                  ),
                  child: Text(
                    count > 99 ? '99+' : '$count',
                    semanticsLabel: count == 1
                        ? '1 unread notification'
                        : '$count unread notifications',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: AppColors.primaryNavy,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            const ExcludeSemantics(
              child: Icon(
                Icons.chevron_right,
                size: AppDimensions.iconMD,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
