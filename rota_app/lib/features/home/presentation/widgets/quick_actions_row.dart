import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';

class QuickActionsRow extends StatelessWidget {
  const QuickActionsRow({
    super.key,
    required this.onUploadTap,
    required this.onSearchTap,
    required this.onSavedNotesTap,
    required this.onObjectionsTap,
    required this.pendingObjectionsCount,
  });

  final VoidCallback onUploadTap;
  final VoidCallback onSearchTap;
  final VoidCallback onSavedNotesTap;
  final VoidCallback onObjectionsTap;
  final int pendingObjectionsCount;

  static const double _minFourColumnCardWidth = 78;

  @override
  Widget build(BuildContext context) {
    final labelSize = Theme.of(context).textTheme.labelMedium?.fontSize ?? 12;
    final labelScale =
        MediaQuery.textScalerOf(context).scale(labelSize) / labelSize;
    final hasPending = pendingObjectionsCount > 0;
    final actions = [
      _QuickActionCard(
        label: 'Upload Note',
        icon: Icons.upload_file_rounded,
        iconBackground: AppColors.accentSkySurface,
        iconBorder: const Color(0xFFBAE6FD),
        iconColor: AppColors.accentSky,
        onPressed: onUploadTap,
      ),
      _QuickActionCard(
        label: 'OCR Search',
        icon: Icons.manage_search_rounded,
        iconBackground: const Color(0xFFCCFBF1),
        iconBorder: const Color(0xFF99F6E4),
        iconColor: const Color(0xFF0F766E),
        onPressed: onSearchTap,
      ),
      _QuickActionCard(
        label: 'Saved Notes',
        icon: Icons.bookmarks_outlined,
        iconBackground: const Color(0xFFFEF3C7),
        iconBorder: const Color(0xFFFDE68A),
        iconColor: const Color(0xFFB45309),
        onPressed: onSavedNotesTap,
      ),
      _QuickActionCard(
        label: 'Objections',
        icon: Icons.rate_review_outlined,
        iconBackground: hasPending
            ? const Color(0xFFFEE2E2)
            : const Color(0xFFE0E7FF),
        iconBorder: hasPending
            ? const Color(0xFFFECACA)
            : const Color(0xFFC7D2FE),
        iconColor: hasPending
            ? const Color(0xFFDC2626)
            : const Color(0xFF4338CA),
        onPressed: onObjectionsTap,
        pendingCount: pendingObjectionsCount,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 10.0;
        final columns =
            labelScale < 1.5 &&
                constraints.maxWidth >=
                    4 * _minFourColumnCardWidth * labelScale.clamp(1.0, 1.5) +
                        3 * gap
            ? 4
            : 2;

        return Column(
          mainAxisSize: MainAxisSize.min,
          spacing: gap,
          children: [
            for (var start = 0; start < actions.length; start += columns)
              IntrinsicHeight(
                child: Row(
                  spacing: gap,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final action in actions.skip(start).take(columns))
                      Expanded(child: action),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({
    required this.label,
    required this.icon,
    required this.iconBackground,
    required this.iconBorder,
    required this.iconColor,
    required this.onPressed,
    this.pendingCount = 0,
  });

  final String label;
  final IconData icon;
  final Color iconBackground;
  final Color iconBorder;
  final Color iconColor;
  final VoidCallback onPressed;
  final int pendingCount;

  @override
  Widget build(BuildContext context) {
    final hasPending = pendingCount > 0;
    final textTheme = Theme.of(context).textTheme;

    return Semantics(
      button: true,
      label: hasPending ? '$label, $pendingCount pending' : label,
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          borderRadius: BorderRadius.all(Radius.circular(15)),
          boxShadow: AppColors.softCardShadows,
        ),
        child: Material(
          color: AppColors.cardSurface,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(15)),
            side: BorderSide(color: AppColors.dividerBorder),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.spaceXS,
                vertical: 14,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: iconBackground,
                          borderRadius: const BorderRadius.all(
                            Radius.circular(13),
                          ),
                          border: Border.all(color: iconBorder),
                        ),
                        child: Icon(icon, size: 21, color: iconColor),
                      ),
                      if (hasPending)
                        Positioned(
                          top: -5,
                          right: -7,
                          child: Container(
                            constraints: const BoxConstraints(
                              minWidth: 20,
                              minHeight: 20,
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 5,
                              vertical: 1,
                            ),
                            alignment: Alignment.center,
                            decoration: const BoxDecoration(
                              color: AppColors.errorRed,
                              borderRadius: BorderRadius.all(
                                Radius.circular(AppDimensions.radiusPill),
                              ),
                              border: Border.fromBorderSide(
                                BorderSide(
                                  color: AppColors.cardSurface,
                                  width: 1.5,
                                ),
                              ),
                            ),
                            child: Text(
                              pendingCount > 99 ? '99+' : '$pendingCount',
                              style: textTheme.labelSmall?.copyWith(
                                color: AppColors.textOnNavy,
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                height: 1.1,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    label,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.labelMedium?.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                      height: 1.2,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}