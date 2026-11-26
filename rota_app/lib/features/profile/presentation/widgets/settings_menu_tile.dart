/*
 * ============================================================================
 * FILE: lib/features/profile/presentation/widgets/settings_menu_tile.dart
 * OWNER: Developer 2 (UI/UX & Design Lead)
 * PHASE: Phase 2 — Local Data Layer, Cubits, Feature Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Reusable rounded navigation menu row for `ProfilePage` settings options
 * (`Edit Profile`, `Change Password`, `Local Notifications`, `Saved Notes`,
 * `About ROTA`, and `Log Out`).
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/constants/app_colors.dart`
 * - `lib/core/constants/app_dimensions.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - UI Identity Constraint: Consistent Dark Navy Blue & Turquoise icon containers
 *   with optional unread count badge or danger styling for Log Out.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class SettingsMenuTile extends StatelessWidget`:
 *    - Properties:
 *      - `final IconData icon;`
 *      - `final String title;`
 *      - `final String? subtitle;`
 *      - `final int? badgeCount;`
 *      - `final bool isDestructive;`
 *      - `final VoidCallback onTap;`
 * 2. Layout:
 *    - `ListTile` inside a rounded card border with leading colored icon box,
 *      bold title (red if `isDestructive`), optional subtitle, optional
 *      Turquoise badge circle when `badgeCount != null && badgeCount! > 0`, and
 *      trailing chevron arrow.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `SettingsMenuTile` supporting badge counts and destructive logout styling.
 * ============================================================================
 */
