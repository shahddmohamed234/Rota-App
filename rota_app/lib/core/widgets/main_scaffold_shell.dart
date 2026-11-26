/*
 * ============================================================================
 * FILE: lib/core/widgets/main_scaffold_shell.dart
 * OWNER: Developer 2 (UI/UX & Design Lead)
 * PHASE: Phase 1 — Core Services, DTOs, Utils, Shared Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Wraps the active tab child route of `GoRouter`'s `ShellRoute` inside a
 * persistent `Scaffold` equipped with the 5-tab `RotaBottomNavBar` (`Home`,
 * `Courses`, `Upload`, `Objections`, `Profile`).
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/constants/app_colors.dart`
 * - `lib/core/router/route_names.dart`
 * - `lib/core/widgets/rota_bottom_nav_bar.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - UI Identity Constraint: Guarantees the consistent 5-tab bottom navigation
 *   bar (`Home`, `Courses`, `Upload`, `Objections`, `Profile`) across all main
 *   feature hubs.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class MainScaffoldShell extends StatelessWidget`:
 *    - Properties:
 *      - `final Widget child;`
 *      - `final String currentLocation;`
 *    - Helper method `int _calculateSelectedIndex(String location)`:
 *      - Starts with `/courses` -> `1`
 *      - Starts with `/upload` -> `2`
 *      - Starts with `/objections` -> `3`
 *      - Starts with `/profile` -> `4`
 *      - Default (`/home`) -> `0`
 *    - Helper method `void _onTabSelected(BuildContext context, int index)`:
 *      - Navigates via `context.go(...)` to:
 *        - `0` -> `RouteNames.homePath`
 *        - `1` -> `RouteNames.coursesPath`
 *        - `2` -> `RouteNames.uploadPath`
 *        - `3` -> `RouteNames.objectionsPath`
 *        - `4` -> `RouteNames.profilePath`
 *    - `build`: Returns `Scaffold` with `backgroundColor: AppColors.scaffoldBackground`,
 *      `body: SafeArea(bottom: false, child: child)`, and
 *      `bottomNavigationBar: RotaBottomNavBar(currentIndex: selectedIndex, onTap: (i) => _onTabSelected(context, i))`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `MainScaffoldShell` mapping route prefixes to tab indices 0..4.
 * - [ ] Embed `RotaBottomNavBar` and trigger `context.go` on tab selection.
 * ============================================================================
 */
