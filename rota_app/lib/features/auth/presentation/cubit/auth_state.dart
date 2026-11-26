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
 * - [ ] Define `AuthStatus` enum and `AuthState` class extending `Equatable`.
 * - [ ] Implement `copyWith`, `isAuthenticated`, and `props`.
 * ============================================================================
 */
