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
