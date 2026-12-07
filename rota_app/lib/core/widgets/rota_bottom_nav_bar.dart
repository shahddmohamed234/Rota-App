/*
 * ============================================================================
 * FILE: lib/core/widgets/rota_bottom_nav_bar.dart
 * OWNER: Developer 2 (UI/UX & Design Lead)
 * PHASE: Phase 1 — Core Services, DTOs, Utils, Shared Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Renders ROTA's signature 5-tab bottom navigation bar (`Home`, `Courses`,
 * `Upload`, `Objections`, `Profile`) with Dark Navy Blue & Turquoise active
 * indicators and a prominent central Upload action button.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/constants/app_colors.dart`
 * - `lib/core/constants/app_dimensions.dart`
 * - `lib/core/constants/app_strings.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - UI Identity Constraint: Renders the exact 5 required navigation tabs in
 *   strict order:
 *   0: `Home` (`Icons.home_rounded`)
 *   1: `Courses` (`Icons.menu_book_rounded`)
 *   2: `Upload` (`Icons.cloud_upload_rounded` / `Icons.document_scanner_rounded`)
 *   3: `Objections` (`Icons.rate_review_rounded`)
 *   4: `Profile` (`Icons.person_rounded`)
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class RotaBottomNavBar extends StatelessWidget`:
 *    - Fields:
 *      - `final int currentIndex;`
 *      - `final ValueChanged<int> onTap;`
 *    - Constructor: `const RotaBottomNavBar({super.key, required this.currentIndex, required this.onTap});`
 * 2. Layout & Visual Structure:
 *    - Wrapped in a `Container` with `color: AppColors.cardSurface` and a subtle
 *      top shadow (`BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, -2))`).
 *    - Uses `BottomNavigationBar` (`type: BottomNavigationBarType.fixed`,
 *      `currentIndex: currentIndex`, `onTap: onTap`,
 *      `selectedItemColor: AppColors.accentTurquoise`,
 *      `unselectedItemColor: AppColors.textMuted`,
 *      `backgroundColor: AppColors.cardSurface`).
 *    - Center tab (`Upload`, index 2) is styled with a rounded Turquoise/Navy
 *      pill badge so students can immediately initiate a lecture note upload.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `RotaBottomNavBar` with 5 `BottomNavigationBarItem` entries matching `AppStrings`.
 * - [ ] Style selected items in `AppColors.accentTurquoise` and `AppColors.primaryNavy`.
 * ============================================================================
 */

import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_dimensions.dart';
import '../constants/app_strings.dart';

class RotaBottomNavBar extends StatelessWidget {
  const RotaBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  /// Selected destination index, from 0 (Home) to 4 (Profile).
  final int currentIndex;
  final ValueChanged<int> onTap;

  static const _destinations = [
    (AppStrings.navHome, Icons.home_rounded),
    (AppStrings.navCourses, Icons.menu_book_rounded),
    (AppStrings.navUpload, Icons.cloud_upload_rounded),
    (AppStrings.navObjections, Icons.rate_review_rounded),
    (AppStrings.navProfile, Icons.person_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = BottomNavigationBarTheme.of(context);
    final textScaler = MediaQuery.textScalerOf(context);
    final textTheme = Theme.of(context).textTheme;
    // Flutter caps the built-in label scaler at 1×. Scale the styles here
    // so labels can grow and wrap within their destination slots.
    final selectedStyle =
        theme.selectedLabelStyle ??
        const TextStyle(fontWeight: FontWeight.w600);
    final unselectedStyle = theme.unselectedLabelStyle ?? const TextStyle();
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.cardSurface,
        border: Border(top: BorderSide(color: AppColors.dividerBorder)),
      ),
      constraints: BoxConstraints(
        minHeight: AppDimensions.bottomNavBarHeight + bottomInset,
      ),
      child: SafeArea(
        top: false,
        bottom: false,
        child: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          landscapeLayout: BottomNavigationBarLandscapeLayout.spread,
          currentIndex: currentIndex,
          onTap: onTap,
          elevation: 0,
          iconSize: AppDimensions.iconMD,
          backgroundColor: theme.backgroundColor ?? AppColors.cardSurface,
          selectedItemColor: theme.selectedItemColor ?? AppColors.primaryNavy,
          unselectedItemColor:
              theme.unselectedItemColor ?? AppColors.textSecondary,
          selectedLabelStyle: selectedStyle.copyWith(
            fontSize: textScaler.scale(
              selectedStyle.fontSize ?? textTheme.labelLarge!.fontSize!,
            ),
            overflow: TextOverflow.clip,
          ),
          unselectedLabelStyle: unselectedStyle.copyWith(
            fontSize: textScaler.scale(
              unselectedStyle.fontSize ?? textTheme.bodySmall!.fontSize!,
            ),
            overflow: TextOverflow.clip,
          ),
          items: [
            for (final (label, icon) in _destinations)
              BottomNavigationBarItem(
                label: label,
                icon: Padding(
                  padding: const EdgeInsets.only(bottom: 3),
                  child: icon == Icons.cloud_upload_rounded
                      ? const _NavPill(
                          icon: Icons.cloud_upload_rounded,
                          isUpload: true,
                          isSelected: false,
                        )
                      : Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppDimensions.spaceXXS,
                          ),
                          child: Icon(icon),
                        ),
                ),
                activeIcon: Padding(
                  padding: const EdgeInsets.only(bottom: 3),
                  child: _NavPill(
                    icon: icon,
                    isUpload: icon == Icons.cloud_upload_rounded,
                    isSelected: true,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _NavPill extends StatelessWidget {
  const _NavPill({
    required this.icon,
    required this.isUpload,
    required this.isSelected,
  });

  final IconData icon;
  final bool isUpload;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final backgroundColor = isUpload
        ? (isSelected ? AppColors.accentTurquoise : AppColors.primaryNavy)
        : AppColors.accentTurquoiseSurface;
    final iconColor = isUpload && !isSelected
        ? AppColors.textOnNavy
        : AppColors.primaryNavy;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      decoration: ShapeDecoration(
        color: backgroundColor,
        shape: const StadiumBorder(),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: AppDimensions.spaceXXS,
      ),
      child: Icon(icon, color: iconColor),
    );
  }
}
