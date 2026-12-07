/*
 * ============================================================================
 * FILE: lib/core/widgets/state_views/loading_state_view.dart
 * OWNER: Developer 2 (UI/UX & Design Lead)
 * PHASE: Phase 1 — Core Services, DTOs, Utils, Shared Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Displays a consistent centered loading indicator with an optional status
 * subtitle while local Hive queries, `pdfx` conversions, or ML Kit OCR operations
 * are in progress.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/constants/app_colors.dart`
 * - `lib/core/constants/app_dimensions.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - UI Identity Constraint: Uses Turquoise (`AppColors.accentTurquoise`) spinner
 *   and Navy typography on clean light surfaces.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class LoadingStateView extends StatelessWidget`:
 *    - Properties:
 *      - `final String? message;`
 * 2. Layout:
 *    - `Center` widget containing a `Column(mainAxisSize: MainAxisSize.min)` with
 *      `CircularProgressIndicator(color: AppColors.accentTurquoise)` and, if
 *      `message != null`, a `Text(message!)` styled in `AppColors.textSecondary`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `LoadingStateView` with optional descriptive message.
 * ============================================================================
 */

import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_dimensions.dart';

class LoadingStateView extends StatelessWidget {
  const LoadingStateView({super.key, this.message});

  // Matches AppTheme’s focused input border and meets 3:1 on light surfaces.
  static const _spinnerColor = Color(0xFF007A91);

  final String? message;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final description = message;
    final announcement = description?.trim() ?? '';

    return Center(
      child: SingleChildScrollView(
        primary: false,
        padding: const EdgeInsets.all(AppDimensions.spaceLG),
        child: Semantics(
          liveRegion: true,
          label: announcement.isEmpty ? 'Loading' : announcement,
          excludeSemantics: true,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: AppColors.accentTurquoiseSurface.withValues(
                    alpha: 0.75,
                  ),
                  borderRadius: const BorderRadius.all(Radius.circular(20)),
                  border: Border.all(
                    color: AppColors.accentTurquoiseLight.withValues(
                      alpha: 0.45,
                    ),
                  ),
                ),
                alignment: Alignment.center,
                child: const SizedBox.square(
                  dimension: 28,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.8,
                    strokeCap: StrokeCap.round,
                    color: _spinnerColor,
                  ),
                ),
              ),
              if (description != null) ...[
                const SizedBox(height: AppDimensions.spaceMD),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 280),
                  child: Text(
                    description,
                    textAlign: TextAlign.center,
                    style: textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w500,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
