/*
 * ============================================================================
 * FILE: lib/features/profile/presentation/cubit/profile_cubit.dart
 * OWNER: Developer 5 (State & Business Logic Lead)
 * PHASE: Phase 2 — Local Data Layer, Cubits, Feature Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Drives `ProfilePage`, `EditProfilePage`, `ChangePasswordPage`, and
 * `NotificationsPage`, synchronizing profile updates back to `AuthCubit`.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `package:flutter_bloc/flutter_bloc.dart`
 * - `lib/features/auth/presentation/cubit/auth_cubit.dart`
 * - `lib/features/profile/domain/usecases/change_password_usecase.dart`
 * - `lib/features/profile/domain/usecases/manage_local_notifications_usecase.dart`
 * - `lib/features/profile/domain/usecases/update_student_profile_usecase.dart`
 * - `lib/features/profile/presentation/cubit/profile_state.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Constraint 2 (Cubit Only): Exposes direct async methods without BLoC events.
 * - Rule 1 & Rule 5: Updates `UserEntity` via `UpdateStudentProfileUseCase` and
 *   notifies `AuthCubit.updateCurrentUser(updatedUser)`.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class ProfileCubit extends Cubit<ProfileState>`:
 *    - Injected dependencies: `UpdateStudentProfileUseCase`, `ChangePasswordUseCase`,
 *      `ManageLocalNotificationsUseCase`, `AuthCubit`.
 * 2. Methods to implement:
 *    - `Future<void> loadProfileData({required String userId}) async`:
 *      - Fetches `manageLocalNotificationsUseCase.getNotifications(userId)` and `isEnabled()`, emitting `ProfileStatus.loaded`.
 *    - `Future<void> updateProfile({required String userId, required String fullName, required String university, required String department, required int semester, String? studentNumber}) async`:
 *      - Emits `updating`, calls `updateStudentProfileUseCase(...)`.
 *      - On `Right(updatedUser)`: calls `authCubit.updateCurrentUser(updatedUser)` and emits `ProfileStatus.updateSuccess`.
 *    - `Future<void> changePassword({required String userId, required String currentPassword, required String newPassword, required String confirmNewPassword}) async`:
 *      - Emits `updating`, calls `changePasswordUseCase(...)`, emits `ProfileStatus.passwordChangeSuccess` or `ProfileStatus.error`.
 *    - `Future<void> markNotificationRead(String notificationId, {required String userId}) async`
 *    - `Future<void> markAllNotificationsRead({required String userId}) async`
 *    - `Future<void> toggleNotificationsEnabled(bool enabled) async`
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [x] Implement `ProfileCubit` with profile update, password change, and notification management methods.
 * ============================================================================
 */

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../domain/entities/local_notification_entity.dart';
import '../../domain/usecases/change_password_usecase.dart';
import '../../domain/usecases/manage_local_notifications_usecase.dart';
import '../../domain/usecases/update_student_profile_usecase.dart';
import 'profile_state.dart';

/// Drives Profile, Edit Profile, Change Password, and Local Notifications,
/// syncing updated student metadata back into [AuthCubit].
class ProfileCubit extends Cubit<ProfileState> {
  final UpdateStudentProfileUseCase updateStudentProfileUseCase;
  final ChangePasswordUseCase changePasswordUseCase;
  final ManageLocalNotificationsUseCase manageLocalNotificationsUseCase;
  final AuthCubit authCubit;

  int _loadRequestToken = 0;
  String? _activeUserId;
  bool _isUpdating = false;

  /// Creates a [ProfileCubit] with its required Domain use cases and [authCubit].
  ProfileCubit({
    required this.updateStudentProfileUseCase,
    required this.changePasswordUseCase,
    required this.manageLocalNotificationsUseCase,
    required this.authCubit,
  }) : super(ProfileState.initial());

  /// Loads local notifications and notification preference for [userId].
  ///
  /// Ignores stale responses if a newer refresh or account switch superseded it.
  Future<void> loadProfileData({required String userId}) async {
    _activeUserId = userId;
    final int requestToken = ++_loadRequestToken;

    emit(
      state.copyWith(
        status: ProfileStatus.loading,
        clearErrorMessage: true,
        clearSuccessMessage: true,
      ),
    );

    final Either<Failure, List<LocalNotificationEntity>> notificationsResult =
        await manageLocalNotificationsUseCase.getNotifications(userId);
    final Either<Failure, bool> enabledResult =
        await manageLocalNotificationsUseCase.isEnabled();
    if (requestToken != _loadRequestToken || _activeUserId != userId) {
      return;
    }

    notificationsResult.fold(
      (Failure failure) => emit(
        state.copyWith(
          status: ProfileStatus.error,
          errorMessage: failure.message,
        ),
      ),
      (List<LocalNotificationEntity> notifications) {
        final List<LocalNotificationEntity> sorted =
            List<LocalNotificationEntity>.from(notifications)..sort(
              (LocalNotificationEntity a, LocalNotificationEntity b) =>
                  b.createdAt.compareTo(a.createdAt),
            );
        emit(
          state.copyWith(
            status: ProfileStatus.loaded,
            notifications: sorted,
            notificationsEnabled:
                enabledResult.rightOrNull ?? state.notificationsEnabled,
            clearErrorMessage: true,
          ),
        );
      },
    );
  }

  /// Updates the student's academic profile and syncs [AuthCubit.updateCurrentUser].
  Future<void> updateProfile({
    required String userId,
    required String fullName,
    required String university,
    required String department,
    required int semester,
    String? studentNumber,
  }) async {
    if (_isUpdating || state.status == ProfileStatus.updating) {
      return;
    }
    _isUpdating = true;

    try {
      emit(
        state.copyWith(
          status: ProfileStatus.updating,
          clearErrorMessage: true,
          clearSuccessMessage: true,
        ),
      );

      final Either<Failure, UserEntity> result =
          await updateStudentProfileUseCase(
            UpdateProfileParams(
              userId: userId,
              fullName: fullName,
              university: university,
              department: department,
              semester: semester,
              studentNumber: studentNumber,
            ),
          );

      _isUpdating = false;
      if (_activeUserId != null && _activeUserId != userId) {
        return;
      }

      result.fold(
        (Failure failure) => emit(
          state.copyWith(
            status: ProfileStatus.error,
            errorMessage: failure.message,
          ),
        ),
        (UserEntity updatedUser) {
          authCubit.updateCurrentUser(updatedUser);
          emit(
            state.copyWith(
              status: ProfileStatus.updateSuccess,
              successMessage: 'Profile updated successfully.',
              clearErrorMessage: true,
            ),
          );
        },
      );
    } finally {
      _isUpdating = false;
    }
  }

  /// Validates and updates the student's local SHA-256 password.
  Future<void> changePassword({
    required String userId,
    required String currentPassword,
    required String newPassword,
    required String confirmNewPassword,
  }) async {
    if (_isUpdating || state.status == ProfileStatus.updating) {
      return;
    }
    _isUpdating = true;

    try {
      emit(
        state.copyWith(
          status: ProfileStatus.updating,
          clearErrorMessage: true,
          clearSuccessMessage: true,
        ),
      );

      final Either<Failure, void> result = await changePasswordUseCase(
        ChangePasswordParams(
          userId: userId,
          currentPassword: currentPassword,
          newPassword: newPassword,
          confirmNewPassword: confirmNewPassword,
        ),
      );

      _isUpdating = false;
      if (_activeUserId != null && _activeUserId != userId) {
        return;
      }

      result.fold(
        (Failure failure) => emit(
          state.copyWith(
            status: ProfileStatus.error,
            errorMessage: failure.message,
          ),
        ),
        (_) => emit(
          state.copyWith(
            status: ProfileStatus.passwordChangeSuccess,
            successMessage: 'Password changed successfully.',
            clearErrorMessage: true,
          ),
        ),
      );
    } finally {
      _isUpdating = false;
    }
  }

  /// Marks a single [notificationId] as read and reloads notifications.
  Future<void> markNotificationRead(
    String notificationId, {
    required String userId,
  }) async {
    final Either<Failure, void> result =
        await manageLocalNotificationsUseCase.markAsRead(notificationId);
    if (_activeUserId != null && _activeUserId != userId) {
      return;
    }

    await result.fold(
      (Failure failure) async {
        emit(
          state.copyWith(
            status: ProfileStatus.error,
            errorMessage: failure.message,
          ),
        );
      },
      (_) => loadProfileData(userId: userId),
    );
  }

  /// Marks all notifications belonging to [userId] as read.
  Future<void> markAllNotificationsRead({required String userId}) async {
    final Either<Failure, void> result =
        await manageLocalNotificationsUseCase.markAllAsRead(userId);
    if (_activeUserId != null && _activeUserId != userId) {
      return;
    }

    await result.fold(
      (Failure failure) async {
        emit(
          state.copyWith(
            status: ProfileStatus.error,
            errorMessage: failure.message,
          ),
        );
      },
      (_) => loadProfileData(userId: userId),
    );
  }

  /// Toggles and persists the local notifications preference.
  Future<void> toggleNotificationsEnabled(bool enabled) async {
    final Either<Failure, bool> result =
        await manageLocalNotificationsUseCase.setEnabled(enabled);

    result.fold(
      (Failure failure) => emit(
        state.copyWith(
          status: ProfileStatus.error,
          errorMessage: failure.message,
        ),
      ),
      (bool updatedValue) => emit(
        state.copyWith(
          notificationsEnabled: updatedValue,
          clearErrorMessage: true,
        ),
      ),
    );
  }
}
