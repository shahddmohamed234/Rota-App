/*
 * ============================================================================
 * FILE: lib/features/objections/presentation/widgets/objection_status_badge.dart
 * OWNER: Developer 2 (UI/UX & Design Lead)
 * PHASE: Phase 2 — Local Data Layer, Cubits, Feature Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Renders the semantic pill badge for an `ObjectionStatus`:
 * - `In Review` -> Amber warning surface & clock/review icon
 * - `Resolved` -> Green success surface & check/patch icon
 * - `Rejected` -> Red error surface & cancel icon
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/constants/app_colors.dart`
 * - `lib/core/constants/app_dimensions.dart`
 * - `lib/core/enums/objection_status.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 4 Visual Semantics: Consistently communicates the 3 lifecycle states
 *   of an OCR objection (`In Review`, `Resolved`, `Rejected`).
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class ObjectionStatusBadge extends StatelessWidget`:
 *    - Property: `final ObjectionStatus status;`
 * 2. Visual Mapping:
 *    - `ObjectionStatus.inReview`: bg `AppColors.warningSurface`, icon color `AppColors.primaryNavy`, icon `Icons.hourglass_top_rounded`, text `'In Review'`.
 *    - `ObjectionStatus.resolved`: bg `AppColors.successSurface`, icon color `AppColors.primaryNavy`, icon `Icons.check_circle_rounded`, text `'Resolved (Patched)'`.
 *    - `ObjectionStatus.rejected`: bg `AppColors.errorSurface`, icon color `AppColors.primaryNavy`, icon `Icons.cancel_rounded`, text `'Rejected'`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [x] Implement `ObjectionStatusBadge` for all 3 `ObjectionStatus` values.
 * ============================================================================
 */

import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/enums/objection_status.dart';

class ObjectionStatusBadge extends StatelessWidget {
  const ObjectionStatusBadge({super.key, required this.status});

  final ObjectionStatus status;

  @override
  Widget build(BuildContext context) {
    final (label, icon, surface, foreground, borderColor) = switch (status) {
      ObjectionStatus.inReview => (
        'In Review',
        Icons.hourglass_top_rounded,
        AppColors.warningSurface,
        const Color(0xFF92400E),
        AppColors.warningAmber.withValues(alpha: 0.35),
      ),
      ObjectionStatus.resolved => (
        'Resolved (Patched)',
        Icons.check_circle_rounded,
        AppColors.successSurface,
        const Color(0xFF065F46),
        AppColors.successGreen.withValues(alpha: 0.3),
      ),
      ObjectionStatus.rejected => (
        'Rejected',
        Icons.cancel_rounded,
        AppColors.errorSurface,
        const Color(0xFF991B1B),
        AppColors.errorRed.withValues(alpha: 0.28),
      ),
    };

    return LayoutBuilder(
      builder: (context, constraints) {
        final scale = MediaQuery.textScalerOf(context).scale(12) / 12;
        final compact = constraints.maxWidth < 150 * scale;

        return DecoratedBox(
          decoration: BoxDecoration(
            color: surface,
            borderRadius: BorderRadius.circular(
              compact ? 7 : AppDimensions.radiusPill,
            ),
            border: Border.all(color: borderColor),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
            child: Wrap(
              spacing: 5,
              runSpacing: 2,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                ExcludeSemantics(
                  child: Icon(icon, size: 14, color: foreground),
                ),
                Text(
                  label,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    fontSize: 11.5,
                    color: foreground,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.15,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
