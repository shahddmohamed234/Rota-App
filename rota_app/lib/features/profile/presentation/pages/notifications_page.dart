import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/utils/date_time_helper.dart';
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
    required BuildContext context,
    required ProfileState state,
    required int unreadCount,
    required bool busy,
  }) {
    final textTheme = Theme.of(context).textTheme;

    return DecoratedBox(
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.all(Radius.circular(AppDimensions.radiusMD)),
        boxShadow: AppColors.softCardShadows,
      ),
      child: Card(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: AppColors.cardSurface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(
            Radius.circular(AppDimensions.radiusMD),
          ),
          side: BorderSide(color: AppColors.dividerBorder),
        ),
        child: Column(
          children: [
            SwitchListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.spaceMD,
                vertical: 6,
              ),
              activeThumbColor: AppColors.textOnNavy,
              activeTrackColor: AppColors.primaryNavy,
              title: Text(
                'Enable Local OCR Objection Alerts',
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              subtitle: Text(
                'Manage your local notification preference',
                style: textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              value: state.notificationsEnabled,
              onChanged: busy ? null : _toggleNotifications,
            ),
            const Divider(height: 1, color: AppColors.dividerBorder),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.spaceMD,
                vertical: 6,
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: unreadCount > 0
                          ? AppColors.accentSkySurface
                          : AppColors.elevatedSurface,
                      borderRadius: const BorderRadius.all(
                        Radius.circular(AppDimensions.radiusPill),
                      ),
                      border: unreadCount > 0
                          ? Border.all(color: const Color(0xFFBAE6FD))
                          : null,
                    ),
                    child: Text(
                      '$unreadCount Unread',
                      style: textTheme.labelSmall?.copyWith(
                        color: unreadCount > 0
                            ? AppColors.accentSky
                            : AppColors.textSecondary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: busy || unreadCount == 0 ? null : _markAllRead,
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.accentSky,
                    ),
                    child: const Text('Mark All Read'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationCard(
    BuildContext context,
    LocalNotificationEntity notification,
    bool busy,
  ) {
    final textTheme = Theme.of(context).textTheme;
    final isUnread = !notification.isRead;
    final hasLink =
        (notification.relatedObjectionId?.trim().isNotEmpty ?? false) ||
        (notification.relatedNoteId?.trim().isNotEmpty ?? false);

    return DecoratedBox(
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.all(Radius.circular(14)),
        boxShadow: AppColors.softCardShadows,
      ),
      child: Card(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: AppColors.cardSurface,
        surfaceTintColor: Colors.transparent,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: const BorderRadius.all(Radius.circular(14)),
          side: BorderSide(
            color: isUnread
                ? const Color(0xFFBAE6FD)
                : AppColors.dividerBorder,
          ),
        ),
        child: InkWell(
          onTap: busy ? null : () => _openNotification(notification),
          child: Container(
            decoration: BoxDecoration(
              border: isUnread
                  ? const Border(
                      left: BorderSide(color: AppColors.accentSky, width: 3.5),
                    )
                  : null,
            ),
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: isUnread
                        ? AppColors.accentSkySurface
                        : AppColors.elevatedSurface,
                    borderRadius: const BorderRadius.all(Radius.circular(10)),
                    border: isUnread
                        ? Border.all(color: const Color(0xFFBAE6FD))
                        : null,
                  ),
                  child: Icon(
                    isUnread
                        ? Icons.notifications_active_outlined
                        : Icons.notifications_none_rounded,
                    size: 19,
                    color: isUnread
                        ? AppColors.accentSky
                        : AppColors.textSecondary,
                  ),
                ),
                const SizedBox(width: AppDimensions.spaceSM),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              notification.title,
                              style: textTheme.titleSmall?.copyWith(
                                fontWeight: isUnread
                                    ? FontWeight.w700
                                    : FontWeight.w600,
                                color: AppColors.textPrimary,
                                height: 1.28,
                              ),
                            ),
                          ),
                          if (isUnread) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: const BoxDecoration(
                                color: AppColors.accentSkySurface,
                                borderRadius: BorderRadius.all(
                                  Radius.circular(6),
                                ),
                                border: Border.fromBorderSide(
                                  BorderSide(color: Color(0xFFBAE6FD)),
                                ),
                              ),
                              child: Text(
                                'Unread',
                                style: textTheme.labelSmall?.copyWith(
                                  color: AppColors.accentSky,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 5),
                      Text(
                        notification.body,
                        style: textTheme.bodySmall?.copyWith(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                          height: 1.42,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        DateTimeHelper.formatRelativeTime(
                          notification.createdAt,
                        ),
                        style: textTheme.labelSmall?.copyWith(
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                if (hasLink) ...[
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.chevron_right_rounded,
                    size: 20,
                    color: AppColors.textMuted,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    ProfileState state,
    String? userId,
  ) {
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
      color: AppColors.accentSky,
      onRefresh: _loadNotifications,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.pageHorizontalPadding,
          vertical: AppDimensions.spaceMD,
        ),
        itemCount: notifications.isEmpty ? 2 : notifications.length + 1,
        separatorBuilder: (context, index) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          if (index == 0) {
            return Column(
              children: [
                _buildControlCard(
                  context: context,
                  state: state,
                  unreadCount: unreadCount,
                  busy: busy,
                ),
                if (busy)
                  const LinearProgressIndicator(color: AppColors.accentSky),
              ],
            );
          }

          if (notifications.isEmpty) {
            return const EmptyStateView(
              icon: Icons.notifications_none_rounded,
              title: 'No Notifications Yet',
              message:
                  'OCR objection alerts and Note Owner '
                  'review updates will appear here.',
            );
          }

          return _buildNotificationCard(
            context,
            notifications[index - 1],
            busy,
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final navigator = Navigator.maybeOf(context);
    final canPop =
        ModalRoute.of(context)?.canPop ?? navigator?.canPop() ?? false;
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
                    Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0xFFFFFFFF), Color(0xFFEAF4FC)],
                        ),
                        border: Border(
                          bottom: BorderSide(color: AppColors.dividerBorder),
                        ),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppDimensions.pageHorizontalPadding,
                        vertical: AppDimensions.spaceSM,
                      ),
                      child: Row(
                        children: [
                          if (!busy) ...[
                            IconButton(
                              tooltip: MaterialLocalizations.of(
                                context,
                              ).backButtonTooltip,
                              onPressed: canPop
                                  ? () => navigator?.maybePop()
                                  : null,
                              style: IconButton.styleFrom(
                                backgroundColor: AppColors.cardSurface,
                                foregroundColor: AppColors.textPrimary,
                                side: const BorderSide(
                                  color: AppColors.dividerBorder,
                                ),
                                shape: const RoundedRectangleBorder(
                                  borderRadius: BorderRadius.all(
                                    Radius.circular(11),
                                  ),
                                ),
                                minimumSize: const Size(40, 40),
                                tapTargetSize: MaterialTapTargetSize.padded,
                              ),
                              icon: const BackButtonIcon(),
                            ),
                            const SizedBox(width: AppDimensions.spaceSM),
                          ],
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Semantics(
                                  header: true,
                                  child: Text(
                                    'Local Notifications',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: textTheme.titleLarge?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: -0.35,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                                Text(
                                  'OCR objection alerts & owner review updates',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: textTheme.bodySmall?.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(child: _buildContent(context, state, userId)),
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