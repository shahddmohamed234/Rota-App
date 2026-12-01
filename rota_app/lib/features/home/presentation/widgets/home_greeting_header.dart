/*
 * ============================================================================
 * FILE: lib/features/home/presentation/widgets/home_greeting_header.dart
 * OWNER: Developer 2 (UI/UX & Design Lead)
 * PHASE: Phase 2 — Local Data Layer, Cubits, Feature Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Renders the top Dark Navy Blue & Turquoise hero greeting header on
 * `HomeDashboardPage`, displaying the time-of-day greeting, student's full name,
 * verified `.edu` university badge, pending owner objection alert pill, and
 * embedded full-text OCR search bar trigger.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/constants/app_colors.dart`
 * - `lib/core/constants/app_dimensions.dart`
 * - `lib/core/utils/date_time_helper.dart`
 * - `lib/features/auth/domain/entities/user_entity.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 1 (.edu Domain Gate): Displays the student's verified `.edu` /
 *   `.edu.tr` campus badge.
 * - Rule 4 (Note Owner Objection Alert): Shows an interactive badge if the
 *   current user has pending `In Review` OCR objections on their uploaded notes.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class HomeGreetingHeader extends StatelessWidget`:
 *    - Properties:
 *      - `final UserEntity user;`
 *      - `final int pendingOwnerObjectionsCount;`
 *      - `final VoidCallback onSearchBarTap;`
 *      - `final ValueChanged<String>? onSearchSubmitted;`
 *      - `final VoidCallback onPendingObjectionsTap;`
 * 2. Layout:
 *    - Curved Dark Navy Blue wave container with:
 *      - Greeting line (`"${DateTimeHelper.getTimeOfDayGreeting()}, ${user.fullName}"`).
 *      - Subtitle pill (`"${user.department} • ${user.email}"`).
 *      - If `pendingOwnerObjectionsCount > 0`, an amber/turquoise alert chip:
 *        `"$pendingOwnerObjectionsCount OCR Objection(s) Awaiting Your Owner Approval"`.
 *      - Full-width white search bar (`"Search notes, courses, or inside OCR text..."`)
 *        that opens `GlobalSearchResultsPage`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `HomeGreetingHeader` with student identity, owner objection alert, and OCR search bar.
 * ============================================================================
 */

import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/utils/date_time_helper.dart';
import '../../../../core/widgets/rota_wave_header.dart';
import '../../../auth/domain/entities/user_entity.dart';

class HomeGreetingHeader extends StatelessWidget {
  const HomeGreetingHeader({
    super.key,
    required this.user,
    required this.pendingOwnerObjectionsCount,
    required this.onSearchBarTap,
    this.onSearchSubmitted,
    required this.onPendingObjectionsTap,
  });

  final UserEntity user;
  final int pendingOwnerObjectionsCount;
  final VoidCallback onSearchBarTap;
  final ValueChanged<String>? onSearchSubmitted;
  final VoidCallback onPendingObjectionsTap;

  static const String _searchHint =
      'Search notes, courses, or inside OCR text...';

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final count = pendingOwnerObjectionsCount;
    final objections = count == 1 ? 'Objection' : 'Objections';
    final submitSearch = onSearchSubmitted;

    return RotaWaveHeader(
      title: '${DateTimeHelper.getTimeOfDayGreeting()}, ${user.fullName}',
      bottomChild: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: DecoratedBox(
              decoration: const BoxDecoration(
                color: AppColors.accentTurquoiseSurface,
                borderRadius: BorderRadius.all(
                  Radius.circular(AppDimensions.radiusMD),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.spaceSM,
                  vertical: AppDimensions.spaceXS,
                ),
                child: Text(
                  '${user.department} • ${user.email}',
                  style: textTheme.bodyMedium?.copyWith(
                    color: AppColors.primaryNavy,
                  ),
                ),
              ),
            ),
          ),
          if (count > 0) ...[
            const SizedBox(height: AppDimensions.spaceSM),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: FilledButton(
                onPressed: onPendingObjectionsTap,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.warningSurface,
                  foregroundColor: AppColors.primaryNavy,
                  minimumSize: const Size(0, AppDimensions.spaceXXL),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.spaceMD,
                    vertical: AppDimensions.spaceXS,
                  ),
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.all(
                      Radius.circular(AppDimensions.radiusMD),
                    ),
                  ),
                ),
                child: Text(
                  '$count OCR $objections Awaiting Your Owner Approval',
                ),
              ),
            ),
          ],
          const SizedBox(height: AppDimensions.spaceMD),
          if (submitSearch == null)
            FilledButton(
              onPressed: onSearchBarTap,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.cardSurface,
                foregroundColor: AppColors.textSecondary,
                minimumSize: const Size(0, AppDimensions.inputFieldHeight),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.spaceMD,
                  vertical: AppDimensions.spaceSM,
                ),
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.all(
                    Radius.circular(AppDimensions.radiusSM),
                  ),
                ),
              ),
              child: const Row(
                children: [
                  Icon(Icons.search, color: AppColors.primaryNavy),
                  SizedBox(width: AppDimensions.spaceXS),
                  Expanded(child: Text(_searchHint)),
                ],
              ),
            )
          else
            TextField(
              textInputAction: TextInputAction.search,
              onSubmitted: (value) {
                final query = value.trim();
                if (query.isNotEmpty) {
                  submitSearch(query);
                }
              },
              decoration: const InputDecoration(
                labelText: 'Search the library',
                floatingLabelStyle: TextStyle(color: AppColors.primaryNavy),
                hintText: _searchHint,
                hintMaxLines: 4,
                filled: true,
                fillColor: AppColors.cardSurface,
                prefixIcon: Icon(Icons.search, color: AppColors.primaryNavy),
              ),
            ),
        ],
      ),
    );
  }
}
