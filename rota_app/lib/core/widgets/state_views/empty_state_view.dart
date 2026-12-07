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

  static const Color _iconAccent = Color(0xFF007A91);

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final label = actionLabel;
    final action = onActionPressed;

    return Center(
      child: SingleChildScrollView(
        primary: false,
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.pageHorizontalPadding,
          vertical: AppDimensions.spaceLG,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.spaceLG,
                vertical: AppDimensions.spaceXL,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ExcludeSemantics(
                    child: Container(
                      width: 68,
                      height: 68,
                      decoration: BoxDecoration(
                        color: AppColors.accentTurquoiseSurface,
                        borderRadius: const BorderRadius.all(
                          Radius.circular(20),
                        ),
                        border: Border.all(
                          color: AppColors.accentTurquoiseLight.withValues(
                            alpha: 0.45,
                          ),
                        ),
                      ),
                      child: Icon(
                        icon,
                        size: AppDimensions.iconLG,
                        color: _iconAccent,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Semantics(
                    header: true,
                    child: Text(
                      title,
                      textAlign: TextAlign.center,
                      style: textTheme.titleLarge?.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.2,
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
                        height: 1.45,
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
      ),
    );
  }
}
