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

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/router/route_names.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../auth/presentation/cubit/auth_state.dart';
import '../cubit/profile_cubit.dart';
import '../cubit/profile_state.dart';
import '../widgets/demo_account_switcher_card.dart';
import '../widgets/profile_info_card.dart';
import '../widgets/settings_menu_tile.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool _isLoadingProfile = false;
  bool _reloadRequested = false;
  bool _isAuthActionInProgress = false;
  bool _isNavigating = false;

  String? _loadedUserId;

  String? get _currentUserId => context.read<AuthCubit>().state.currentUser?.id;

  bool _isDemoAccount(String userId) {
    return userId == AppConfig.demoStudentAId ||
        userId == AppConfig.demoStudentBId;
  }

  bool get _isProfileCubitBusy {
    final status = context.read<ProfileCubit>().state.status;

    return status == ProfileStatus.loading || status == ProfileStatus.updating;
  }

  bool get _canAct {
    final authState = context.read<AuthCubit>().state;

    return authState.currentUser != null &&
        !authState.isLoading &&
        !_isAuthActionInProgress &&
        !_isLoadingProfile &&
        !_isProfileCubitBusy &&
        !_isNavigating;
  }

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _loadProfile();
      }
    });
  }

  Future<void> _loadProfile() async {
    if (!mounted) return;

    if (_isLoadingProfile || _isProfileCubitBusy) {
      _reloadRequested = true;
      return;
    }

    setState(() {
      _isLoadingProfile = true;
      _loadedUserId = null;
    });

    try {
      do {
        _reloadRequested = false;

        final userId = _currentUserId;

        if (userId == null) break;

        await context.read<ProfileCubit>().loadProfileData(userId: userId);

        if (!mounted) return;

        if (_currentUserId == userId) {
          _loadedUserId = userId;
        } else {
          _loadedUserId = null;
          _reloadRequested = true;
        }
      } while (_reloadRequested && mounted);
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingProfile = false;
        });
      }
    }
  }

  Future<void> _switchAccount(String targetUserId) async {
    final authCubit = context.read<AuthCubit>();
    final currentUser = authCubit.state.currentUser;

    if (authCubit.state.isLoading ||
        _isAuthActionInProgress ||
        _isNavigating ||
        currentUser == null ||
        currentUser.id == targetUserId ||
        !_isDemoAccount(targetUserId)) {
      return;
    }

    setState(() {
      _isAuthActionInProgress = true;
      _loadedUserId = null;
    });

    try {
      await authCubit.switchDemoAccount(targetUserId);
    } finally {
      if (mounted) {
        setState(() {
          _isAuthActionInProgress = false;
        });

        await _loadProfile();
      }
    }
  }

  Future<void> _logout() async {
    if (!_canAct) return;

    final authCubit = context.read<AuthCubit>();

    setState(() {
      _isAuthActionInProgress = true;
    });

    try {
      await authCubit.logout();

      // AuthGuard handles redirection after successful logout.
    } finally {
      if (mounted) {
        setState(() {
          _isAuthActionInProgress = false;
        });
      }
    }
  }

  Future<void> _openSettings(String route) async {
    if (!_canAct) return;

    setState(() {
      _isNavigating = true;
    });

    try {
      await context.push(route);
    } finally {
      if (mounted) {
        setState(() {
          _isNavigating = false;
        });

        await _loadProfile();
      }
    }
  }

  void _showMessage(String message, {bool isError = false}) {
    if (!mounted || ModalRoute.of(context)?.isCurrent != true) {
      return;
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: isError
              ? AppColors.errorRed
              : AppColors.accentTurquoise,
          content: Text(
            message,
            style: TextStyle(
              color: isError ? Colors.white : AppColors.primaryNavy,
            ),
          ),
        ),
      );
  }

  Widget _buildSettingsMenu({
    required int? unreadCount,
    required bool notificationLoadFailed,
  }) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Semantics(
            header: true,
            child: Text(
              'ACCOUNT SETTINGS',
              style: textTheme.labelSmall?.copyWith(
                color: AppColors.textMuted,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.7,
              ),
            ),
          ),
        ),
        SettingsMenuTile(
          icon: Icons.person_outline,
          title: 'Edit Student Profile',
          onTap: () => _openSettings(RouteNames.editProfilePath),
        ),
        SettingsMenuTile(
          icon: Icons.lock_outline,
          title: 'Change Password (SHA-256)',
          onTap: () => _openSettings(RouteNames.changePasswordPath),
        ),
        SettingsMenuTile(
          icon: Icons.notifications_outlined,
          title: 'Local Notifications',
          subtitle: notificationLoadFailed
              ? 'Notification count unavailable'
              : null,
          badgeCount: unreadCount,
          onTap: () => _openSettings(RouteNames.notificationsPath),
        ),
        SettingsMenuTile(
          icon: Icons.bookmarks_outlined,
          title: 'Saved Lecture Notes',
          onTap: () => _openSettings(RouteNames.savedNotesPath),
        ),
        SettingsMenuTile(
          icon: Icons.info_outline,
          title: 'About ROTA System',
          onTap: () => _openSettings(RouteNames.aboutRotaPath),
        ),
        const SizedBox(height: 2),
        SettingsMenuTile(
          icon: Icons.logout_rounded,
          title: 'Log Out',
          isDestructive: true,
          onTap: _logout,
        ),
      ],
    );
  }

  Widget _buildProfile(AuthState authState, ProfileState profileState) {
    final textTheme = Theme.of(context).textTheme;
    final currentUser = authState.currentUser;

    if (authState.isLoading || _isAuthActionInProgress) {
      return const Center(child: CircularProgressIndicator());
    }

    if (currentUser == null) {
      return const Center(child: Text('No active student session.'));
    }

    final profileBusy =
        profileState.status == ProfileStatus.loading ||
        profileState.status == ProfileStatus.updating;

    final isBusy = _isLoadingProfile || profileBusy || _isNavigating;

    final notificationLoadFailed = profileState.status == ProfileStatus.error;

    final notificationsReady =
        _loadedUserId == currentUser.id &&
        !_isLoadingProfile &&
        !profileBusy &&
        !notificationLoadFailed;

    final int? unreadCount = notificationsReady
        ? profileState.notifications
              .where(
                (notification) =>
                    notification.recipientUserId == currentUser.id &&
                    !notification.isRead,
              )
              .length
        : null;

    final demoAccounts = authState.demoAccounts
        .where((account) => _isDemoAccount(account.id))
        .toList();

    return RefreshIndicator(
      color: AppColors.accentTurquoise,
      onRefresh: _loadProfile,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: AppDimensions.spaceLG),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              decoration: const BoxDecoration(
                color: AppColors.cardSurface,
                border: Border(
                  bottom: BorderSide(color: AppColors.dividerBorder),
                ),
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.pageHorizontalPadding,
                vertical: AppDimensions.spaceMD,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      'Student Profile',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.headlineSmall?.copyWith(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.45,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Manage your .edu account & offline demo session',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            if (_isLoadingProfile || profileBusy)
              const LinearProgressIndicator(),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.pageHorizontalPadding,
                vertical: AppDimensions.spaceMD,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 14,
                    children: [
                      AbsorbPointer(
                        absorbing: isBusy,
                        child: ProfileInfoCard(
                          user: currentUser,
                          onEditTap: () =>
                              _openSettings(RouteNames.editProfilePath),
                        ),
                      ),
                      if (demoAccounts.isNotEmpty)
                        DemoAccountSwitcherCard(
                          currentUser: currentUser,
                          availableDemoAccounts: demoAccounts,
                          onSwitchAccount: _switchAccount,
                        ),
                      AbsorbPointer(
                        absorbing: isBusy,
                        child: _buildSettingsMenu(
                          unreadCount: unreadCount,
                          notificationLoadFailed: notificationLoadFailed,
                        ),
                      ),
                      if (notificationLoadFailed && !isBusy)
                        Card(
                          margin: EdgeInsets.zero,
                          color: AppColors.cardSurface,
                          surfaceTintColor: Colors.transparent,
                          shape: RoundedRectangleBorder(
                            borderRadius: const BorderRadius.all(
                              Radius.circular(14),
                            ),
                            side: BorderSide(
                              color: AppColors.errorRed.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(
                              AppDimensions.spaceSM,
                            ),
                            child: Column(
                              children: [
                                Text(
                                  profileState.errorMessage ??
                                      'Unable to load profile notifications.',
                                  textAlign: TextAlign.center,
                                  style: textTheme.bodySmall?.copyWith(
                                    color: const Color(0xFFB91C1C),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                TextButton(
                                  onPressed: _loadProfile,
                                  child: const Text('Retry'),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ProfileCubit, ProfileState>(
      listener: (context, state) {
        final isBusy =
            state.status == ProfileStatus.loading ||
            state.status == ProfileStatus.updating;

        if (_reloadRequested &&
            !_isLoadingProfile &&
            !_isNavigating &&
            !_isAuthActionInProgress &&
            !isBusy &&
            ModalRoute.of(context)?.isCurrent == true) {
          _loadProfile();
        }
      },
      child: BlocConsumer<AuthCubit, AuthState>(
        listenWhen: (previous, current) =>
            previous.currentUser?.id != current.currentUser?.id ||
            previous.infoMessage != current.infoMessage ||
            previous.errorMessage != current.errorMessage ||
            previous.status != current.status,
        listener: (context, state) {
          final userId = state.currentUser?.id;

          if (userId != _loadedUserId && !state.isLoading) {
            setState(() {
              _loadedUserId = null;
            });

            if (userId != null && !_isAuthActionInProgress) {
              _loadProfile();
            }
          }

          if (state.status == AuthStatus.authenticated &&
              state.infoMessage != null &&
              _isAuthActionInProgress) {
            _showMessage(state.infoMessage!);
          }

          if (state.status == AuthStatus.error &&
              state.errorMessage != null &&
              _isAuthActionInProgress) {
            _showMessage(state.errorMessage!, isError: true);
          }
        },
        builder: (context, authState) {
          return BlocBuilder<ProfileCubit, ProfileState>(
            builder: (context, profileState) {
              return Scaffold(
                backgroundColor: AppColors.scaffoldBackground,
                body: SafeArea(child: _buildProfile(authState, profileState)),
              );
            },
          );
        },
      ),
    );
  }
}
