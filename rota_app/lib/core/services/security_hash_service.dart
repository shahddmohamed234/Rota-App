/*
 * ============================================================================
 * FILE: lib/core/services/security_hash_service.dart
 * OWNER: Developer 3 (Local Persistence & On-Device ML/OCR Lead)
 * PHASE: Phase 1 — Core Services, DTOs, Utils, Shared Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Provides deterministic SHA-256 password hashing (`crypto` package) and
 * 6-digit Mock OTP generation/verification for local offline student
 * authentication and password recovery.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/config/app_config.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 1 (.edu Domain Gate & Local SHA-256 Hashing): Plaintext passwords must
 *   NEVER be persisted in Hive or SharedPreferences. All student passwords are
 *   salted/hashed with SHA-256 prior to storage and compared by hash during
 *   login and password change. Password reset uses a local Mock 6-digit OTP.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class SecurityHashService`:
 *    - Static salt constant: `static const String _rotaLocalSalt = 'ROTA_2026_OFFLINE_SALT_v1';`
 *    - Method `String hashPassword({required String email, required String plainPassword})`:
 *      - Normalizes `email.trim().toLowerCase()`.
 *      - Combines `'$_rotaLocalSalt::$normalizedEmail::$plainPassword'`.
 *      - Computes SHA-256 digest bytes (via `crypto` `sha256.convert(utf8.encode(payload)).toString()`).
 *      - Returns lowercase 64-character hexadecimal SHA-256 digest string.
 *    - Method `bool verifyPassword({required String email, required String plainPassword, required String storedHash})`:
 *      - Computes `hashPassword(email: email, plainPassword: plainPassword)` and performs constant-time string comparison against `storedHash`.
 *    - Method `String generateMockSixDigitOtp()`:
 *      - Returns `AppConfig.defaultMockOtpCode` (`"123456"`) so offline evaluators and automated tests have a deterministic 6-digit code displayed in the UI banner.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `hashPassword` using SHA-256 digest over salted email + password.
 * - [ ] Implement `verifyPassword` comparing computed hash with stored Hive hash.
 * - [ ] Implement `generateMockSixDigitOtp` returning the 6-digit mock OTP code.
 * ============================================================================
 */
