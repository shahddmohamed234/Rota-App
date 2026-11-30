/*
 * ============================================================================
 * FILE: lib/core/widgets/state_views/empty_state_view.dart
 * OWNER: Developer 2 (UI/UX & Design Lead)
 * PHASE: Phase 1 — Core Services, DTOs, Utils, Shared Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Displays a clean, centered empty-state illustration card with icon, title,
 * descriptive subtitle, and optional CTA button whenever a course has no notes,
 * saved notes list is empty, search returns 0 matches, or no objections exist.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/constants/app_colors.dart`
 * - `lib/core/constants/app_dimensions.dart`
 * - `lib/core/widgets/rota_primary_button.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - UI Identity Constraint: Provides consistent rounded white card styling with
 *   Turquoise icon badge for empty lists across all 5 tabs.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class EmptyStateView extends StatelessWidget`:
 *    - Properties:
 *      - `final IconData icon;`
 *      - `final String title;`
 *      - `final String message;`
 *      - `final String? actionLabel;`
 *      - `final VoidCallback? onActionPressed;`
 * 2. Layout:
 *    - Centered `Padding` (`AppDimensions.spaceXL`) containing a circular
 *      `AppColors.accentTurquoiseSurface` avatar with `Icon(icon, size: 40, color: AppColors.accentTurquoise)`,
 *      bold Navy `title`, muted secondary `message`, and optional `RotaPrimaryButton`
 *      when `actionLabel != null && onActionPressed != null`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `EmptyStateView` widget with optional CTA button.
 * ============================================================================
 */

import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_dimensions.dart';
import '../rota_primary_button.dart';

class EmptyStateView extends StatelessWidget {
  const EmptyStateView({
    super.key,
    this.icon = Icons.inbox_outlined,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onActionPressed,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onActionPressed;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final label = actionLabel;
    final action = onActionPressed;

    return Center(
      child: SingleChildScrollView(
        primary: false,
        padding: const EdgeInsets.all(AppDimensions.spaceMD),
        child: Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(AppDimensions.spaceXL),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ExcludeSemantics(
                  child: DecoratedBox(
                    decoration: const BoxDecoration(
                      color: AppColors.accentTurquoiseSurface,
                      shape: BoxShape.circle,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(AppDimensions.spaceSM),
                      child: Icon(
                        icon,
                        size: 40,
                        color: AppColors.accentTurquoise,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppDimensions.spaceMD),
                Semantics(
                  header: true,
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    style: textTheme.titleLarge?.copyWith(
                      color: AppColors.primaryNavy,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: AppDimensions.spaceXS),
                Semantics(
                  container: true,
                  liveRegion: true,
                  child: Text(
                    message,
                    textAlign: TextAlign.center,
                    style: textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                if (label != null && action != null) ...[
                  const SizedBox(height: AppDimensions.spaceLG),
                  RotaPrimaryButton(label: label, onPressed: action),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
