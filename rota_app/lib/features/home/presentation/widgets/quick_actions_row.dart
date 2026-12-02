/*
 * ============================================================================
 * FILE: lib/features/home/presentation/widgets/quick_actions_row.dart
 * OWNER: Developer 2 (UI/UX & Design Lead)
 * PHASE: Phase 2 — Local Data Layer, Cubits, Feature Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Renders the 4 quick-action shortcut tiles on `HomeDashboardPage`:
 * `Upload Note (OCR)`, `Full-Text Search`, `Saved Notes`, and `OCR Objections`.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/constants/app_colors.dart`
 * - `lib/core/constants/app_dimensions.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - UI Identity Constraint: Gives one-tap access to ROTA's core workflows with
 *   Dark Navy Blue and Turquoise icon badges and zero Karma counters.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class QuickActionsRow extends StatelessWidget`:
 *    - Callbacks:
 *      - `final VoidCallback onUploadTap;`
 *      - `final VoidCallback onSearchTap;`
 *      - `final VoidCallback onSavedNotesTap;`
 *      - `final VoidCallback onObjectionsTap;`
 *      - `final int pendingObjectionsCount;`
 * 2. Layout:
 *    - `Row` of 4 expanded rounded white action cards with Turquoise/Navy icons
 *      and concise labels (`"Upload Note"`, `"OCR Search"`, `"Saved Notes"`, `"Objections"`).
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `QuickActionsRow` with 4 equal-width shortcut cards.
 * ============================================================================
 */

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

  static const double _minFourColumnCardWidth = 76;

  @override
  Widget build(BuildContext context) {
    final labelSize = Theme.of(context).textTheme.labelLarge?.fontSize ?? 14;
    final labelScale =
        MediaQuery.textScalerOf(context).scale(labelSize) / labelSize;
    final actions = [
      _QuickActionCard(
        label: 'Upload Note',
        icon: Icons.upload_file_outlined,
        onPressed: onUploadTap,
      ),
      _QuickActionCard(
        label: 'OCR Search',
        icon: Icons.manage_search_outlined,
        onPressed: onSearchTap,
      ),
      _QuickActionCard(
        label: 'Saved Notes',
        icon: Icons.bookmark_border_rounded,
        onPressed: onSavedNotesTap,
      ),
      _QuickActionCard(
        label: 'Objections',
        icon: Icons.rate_review_outlined,
        onPressed: onObjectionsTap,
        pendingCount: pendingObjectionsCount,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = AppDimensions.spaceXS;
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
    required this.onPressed,
    this.pendingCount = 0,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;
  final int pendingCount;

  @override
  Widget build(BuildContext context) {
    final hasPending = pendingCount > 0;
    final textTheme = Theme.of(context).textTheme;

    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.cardSurface,
        foregroundColor: AppColors.primaryNavy,
        alignment: Alignment.topCenter,
        minimumSize: const Size(0, AppDimensions.spaceXXL),
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.spaceXXS,
          vertical: AppDimensions.spaceSM,
        ),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(
            Radius.circular(AppDimensions.radiusMD),
          ),
        ),
        side: const BorderSide(color: AppColors.dividerBorder),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DecoratedBox(
            decoration: const BoxDecoration(
              color: AppColors.accentTurquoiseSurface,
              shape: BoxShape.circle,
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppDimensions.spaceXS),
              child: Icon(icon, size: AppDimensions.iconMD),
            ),
          ),
          const SizedBox(height: AppDimensions.spaceXS),
          Text(
            label,
            textAlign: TextAlign.center,
            semanticsLabel: hasPending ? '$label, $pendingCount pending' : null,
          ),
          if (hasPending) ...[
            const SizedBox(height: AppDimensions.spaceXXS),
            ExcludeSemantics(
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  color: AppColors.primaryNavy,
                  borderRadius: BorderRadius.all(
                    Radius.circular(AppDimensions.radiusPill),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.spaceXXS,
                    vertical: AppDimensions.spaceXXS,
                  ),
                  child: Text(
                    pendingCount > 99 ? '99+' : '$pendingCount',
                    textAlign: TextAlign.center,
                    style: textTheme.labelSmall?.copyWith(
                      color: AppColors.textOnNavy,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
