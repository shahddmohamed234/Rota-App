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
 * - [x] Implement `GetCurrentUserUseCase` with `call()`, `switchDemoAccount()`, and `getDemoAccounts()`.
 * ============================================================================
 */

import '../../../../core/error/failures.dart';
import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

/// Retrieves the active authenticated student and handles Demo Account switching.
class GetCurrentUserUseCase {
  final AuthRepository repository;

  /// Creates a [GetCurrentUserUseCase] backed by [repository].
  const GetCurrentUserUseCase(this.repository);

  /// Returns the currently authenticated [UserEntity], or `null` if signed out.
  Future<Either<Failure, UserEntity?>> call() {
    return repository.getCurrentUser();
  }

  /// Switches the active demo session to [targetUserId].
  Future<Either<Failure, UserEntity>> switchDemoAccount(String targetUserId) {
    return repository.switchDemoAccount(targetUserId: targetUserId);
  }

  /// Returns available demo accounts for Rule 4 evaluation switching.
  Future<Either<Failure, List<UserEntity>>> getDemoAccounts() {
    return repository.getAvailableDemoAccounts();
  }
}
