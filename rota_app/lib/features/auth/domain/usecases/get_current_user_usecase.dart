/*
 * ============================================================================
 * FILE: lib/features/auth/domain/usecases/get_current_user_usecase.dart
 * OWNER: Developer 5 (State & Business Logic Lead)
 * PHASE: Phase 1 — Core Services, DTOs, Utils, Shared Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Retrieves the currently authenticated student (`UserEntity?`) from local
 * storage on app startup or session refresh, and lists available demo accounts
 * for the Profile Demo Account Switcher.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/error/failures.dart`
 * - `lib/features/auth/domain/entities/user_entity.dart`
 * - `lib/features/auth/domain/repositories/auth_repository.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 1 (No Guest Access): Enables `SplashPage`, `AuthCubit`, and `AuthGuard`
 *   to verify whether an active `.edu` student session exists.
 * - Rule 4 (Demo Account Switcher): Exposes `switchDemoAccount` and
 *   `getDemoAccounts` through the Domain layer.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class GetCurrentUserUseCase`:
 *    - `final AuthRepository repository;`
 *    - `const GetCurrentUserUseCase(this.repository);`
 *    - `Future<Either<Failure, UserEntity?>> call() => repository.getCurrentUser();`
 *    - `Future<Either<Failure, UserEntity>> switchDemoAccount(String targetUserId) => repository.switchDemoAccount(targetUserId: targetUserId);`
 *    - `Future<Either<Failure, List<UserEntity>>> getDemoAccounts() => repository.getAvailableDemoAccounts();`
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `GetCurrentUserUseCase` with `call()`, `switchDemoAccount()`, and `getDemoAccounts()`.
 * ============================================================================
 */
