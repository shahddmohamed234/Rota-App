/*
 * ============================================================================
 * FILE: lib/core/utils/validators.dart
 * OWNER: Developer 6 (Feature Screens & QA Lead)
 * PHASE: Phase 1 — Core Services, DTOs, Utils, Shared Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Provides pure, unit-testable form and business-rule validators for `.edu` /
 * `.edu.tr` email verification, password strength, 6-digit mock OTP input,
 * file size (20 MB cap), file extension whitelist, and OCR objection snippets.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/config/app_config.dart`
 * - `lib/core/constants/app_strings.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 1 (.edu Domain Gate): `validateEduEmail` and `isValidEduEmail` strictly
 *   reject non-educational domains (e.g., `@gmail.com`, `@outlook.com`,
 *   `@yahoo.com`, fake lookalikes like `user@edu.com` or `user@.edu`) and only
 *   accept standard university domains ending with `.edu` or `.edu.tr`.
 * - Rule 2 (Dual File Format & 20 MB Cap): `validateFileSize` and
 *   `validateFileExtension` enforce `<= 20 * 1024 * 1024` bytes and
 *   `['jpg', 'jpeg', 'png', 'pdf']`.
 * - Rule 4 (Human-in-the-Loop OCR Objections): `validateObjectionFields` ensures
 *   `erroneousSnippet` is non-empty, present in the note's OCR text, and
 *   differs from `proposedCorrection`.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `abstract final class Validators` with private constructor `Validators._()`.
 * 2. Implement Rule 1 Email & Auth Validators:
 *    - `static final RegExp _eduEmailRegex = RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.edu(\.tr)?$', caseSensitive: false);`
 *    - `static bool isValidEduEmail(String? email)`:
 *      - Returns `false` if `email == null || email.trim().isEmpty`.
 *      - Trims and checks `_eduEmailRegex.hasMatch(trimmed)` and ensures no
 *        consecutive dots (`..`) or leading/trailing hyphens in domain segments.
 *    - `static String? validateEduEmail(String? value)`:
 *      - Returns `'Email is required.'` if null/empty.
 *      - Returns `AppStrings.errInvalidEduEmail` if `!isValidEduEmail(value)`.
 *      - Returns `null` when valid.
 *    - `static String? validatePassword(String? value)`:
 *      - Requires minimum `AppConfig.minPasswordLength` (8) characters.
 *    - `static String? validateConfirmPassword(String? value, String originalPassword)`
 *    - `static String? validateStudentName(String? value)` (non-empty, >= 2 chars).
 *    - `static String? validateOtpCode(String? value)` (exact 6 digits `^\d{6}$`).
 * 3. Implement Rule 2 File Upload Validators:
 *    - `static bool isFileSizeValid(int sizeInBytes) => sizeInBytes > 0 && sizeInBytes <= AppConfig.maxUploadFileSizeBytes;`
 *    - `static bool isFileExtensionValid(String fileNameOrExt)`: extracts lowercase
 *      extension without dot and checks `AppConfig.allAllowedExtensions.contains(ext)`.
 * 4. Implement Rule 4 Objection Validators:
 *    - `static String? validateErroneousSnippet(String? snippet, {required String fullNoteOcrText})`
 *    - `static String? validateProposedCorrection(String? correction, {required String erroneousSnippet})`
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `isValidEduEmail` and `validateEduEmail` with strict `.edu` / `.edu.tr` regex.
 * - [ ] Implement password, confirm password, name, and 6-digit OTP validators.
 * - [ ] Implement `isFileSizeValid`, `isFileExtensionValid`, and objection snippet validators.
 * ============================================================================
 */
