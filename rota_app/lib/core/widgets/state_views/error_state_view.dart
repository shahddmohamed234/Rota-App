/*
 * ============================================================================
 * FILE: lib/core/widgets/state_views/error_state_view.dart
 * OWNER: Developer 2 (UI/UX & Design Lead)
 * PHASE: Phase 1 — Core Services, DTOs, Utils, Shared Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Displays a user-friendly error card with a semantic red alert icon, failure
 * message, and a "Try Again" button whenever a Cubit emits an error state.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/constants/app_colors.dart`
 * - `lib/core/constants/app_dimensions.dart`
 * - `lib/core/widgets/rota_primary_button.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Clean Layer Isolation (Rule 5): Renders human-readable `Failure.message`
 *   strings from Cubit states with a retry callback.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class ErrorStateView extends StatelessWidget`:
 *    - Properties:
 *      - `final String title;` (defaults to `'Something Went Wrong'`)
 *      - `final String message;`
 *      - `final String retryLabel;` (defaults to `'Retry'`)
 *      - `final VoidCallback? onRetry;`
 * 2. Layout:
 *    - Centered container with `AppColors.errorSurface` circular icon header
 *      (`Icons.error_outline_rounded`, `AppColors.errorRed`), bold title,
 *      centered error message, and optional `RotaPrimaryButton` calling `onRetry`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `ErrorStateView` widget with retry action button.
 * ============================================================================
 */

import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_dimensions.dart';
import '../rota_primary_button.dart';

class ErrorStateView extends StatelessWidget {
  const ErrorStateView({
    super.key,
    this.title = 'Something Went Wrong',
    required this.message,
    this.retryLabel = 'Retry',
    this.onRetry,
  });

  final String title;
  final String message;
  final String retryLabel;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final retry = onRetry;

    return Center(
      child: SingleChildScrollView(
        primary: false,
        padding: const EdgeInsets.all(AppDimensions.spaceMD),
        child: Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(AppDimensions.spaceMD),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const ExcludeSemantics(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.errorSurface,
                      shape: BoxShape.circle,
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(AppDimensions.spaceSM),
                      child: Icon(
                        Icons.error_outline_rounded,
                        size: AppDimensions.iconLG,
                        color: AppColors.errorRed,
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
                      color: AppColors.textPrimary,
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
                if (retry != null) ...[
                  const SizedBox(height: AppDimensions.spaceLG),
                  RotaPrimaryButton(label: retryLabel, onPressed: retry),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
