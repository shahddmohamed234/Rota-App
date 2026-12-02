/*
 * ============================================================================
 * FILE: lib/features/profile/presentation/cubit/profile_state.dart
 * OWNER: Developer 5 (State & Business Logic Lead)
 * PHASE: Phase 2 — Local Data Layer, Cubits, Feature Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Immutable `Equatable` state for `ProfileCubit` managing the student's local
 * notifications, unread notification count, notification preference toggle, and
 * profile/password update status.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `package:equatable/equatable.dart`
 * - `lib/features/profile/domain/entities/local_notification_entity.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Constraint 2 (Cubit Only + Equatable): Pure `Equatable` state with zero
 *   Karma points or cloud settings.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Define `enum ProfileStatus { initial, loading, loaded, updating, updateSuccess, passwordChangeSuccess, error }`.
 * 2. Create `class ProfileState extends Equatable`:
 *    - `final ProfileStatus status;`
 *    - `final List<LocalNotificationEntity> notifications;`
 *    - `final bool notificationsEnabled;`
 *    - `final String? errorMessage;`
 *    - `final String? successMessage;`
 * 3. Convenience getter:
 *    - `int get unreadNotificationsCount => notifications.where((n) => !n.isRead).length;`
 * 4. Implement `const ProfileState({...})`, `factory ProfileState.initial()`, `copyWith`, and `props`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [x] Define `ProfileStatus` and `ProfileState` extending `Equatable`.
 * ============================================================================
 */

import 'package:equatable/equatable.dart';

import '../../domain/entities/local_notification_entity.dart';

/// Lifecycle states for Profile, Edit Profile, Password Change, and Notifications.
enum ProfileStatus {
  initial,
  loading,
  loaded,
  updating,
  updateSuccess,
  passwordChangeSuccess,
  error,
}

/// Immutable state managed by [ProfileCubit].
class ProfileState extends Equatable {
  final ProfileStatus status;
  final List<LocalNotificationEntity> notifications;
  final bool notificationsEnabled;
  final String? errorMessage;
  final String? successMessage;

  /// Creates a [ProfileState].
  const ProfileState({
    this.status = ProfileStatus.initial,
    this.notifications = const <LocalNotificationEntity>[],
    this.notificationsEnabled = true,
    this.errorMessage,
    this.successMessage,
  });

  /// Creates the initial [ProfileState].
  factory ProfileState.initial() => const ProfileState();

  /// Total number of unread local notifications.
  int get unreadNotificationsCount =>
      notifications.where((LocalNotificationEntity n) => !n.isRead).length;

  /// Returns a copy of this state with the provided fields updated.
  ProfileState copyWith({
    ProfileStatus? status,
    List<LocalNotificationEntity>? notifications,
    bool? notificationsEnabled,
    String? errorMessage,
    bool clearErrorMessage = false,
    String? successMessage,
    bool clearSuccessMessage = false,
  }) {
    return ProfileState(
      status: status ?? this.status,
      notifications: notifications ?? this.notifications,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      errorMessage: clearErrorMessage
          ? null
          : (errorMessage ?? this.errorMessage),
      successMessage: clearSuccessMessage
          ? null
          : (successMessage ?? this.successMessage),
    );
  }

  @override
  List<Object?> get props => <Object?>[
    status,
    notifications,
    notificationsEnabled,
    errorMessage,
    successMessage,
  ];
}
