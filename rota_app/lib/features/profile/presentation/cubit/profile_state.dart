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
 * - [ ] Define `ProfileStatus` and `ProfileState` extending `Equatable`.
 * ============================================================================
 */
