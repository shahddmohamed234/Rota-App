/*
 * ============================================================================
 * FILE: lib/features/profile/data/repositories/profile_repository_impl.dart
 * OWNER: Developer 3 (Local Persistence & On-Device ML/OCR Lead)
 * PHASE: Phase 2 — Local Data Layer, Cubits, Feature Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Concrete implementation of `ProfileRepository` delegating to
 * `ProfileLocalDataSource` and mapping exceptions into `Either<Failure, T>`.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/error/exceptions.dart`
 * - `lib/core/error/failures.dart`
 * - `lib/features/auth/domain/entities/user_entity.dart`
 * - `lib/features/profile/data/datasources/profile_local_datasource.dart`
 * - `lib/features/profile/domain/entities/local_notification_entity.dart`
 * - `lib/features/profile/domain/repositories/profile_repository.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 1 & Rule 5: Maps `AuthenticationException` to `Left(AuthFailure)` and
 *   strips `UserModel` to `UserEntity` via `toEntity()`.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class ProfileRepositoryImpl implements ProfileRepository`:
 *    - `final ProfileLocalDataSource localDataSource;`
 *    - `const ProfileRepositoryImpl({required this.localDataSource});`
 * 2. Implement all 7 methods of `ProfileRepository` catching `AuthenticationException`
 *    and `LocalCacheException`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `ProfileRepositoryImpl` fulfilling all 7 methods of `ProfileRepository`.
 * ============================================================================
 */
