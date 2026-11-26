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
 * - [ ] Implement `AuthCubit` with `checkSession`, `login`, `register`, `requestPasswordResetOtp`, `confirmOtpAndResetPassword`, `switchDemoAccount`, `updateCurrentUser`, and `logout`.
 * ============================================================================
 */
