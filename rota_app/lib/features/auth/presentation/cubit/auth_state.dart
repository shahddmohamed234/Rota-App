/*
 * ============================================================================
 * FILE: lib/features/auth/presentation/cubit/auth_state.dart
 * OWNER: Developer 5 (State & Business Logic Lead)
 * PHASE: Phase 2 — Local Data Layer, Cubits, Feature Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Defines immutable `Equatable` states for `AuthCubit`, covering initial
 * session checks, authenticated `.edu` student session, unauthenticated state,
 * 2-step Mock OTP password recovery progress, and authentication error states.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `package:equatable/equatable.dart`
 * - `lib/features/auth/domain/entities/user_entity.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Constraint 2 (Cubit Only + Equatable): Pure `Equatable` state classes with
 *   no BLoC event classes.
 * - Rule 1 & Rule 4: Tracks `currentUser` (`UserEntity?`) and `demoAccounts`
 *   (`List<UserEntity>`) so `AuthGuard`, `ObjectionReviewDetailPage`, and
 *   `DemoAccountSwitcherCard` always have synchronous access to the active user.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Define `enum AuthStatus { initial, loading, authenticated, unauthenticated, otpSent, passwordResetSuccess, error }`.
 * 2. Create `class AuthState extends Equatable`:
 *    - `final AuthStatus status;`
 *    - `final UserEntity? currentUser;`
 *    - `final List<UserEntity> demoAccounts;`
 *    - `final String? activeMockOtp;` (populated when `status == AuthStatus.otpSent`)
 *    - `final String? resetTargetEmail;`
 *    - `final String? errorMessage;`
 *    - `final String? infoMessage;`
 * 3. Convenience getters:
 *    - `bool get isAuthenticated => status == AuthStatus.authenticated && currentUser != null;`
 *    - `bool get isLoading => status == AuthStatus.loading;`
 * 4. Implement `const AuthState({...})`, `factory AuthState.initial()`, `AuthState copyWith({...})`, and `props`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [x] Define `AuthStatus` enum and `AuthState` class extending `Equatable`.
 * - [x] Implement `copyWith`, `isAuthenticated`, and `props`.
 * ============================================================================
 */

import 'package:equatable/equatable.dart';

import '../../domain/entities/user_entity.dart';

/// Lifecycle states for authentication, password reset, and demo switching.
enum AuthStatus {
  initial,
  loading,
  authenticated,
  unauthenticated,
  otpSent,
  passwordResetSuccess,
  error,
}

/// Immutable state managed by [AuthCubit].
class AuthState extends Equatable {
  final AuthStatus status;
  final UserEntity? currentUser;
  final List<UserEntity> demoAccounts;
  final String? activeMockOtp;
  final String? resetTargetEmail;
  final String? errorMessage;
  final String? infoMessage;

  /// Creates an [AuthState] instance.
  const AuthState({
    this.status = AuthStatus.initial,
    this.currentUser,
    this.demoAccounts = const <UserEntity>[],
    this.activeMockOtp,
    this.resetTargetEmail,
    this.errorMessage,
    this.infoMessage,
  });

  /// Creates the initial unauthenticated [AuthState].
  factory AuthState.initial() => const AuthState();

  /// Whether a student currently holds an authenticated session.
  bool get isAuthenticated =>
      status == AuthStatus.authenticated && currentUser != null;

  /// Whether an authentication operation is currently in progress.
  bool get isLoading => status == AuthStatus.loading;

  /// Returns a copy of this state with the provided fields updated.
  AuthState copyWith({
    AuthStatus? status,
    UserEntity? currentUser,
    bool clearCurrentUser = false,
    List<UserEntity>? demoAccounts,
    String? activeMockOtp,
    bool clearActiveMockOtp = false,
    String? resetTargetEmail,
    bool clearResetTargetEmail = false,
    String? errorMessage,
    bool clearErrorMessage = false,
    String? infoMessage,
    bool clearInfoMessage = false,
  }) {
    return AuthState(
      status: status ?? this.status,
      currentUser: clearCurrentUser ? null : (currentUser ?? this.currentUser),
      demoAccounts: demoAccounts ?? this.demoAccounts,
      activeMockOtp: clearActiveMockOtp
          ? null
          : (activeMockOtp ?? this.activeMockOtp),
      resetTargetEmail: clearResetTargetEmail
          ? null
          : (resetTargetEmail ?? this.resetTargetEmail),
      errorMessage: clearErrorMessage
          ? null
          : (errorMessage ?? this.errorMessage),
      infoMessage: clearInfoMessage ? null : (infoMessage ?? this.infoMessage),
    );
  }

  @override
  List<Object?> get props => <Object?>[
    status,
    currentUser,
    demoAccounts,
    activeMockOtp,
    resetTargetEmail,
    errorMessage,
    infoMessage,
  ];
}
