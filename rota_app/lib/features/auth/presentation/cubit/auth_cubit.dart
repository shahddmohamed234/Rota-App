/*
 * ============================================================================
 * FILE: lib/features/auth/presentation/cubit/auth_cubit.dart
 * OWNER: Developer 5 (State & Business Logic Lead)
 * PHASE: Phase 2 — Local Data Layer, Cubits, Feature Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Manages global authentication state, `.edu` login, student registration,
 * Mock 6-digit OTP password reset, logout, and the Profile Demo Account
 * Switcher (`Student A <-> Student B`).
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `package:flutter_bloc/flutter_bloc.dart`
 * - `lib/features/auth/domain/usecases/get_current_user_usecase.dart`
 * - `lib/features/auth/domain/usecases/login_with_edu_mail_usecase.dart`
 * - `lib/features/auth/domain/usecases/logout_usecase.dart`
 * - `lib/features/auth/domain/usecases/register_student_usecase.dart`
 * - `lib/features/auth/domain/usecases/reset_password_otp_usecase.dart`
 * - `lib/features/auth/presentation/cubit/auth_state.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Constraint 2 (Cubit Only): Exposes direct async methods (no BLoC events).
 * - Rule 1 (.edu Domain Gate, SHA-256 & Mock OTP): Drives login, signup, and
 *   6-digit OTP reset flows while exposing `currentUser` to `AuthGuard`.
 * - Rule 4 (Demo Account Switcher): Provides `switchDemoAccount(String userId)`
 *   so evaluators can switch between Student A (Note Owner) and Student B
 *   (Objection Submitter) in one tap from `ProfilePage`.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class AuthCubit extends Cubit<AuthState>`:
 *    - Injected dependencies:
 *      - `final GetCurrentUserUseCase getCurrentUserUseCase;`
 *      - `final LoginWithEduMailUseCase loginWithEduMailUseCase;`
 *      - `final RegisterStudentUseCase registerStudentUseCase;`
 *      - `final LogoutUseCase logoutUseCase;`
 *      - `final ResetPasswordOtpUseCase resetPasswordOtpUseCase;`
 * 2. Methods to implement:
 *    - `Future<void> checkSession() async`:
 *      - Emits `loading`, fetches `getDemoAccounts()` and `getCurrentUserUseCase()`.
 *      - If user exists, emits `AuthStatus.authenticated` with `currentUser` and `demoAccounts`; else emits `AuthStatus.unauthenticated`.
 *    - `Future<void> login({required String email, required String password}) async`:
 *      - Emits `loading`, calls `loginWithEduMailUseCase(LoginParams(email: email, password: password))`.
 *      - On `Left(failure)` -> emits `AuthStatus.error` with `errorMessage: failure.message`.
 *      - On `Right(user)` -> emits `AuthStatus.authenticated` with `currentUser: user`.
 *    - `Future<void> register({...}) async`:
 *      - Emits `loading`, calls `registerStudentUseCase(RegisterStudentParams(...))`.
 *      - Emits `authenticated` on success or `error` on failure.
 *    - `Future<void> requestPasswordResetOtp(String email) async`:
 *      - Calls `resetPasswordOtpUseCase.requestOtp(email: email)`.
 *      - Emits `AuthStatus.otpSent` with `activeMockOtp: otp` and `resetTargetEmail: email`.
 *    - `Future<void> confirmOtpAndResetPassword({required String email, required String otpCode, required String newPassword}) async`:
 *      - Calls `resetPasswordOtpUseCase.confirmOtpAndReset(...)`.
 *      - Emits `AuthStatus.passwordResetSuccess`.
 *    - `Future<void> switchDemoAccount(String targetUserId) async`:
 *      - Calls `getCurrentUserUseCase.switchDemoAccount(targetUserId)`.
 *      - Updates `currentUser` and emits `AuthStatus.authenticated` with `infoMessage: 'Switched active demo account to ${user.fullName}'`.
 *    - `void updateCurrentUser(UserEntity updatedUser)` (called by `ProfileCubit` when student edits their profile name/department).
 *    - `Future<void> logout() async`:
 *      - Calls `logoutUseCase()` and emits `AuthStatus.unauthenticated` with `currentUser: null`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [x] Implement `AuthCubit` with `checkSession`, `login`, `register`, `requestPasswordResetOtp`, `confirmOtpAndResetPassword`, `switchDemoAccount`, `updateCurrentUser`, and `logout`.
 * ============================================================================
 */

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/usecases/get_current_user_usecase.dart';
import '../../domain/usecases/login_with_edu_mail_usecase.dart';
import '../../domain/usecases/logout_usecase.dart';
import '../../domain/usecases/register_student_usecase.dart';
import '../../domain/usecases/reset_password_otp_usecase.dart';
import 'auth_state.dart';

/// Manages global authentication state, `.edu` login, registration,
/// Mock 6-digit OTP password reset, logout, and Demo Account switching.
class AuthCubit extends Cubit<AuthState> {
  final GetCurrentUserUseCase getCurrentUserUseCase;
  final LoginWithEduMailUseCase loginWithEduMailUseCase;
  final RegisterStudentUseCase registerStudentUseCase;
  final LogoutUseCase logoutUseCase;
  final ResetPasswordOtpUseCase resetPasswordOtpUseCase;

  bool _isSwitchInFlight = false;
  int _sessionGeneration = 0;

  /// Creates an [AuthCubit] with its required Domain use cases.
  AuthCubit({
    required this.getCurrentUserUseCase,
    required this.loginWithEduMailUseCase,
    required this.registerStudentUseCase,
    required this.logoutUseCase,
    required this.resetPasswordOtpUseCase,
  }) : super(AuthState.initial());

  /// Loads available demo accounts and checks if a local `.edu` session exists.
  Future<void> checkSession() async {
    final int generation = ++_sessionGeneration;
    emit(
      state.copyWith(
        status: AuthStatus.loading,
        clearErrorMessage: true,
        clearInfoMessage: true,
      ),
    );

    final List<UserEntity> demoAccounts = await _loadDemoAccountsOrKeepCurrent();
    final Either<Failure, UserEntity?> result = await getCurrentUserUseCase();
    if (generation != _sessionGeneration) {
      return;
    }

    result.fold(
      (Failure failure) => emit(
        state.copyWith(
          status: AuthStatus.unauthenticated,
          clearCurrentUser: true,
          demoAccounts: demoAccounts,
          errorMessage: failure.message,
        ),
      ),
      (UserEntity? user) {
        if (user != null) {
          emit(
            state.copyWith(
              status: AuthStatus.authenticated,
              currentUser: user,
              demoAccounts: demoAccounts,
              clearErrorMessage: true,
            ),
          );
        } else {
          emit(
            state.copyWith(
              status: AuthStatus.unauthenticated,
              clearCurrentUser: true,
              demoAccounts: demoAccounts,
              clearErrorMessage: true,
            ),
          );
        }
      },
    );
  }

  /// Authenticates a student using a university `.edu` or `.edu.tr` email.
  Future<void> login({
    required String email,
    required String password,
  }) async {
    final int generation = ++_sessionGeneration;
    emit(
      state.copyWith(
        status: AuthStatus.loading,
        clearErrorMessage: true,
        clearInfoMessage: true,
      ),
    );

    final Either<Failure, UserEntity> result = await loginWithEduMailUseCase(
      LoginParams(email: email, password: password),
    );
    if (generation != _sessionGeneration) {
      return;
    }

    await result.fold(
      (Failure failure) async {
        emit(
          state.copyWith(
            status: AuthStatus.error,
            errorMessage: failure.message,
          ),
        );
      },
      (UserEntity user) async {
        final List<UserEntity> demoAccounts =
            await _loadDemoAccountsOrKeepCurrent();
        if (generation != _sessionGeneration) {
          return;
        }
        emit(
          state.copyWith(
            status: AuthStatus.authenticated,
            currentUser: user,
            demoAccounts: demoAccounts,
            clearErrorMessage: true,
          ),
        );
      },
    );
  }

  /// Registers a new student account and signs them in immediately.
  Future<void> register({
    required String fullName,
    required String email,
    required String password,
    required String university,
    required String department,
    int semester = 3,
    bool acceptedTerms = true,
  }) async {
    final int generation = ++_sessionGeneration;
    emit(
      state.copyWith(
        status: AuthStatus.loading,
        clearErrorMessage: true,
        clearInfoMessage: true,
      ),
    );

    final Either<Failure, UserEntity> result = await registerStudentUseCase(
      RegisterStudentParams(
        fullName: fullName,
        email: email,
        password: password,
        university: university,
        department: department,
        semester: semester,
        acceptedTerms: acceptedTerms,
      ),
    );
    if (generation != _sessionGeneration) {
      return;
    }

    await result.fold(
      (Failure failure) async {
        emit(
          state.copyWith(
            status: AuthStatus.error,
            errorMessage: failure.message,
          ),
        );
      },
      (UserEntity user) async {
        final List<UserEntity> demoAccounts =
            await _loadDemoAccountsOrKeepCurrent();
        if (generation != _sessionGeneration) {
          return;
        }
        emit(
          state.copyWith(
            status: AuthStatus.authenticated,
            currentUser: user,
            demoAccounts: demoAccounts,
            clearErrorMessage: true,
          ),
        );
      },
    );
  }

  /// Step 1 of password recovery: generates and exposes a local 6-digit mock OTP.
  Future<void> requestPasswordResetOtp(String email) async {
    emit(
      state.copyWith(
        status: AuthStatus.loading,
        clearErrorMessage: true,
        clearInfoMessage: true,
      ),
    );

    final Either<Failure, String> result =
        await resetPasswordOtpUseCase.requestOtp(email: email);

    result.fold(
      (Failure failure) => emit(
        state.copyWith(
          status: AuthStatus.error,
          errorMessage: failure.message,
        ),
      ),
      (String otp) => emit(
        state.copyWith(
          status: AuthStatus.otpSent,
          activeMockOtp: otp,
          resetTargetEmail: email.trim().toLowerCase(),
          clearErrorMessage: true,
        ),
      ),
    );
  }

  /// Step 2 of password recovery: verifies the mock OTP and updates the password.
  Future<void> confirmOtpAndResetPassword({
    required String email,
    required String otpCode,
    required String newPassword,
  }) async {
    emit(
      state.copyWith(
        status: AuthStatus.loading,
        clearErrorMessage: true,
        clearInfoMessage: true,
      ),
    );

    final Either<Failure, void> result = await resetPasswordOtpUseCase
        .confirmOtpAndReset(
          email: email,
          otpCode: otpCode,
          newPassword: newPassword,
        );

    result.fold(
      (Failure failure) => emit(
        state.copyWith(
          status: AuthStatus.error,
          errorMessage: failure.message,
        ),
      ),
      (_) => emit(
        state.copyWith(
          status: AuthStatus.passwordResetSuccess,
          clearActiveMockOtp: true,
          clearResetTargetEmail: true,
          clearErrorMessage: true,
          infoMessage: 'Password updated successfully. Please sign in.',
        ),
      ),
    );
  }

  /// Switches the active session to the seeded demo account [targetUserId].
  ///
  /// Guards against concurrent switches and ignores redundant calls for the
  /// already-active account.
  Future<void> switchDemoAccount(String targetUserId) async {
    final String normalizedTarget = targetUserId.trim();
    if (_isSwitchInFlight ||
        state.isLoading ||
        normalizedTarget.isEmpty ||
        state.currentUser?.id == normalizedTarget) {
      return;
    }

    _isSwitchInFlight = true;
    final int generation = ++_sessionGeneration;

    try {
      emit(
        state.copyWith(
          status: AuthStatus.loading,
          clearErrorMessage: true,
          clearInfoMessage: true,
        ),
      );

      final Either<Failure, UserEntity> result =
          await getCurrentUserUseCase.switchDemoAccount(normalizedTarget);

      _isSwitchInFlight = false;
      if (generation != _sessionGeneration) {
        return;
      }

      result.fold(
        (Failure failure) => emit(
          state.copyWith(
            status: state.currentUser != null
                ? AuthStatus.authenticated
                : AuthStatus.error,
            errorMessage: failure.message,
          ),
        ),
        (UserEntity user) => emit(
          state.copyWith(
            status: AuthStatus.authenticated,
            currentUser: user,
            clearErrorMessage: true,
            infoMessage: 'Switched active demo account to ${user.fullName}',
          ),
        ),
      );
    } catch (error) {
      _isSwitchInFlight = false;
      if (generation != _sessionGeneration) {
        return;
      }
      emit(
        state.copyWith(
          status: state.currentUser != null
              ? AuthStatus.authenticated
              : AuthStatus.error,
          errorMessage: error.toString(),
        ),
      );
    } finally {
      _isSwitchInFlight = false;
    }
  }

  /// Synchronizes profile edits made in `ProfileCubit` into active auth state
  /// only if [updatedUser] matches the currently active account (or none is set).
  void updateCurrentUser(UserEntity updatedUser) {
    final UserEntity? current = state.currentUser;
    if (current != null && current.id != updatedUser.id) {
      return;
    }
    emit(
      state.copyWith(
        currentUser: updatedUser,
        clearErrorMessage: true,
      ),
    );
  }

  /// Signs out the active student and clears local session persistence.
  Future<void> logout() async {
    final int generation = ++_sessionGeneration;
    emit(
      state.copyWith(
        status: AuthStatus.loading,
        clearErrorMessage: true,
        clearInfoMessage: true,
      ),
    );

    final Either<Failure, void> result = await logoutUseCase();
    if (generation != _sessionGeneration) {
      return;
    }

    result.fold(
      (Failure failure) => emit(
        state.copyWith(
          status: AuthStatus.error,
          errorMessage: failure.message,
        ),
      ),
      (_) => emit(
        state.copyWith(
          status: AuthStatus.unauthenticated,
          clearCurrentUser: true,
          clearActiveMockOtp: true,
          clearResetTargetEmail: true,
          clearErrorMessage: true,
        ),
      ),
    );
  }

  Future<List<UserEntity>> _loadDemoAccountsOrKeepCurrent() async {
    if (state.demoAccounts.isNotEmpty) {
      return state.demoAccounts;
    }

    final Either<Failure, List<UserEntity>> accountsResult =
        await getCurrentUserUseCase.getDemoAccounts();
    return accountsResult.fold(
      (_) => state.demoAccounts,
      (List<UserEntity> accounts) => accounts,
    );
  }
}
