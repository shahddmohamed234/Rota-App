/*
 * ============================================================================
 * FILE: lib/features/auth/domain/usecases/logout_usecase.dart
 * OWNER: Developer 5 (State & Business Logic Lead)
 * PHASE: Phase 1 — Core Services, DTOs, Utils, Shared Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Clears the active student session from local storage and triggers `AuthGuard`
 * to redirect back to `LoginPage`.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/error/failures.dart`
 * - `lib/features/auth/domain/repositories/auth_repository.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 1 (No Guest Access): Once logged out, the user can no longer access
 *   any protected route until re-authenticated with a `.edu` account.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class LogoutUseCase`:
 *    - `final AuthRepository repository;`
 *    - `const LogoutUseCase(this.repository);`
 *    - `Future<Either<Failure, void>> call() => repository.logout();`
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [x] Implement `LogoutUseCase` calling `repository.logout()`.
 * ============================================================================
 */

import '../../../../core/error/failures.dart';
import '../repositories/auth_repository.dart';

/// Signs out the current student and clears local session persistence.
class LogoutUseCase {
  final AuthRepository repository;

  /// Creates a [LogoutUseCase] backed by [repository].
  const LogoutUseCase(this.repository);

  /// Clears the active student session via [AuthRepository.logout].
  Future<Either<Failure, void>> call() {
    return repository.logout();
  }
}
