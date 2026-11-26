/*
 * ============================================================================
 * FILE: lib/features/profile/presentation/pages/profile_page.dart
 * OWNER: Developer 6 (Feature Screens & QA Lead)
 * PHASE: Phase 3 — Screens & App Wiring
 * ============================================================================
 *
 * PURPOSE:
 * Main Tab 4 screen (`Profile`) combining `ProfileInfoCard`, the **Rule 4
 * `DemoAccountSwitcherCard`** (`Student A <-> Student B`), and `SettingsMenuTile`
 * navigation links to `EditProfilePage`, `ChangePasswordPage`,
 * `NotificationsPage`, `SavedNotesPage`, `AboutRotaPage`, and Logout.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/constants/app_colors.dart`
 * - `lib/core/constants/app_dimensions.dart`
 * - `lib/core/router/route_names.dart`
 * - `lib/core/widgets/rota_wave_header.dart`
 * - `lib/features/auth/presentation/cubit/auth_cubit.dart`
 * - `lib/features/auth/presentation/cubit/auth_state.dart`
 * - `lib/features/profile/presentation/cubit/profile_cubit.dart`
 * - `lib/features/profile/presentation/cubit/profile_state.dart`
 * - `lib/features/profile/presentation/widgets/demo_account_switcher_card.dart`
 * - `lib/features/profile/presentation/widgets/profile_info_card.dart`
 * - `lib/features/profile/presentation/widgets/settings_menu_tile.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 1 (.edu Domain Gate & No Guest Access): Logout clears session and
 *   immediately triggers `AuthGuard` redirect to `RouteNames.loginPath`.
 * - Rule 4 (Demo Account Switcher): Embeds `DemoAccountSwitcherCard` bound to
 *   `AuthCubit.switchDemoAccount(targetUserId)` and reloads `ProfileCubit`
 *   notifications whenever the active student switches.
 * - UI Identity Constraint: Zero Karma points anywhere on the profile.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class ProfilePage extends StatefulWidget`:
 *    - In `initState()`, loads `ProfileCubit.loadProfileData(userId: currentUser.id)`.
 * 2. UI Sections inside `BlocConsumer<AuthCubit, AuthState>`:
 *    - Listener: when `state.infoMessage != null` (after switching demo accounts), shows a Turquoise `SnackBar` confirming the active account switch and calls `profileCubit.loadProfileData(userId: state.currentUser!.id)`.
 *    - Builder:
 *      - `RotaWaveHeader(title: 'Student Profile', subtitle: 'Manage your .edu account & offline demo session')`
 *      - `ProfileInfoCard(user: currentUser, onEditTap: () => context.push(RouteNames.editProfilePath))`
 *      - `DemoAccountSwitcherCard(currentUser: currentUser, availableDemoAccounts: authState.demoAccounts, onSwitchAccount: (id) => context.read<AuthCubit>().switchDemoAccount(id))`
 *      - Settings Menu List (`SettingsMenuTile`):
 *        1. `Edit Student Profile` -> `RouteNames.editProfilePath`
 *        2. `Change Password (SHA-256)` -> `RouteNames.changePasswordPath`
 *        3. `Local Notifications` (with `unreadNotificationsCount` badge) -> `RouteNames.notificationsPath`
 *        4. `Saved Lecture Notes` -> `RouteNames.savedNotesPath`
 *        5. `About ROTA System` -> `RouteNames.aboutRotaPath`
 *        6. `Log Out` (`isDestructive: true`) -> calls `context.read<AuthCubit>().logout()`
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `ProfilePage` with `ProfileInfoCard`, `DemoAccountSwitcherCard`, and all 6 `SettingsMenuTile` items.
 * ============================================================================
 */
