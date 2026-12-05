/*
 * ============================================================================
 * FILE: lib/features/profile/presentation/pages/notifications_page.dart
 * OWNER: Developer 6 (Feature Screens & QA Lead)
 * PHASE: Phase 3 — Screens & App Wiring
 * ============================================================================
 *
 * PURPOSE:
 * Displays the student's offline local notifications feed (new OCR objections
 * submitted on their notes, or Note Owner decisions on objections they
 * submitted) with a master notification toggle and "Mark All as Read" action.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/constants/app_colors.dart`
 * - `lib/core/constants/app_dimensions.dart`
 * - `lib/core/utils/date_time_helper.dart`
 * - `lib/core/widgets/rota_wave_header.dart`
 * - `lib/core/widgets/state_views/empty_state_view.dart`
 * - `lib/core/widgets/state_views/loading_state_view.dart`
 * - `lib/features/auth/presentation/cubit/auth_cubit.dart`
 * - `lib/features/profile/presentation/cubit/profile_cubit.dart`
 * - `lib/features/profile/presentation/cubit/profile_state.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Constraint 1 & Rule 4: Displays 100% local in-app notifications stored in
 *   `HiveBoxes.notificationsBox`; tapping a notification navigates directly to
 *   the referenced `/objections/detail/:objectionId` or `/courses/note/:noteId`.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class NotificationsPage extends StatefulWidget`:
 *    - In `initState()`, calls `context.read<ProfileCubit>().loadProfileData(userId: currentUser.id)`.
 * 2. UI Sections:
 *    - `RotaWaveHeader(title: 'Local Notifications', subtitle: 'OCR objection alerts & owner review updates', showBackButton: true)`
 *    - Top Control Card: `SwitchListTile` for `"Enable Local OCR Objection Alerts"` + `"Mark All Read"` `TextButton`.
 *    - `BlocBuilder<ProfileCubit, ProfileState>`:
 *      - Renders `EmptyStateView` if `state.notifications.isEmpty`, or `ListView.separated` of notification cards (highlighted with a Turquoise left border if `!notification.isRead`).
 *      - Tapping a notification calls `profileCubit.markNotificationRead(notification.id, userId: currentUser.id)` and navigates to `relatedObjectionId` or `relatedNoteId` if present.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `NotificationsPage` with notification toggle, mark-all-read action, and deep-linking to objections/notes.
 * ============================================================================
 */

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/utils/date_time_helper.dart';
import '../../../../core/widgets/rota_wave_header.dart';
import '../../../../core/widgets/state_views/empty_state_view.dart';
import '../../../../core/widgets/state_views/error_state_view.dart';
import '../../../../core/widgets/state_views/loading_state_view.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../auth/presentation/cubit/auth_state.dart';
import '../../domain/entities/local_notification_entity.dart';
import '../cubit/profile_cubit.dart';
import '../cubit/profile_state.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  bool _isBusy = false;
  bool _reloadRequested = false;
  String? _loadedUserId;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _loadNotifications();
      }
    });
  }

  bool _isProfileBusy(ProfileState state) {
    return state.status == ProfileStatus.loading ||
        state.status == ProfileStatus.updating;
  }

  Future<void> _loadNotifications() async {
    if (!mounted) {
      return;
    }

    if (_isBusy) {
      _reloadRequested = true;
      return;
    }

    final user = context.read<AuthCubit>().state.currentUser;

    final cubit = context.read<ProfileCubit>();

    if (user == null) {
      setState(() => _loadedUserId = null);
      return;
    }

    if (_isProfileBusy(cubit.state)) {
      _reloadRequested = true;
      return;
    }

    setState(() {
      _isBusy = true;
      _loadedUserId = null;
      _reloadRequested = false;
    });

    try {
      await cubit.loadProfileData(userId: user.id);

      if (!mounted) {
        return;
      }

      final activeUser = context.read<AuthCubit>().state.currentUser;

      if (activeUser?.id == user.id) {
        _loadedUserId = user.id;
      } else {
        _reloadRequested = true;
      }
    } finally {
      if (mounted) {
        setState(() => _isBusy = false);

        if (_reloadRequested) {
          await _loadNotifications();
        }
      }
    }
  }

  List<LocalNotificationEntity> _notificationsFor(
    ProfileState state,
    String userId,
  ) {
    return state.notifications
        .where((item) => item.recipientUserId == userId)
        .toList();
  }

  bool _canAct() {
    if (!mounted || _isBusy) {
      return false;
    }

    final user = context.read<AuthCubit>().state.currentUser;

    final state = context.read<ProfileCubit>().state;

    return user != null &&
        user.id == _loadedUserId &&
        !_isProfileBusy(state) &&
        state.status != ProfileStatus.error;
  }

  Future<bool> _runAction(
    Future<void> Function(ProfileCubit cubit, String userId) action,
  ) async {
    if (!_canAct()) {
      return false;
    }

    final user = context.read<AuthCubit>().state.currentUser!;

    final cubit = context.read<ProfileCubit>();

    setState(() => _isBusy = true);

    try {
      await action(cubit, user.id);

      if (!mounted) {
        return false;
      }

      final activeUser = context.read<AuthCubit>().state.currentUser;

      if (activeUser?.id != user.id) {
        _reloadRequested = true;
        return false;
      }

      if (cubit.state.status == ProfileStatus.error) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AppColors.errorRed,
            content: Text(
              cubit.state.errorMessage ?? 'Unable to update notifications.',
            ),
          ),
        );

        return false;
      }

      return true;
    } finally {
      if (mounted) {
        setState(() => _isBusy = false);

        if (_reloadRequested) {
          await _loadNotifications();
        }
      }
    }
  }

  Future<void> _toggleNotifications(bool enabled) async {
    await _runAction(
      (cubit, userId) => cubit.toggleNotificationsEnabled(enabled),
    );
  }

  Future<void> _markAllRead() async {
    await _runAction(
      (cubit, userId) => cubit.markAllNotificationsRead(userId: userId),
    );
  }

  Future<void> _openNotification(LocalNotificationEntity notification) async {
    if (!_canAct()) {
      return;
    }

    final user = context.read<AuthCubit>().state.currentUser!;

    if (notification.recipientUserId != user.id) {
      return;
    }

    if (!notification.isRead) {
      final success = await _runAction(
        (cubit, userId) =>
            cubit.markNotificationRead(notification.id, userId: userId),
      );

      if (!success) {
        return;
      }
    }

    if (!mounted ||
        ModalRoute.of(context)?.isCurrent != true ||
        context.read<AuthCubit>().state.currentUser?.id != user.id) {
      return;
    }

    final objectionId = notification.relatedObjectionId;
    final noteId = notification.relatedNoteId;

    if (objectionId != null && objectionId.trim().isNotEmpty) {
      await context.push(RouteNames.objectionDetail(objectionId));
    } else if (noteId != null && noteId.trim().isNotEmpty) {
      await context.push(RouteNames.noteReader(noteId));
    } else {
      return;
    }

    if (mounted) {
      await _loadNotifications();
    }
  }

  Widget _buildControlCard({
    required ProfileState state,
    required int unreadCount,
    required bool busy,
  }) {
    return Card(
      color: AppColors.cardSurface,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            SwitchListTile(
              title: const Text(
                'Enable Local OCR Objection Alerts',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryNavy,
                ),
              ),
              subtitle: const Text('Manage your local notification preference'),
              value: state.notificationsEnabled,
              onChanged: busy ? null : _toggleNotifications,
            ),
            const Divider(),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '$unreadCount Unread',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryNavy,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: busy || unreadCount == 0 ? null : _markAllRead,
                  child: const Text('Mark All Read'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationCard(
    LocalNotificationEntity notification,
    bool busy,
  ) {
    return Card(
      color: notification.isRead
          ? AppColors.cardSurface
          : AppColors.accentTurquoiseSurface,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: busy ? null : () => _openNotification(notification),
        child: Container(
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(
                color: notification.isRead
                    ? AppColors.dividerBorder
                    : AppColors.accentTurquoise,
                width: 4,
              ),
            ),
          ),
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                backgroundColor: AppColors.primaryNavy,
                child: Icon(
                  notification.isRead
                      ? Icons.notifications_none
                      : Icons.notifications_active_outlined,
                  color: AppColors.textOnNavy,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      notification.title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: notification.isRead
                            ? FontWeight.w500
                            : FontWeight.bold,
                        color: AppColors.primaryNavy,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      notification.body,
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        Text(
                          DateTimeHelper.formatRelativeTime(
                            notification.createdAt,
                          ),
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        if (!notification.isRead)
                          const Text(
                            'Unread',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primaryNavy,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              if (notification.relatedObjectionId != null ||
                  notification.relatedNoteId != null)
                const Icon(Icons.chevron_right, color: AppColors.primaryNavy),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContent(ProfileState state, String? userId) {
    if (userId == null) {
      return const EmptyStateView(
        icon: Icons.person_outline,
        title: 'Account Unavailable',
        message: 'Sign in to view your notifications.',
      );
    }

    if (_loadedUserId != userId) {
      return const LoadingStateView(message: 'Loading your notifications...');
    }

    if (state.status == ProfileStatus.error) {
      return ErrorStateView(
        message: state.errorMessage ?? 'Unable to load notifications.',
        onRetry: _isBusy ? null : _loadNotifications,
      );
    }

    final notifications = _notificationsFor(state, userId);

    final unreadCount = notifications.where((item) => !item.isRead).length;

    final busy = _isBusy || _isProfileBusy(state);

    return RefreshIndicator(
      onRefresh: _loadNotifications,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        itemCount: notifications.isEmpty ? 2 : notifications.length + 1,
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          if (index == 0) {
            return Column(
              children: [
                _buildControlCard(
                  state: state,
                  unreadCount: unreadCount,
                  busy: busy,
                ),
                if (busy) const LinearProgressIndicator(),
              ],
            );
          }

          if (notifications.isEmpty) {
            return const EmptyStateView(
              icon: Icons.notifications_none,
              title: 'No Notifications Yet',
              message:
                  'OCR objection alerts and Note Owner '
                  'review updates will appear here.',
            );
          }

          return _buildNotificationCard(notifications[index - 1], busy);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userId = context.watch<AuthCubit>().state.currentUser?.id;

    return BlocListener<AuthCubit, AuthState>(
      listenWhen: (previous, current) =>
          previous.currentUser?.id != current.currentUser?.id,
      listener: (context, state) {
        setState(() => _loadedUserId = null);
        _loadNotifications();
      },
      child: BlocConsumer<ProfileCubit, ProfileState>(
        listener: (context, state) {
          if (_reloadRequested &&
              !_isBusy &&
              !_isProfileBusy(state) &&
              ModalRoute.of(context)?.isCurrent == true) {
            _loadNotifications();
          }
        },
        builder: (context, state) {
          final busy = _isBusy || _isProfileBusy(state);

          return PopScope(
            canPop: !_isBusy,
            child: Scaffold(
              backgroundColor: AppColors.scaffoldBackground,
              body: SafeArea(
                child: Column(
                  children: [
                    RotaWaveHeader(
                      title: 'Local Notifications',
                      subtitle:
                          'OCR objection alerts & owner '
                          'review updates',
                      showBackButton: !busy,
                    ),
                    Expanded(child: _buildContent(state, userId)),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
