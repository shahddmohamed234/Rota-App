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
        ? AppColors.accentSky
        : AppColors.primaryNavy;
    const shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(14)),
      side: BorderSide(color: AppColors.dividerBorder),
    );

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
                    ? AppColors.accentSkySurface
                    : AppColors.elevatedSurface,
                borderRadius: const BorderRadius.all(Radius.circular(10)),
                border: !isDestructive && count > 0
                    ? Border.all(color: const Color(0xFFBAE6FD))
                    : null,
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
              : Text(
                  description,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
          subtitleTextStyle: theme.textTheme.bodySmall?.copyWith(
            color: AppColors.textSecondary,
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (count > 0) ...[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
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
      ),
    );
  }
}