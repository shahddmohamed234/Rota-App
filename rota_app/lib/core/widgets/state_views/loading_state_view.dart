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
    final description = message;
    final announcement = description?.trim() ?? '';

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppDimensions.spaceMD),
        child: Semantics(
          liveRegion: true,
          label: announcement.isEmpty ? 'Loading' : announcement,
          excludeSemantics: true,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(color: _spinnerColor),
              if (description != null) ...[
                const SizedBox(height: AppDimensions.spaceSM),
                Text(
                  description,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
