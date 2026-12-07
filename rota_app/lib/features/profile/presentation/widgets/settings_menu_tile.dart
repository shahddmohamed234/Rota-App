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
        : AppColors.textPrimary;
    final iconColor = isDestructive
        ? colors.onErrorContainer
        : count > 0
        ? const Color(0xFF007A91)
        : AppColors.primaryNavy;
    const shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(14)),
      side: BorderSide(color: AppColors.dividerBorder),
    );

    return Card(
      margin: EdgeInsets.zero,
      color: AppColors.cardSurface,
      surfaceTintColor: Colors.transparent,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        shape: shape,
        onTap: onTap,
        minTileHeight: 58,
        minVerticalPadding: AppDimensions.spaceXS,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14),
        horizontalTitleGap: 12,
        leading: ExcludeSemantics(
          child: Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: isDestructive
                  ? colors.errorContainer
                  : count > 0
                  ? AppColors.accentTurquoiseSurface
                  : AppColors.elevatedSurface,
              borderRadius: const BorderRadius.all(Radius.circular(10)),
            ),
            child: Icon(icon, size: 19, color: iconColor),
          ),
        ),
        title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
        titleTextStyle: theme.textTheme.titleSmall?.copyWith(
          fontSize: 14.5,
          fontWeight: FontWeight.w600,
          color: actionColor,
        ),
        subtitle: description == null
            ? null
            : Text(description, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitleTextStyle: theme.textTheme.bodySmall?.copyWith(
          color: AppColors.textSecondary,
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (count > 0) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: const BoxDecoration(
                  color: AppColors.primaryNavy,
                  borderRadius: BorderRadius.all(
                    Radius.circular(AppDimensions.radiusPill),
                  ),
                ),
                child: Text(
                  count > 99 ? '99+' : '$count',
                  semanticsLabel: count == 1
                      ? '1 unread notification'
                      : '$count unread notifications',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: AppColors.textOnNavy,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 6),
            ],
            const ExcludeSemantics(
              child: Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
