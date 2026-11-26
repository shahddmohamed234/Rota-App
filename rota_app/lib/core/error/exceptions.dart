/*
 * ============================================================================
 * FILE: lib/core/error/exceptions.dart
 * OWNER: Developer 1 (Team Lead & Core Architecture)
 * PHASE: Phase 0 — Foundation
 * ============================================================================
 *
 * PURPOSE:
 * Defines strongly-typed Data-layer exceptions thrown by local Hive datasources,
 * SharedPreferences services, FilePicker validation, PDF rendering (`pdfx`),
 * Google ML Kit OCR, Language Identification, and Business Rule authorization
 * checks before they are caught and mapped to `Failure` objects in Repositories.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - None (Pure Dart exceptions implementing `Exception`)
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 1: `UnauthorizedEduDomainException`, `AuthenticationException`, `InvalidOtpException`.
 * - Rule 2: `FileSizeLimitExceededException` (> 20 MB), `UnsupportedFileFormatException`, `PdfRenderException`.
 * - Rule 3: `NonEnglishNoteException` (Language ID != 'en').
 * - Rule 4: `UnauthorizedObjectionApprovalException` (non-owner or self-approval attempt), `TextPatchException`.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create base `class RotaAppException implements Exception` with:
 *    - `final String message;`
 *    - `final String? code;`
 *    - `const RotaAppException(this.message, {this.code});`
 * 2. Define specific exception subclasses extending `RotaAppException`:
 *    - `class LocalCacheException extends RotaAppException` (Hive read/write or SharedPreferences error)
 *    - `class AuthenticationException extends RotaAppException` (Invalid credentials, user not found, duplicate email)
 *    - `class UnauthorizedEduDomainException extends RotaAppException` (Email does not end with `.edu` or `.edu.tr`)
 *    - `class InvalidOtpException extends RotaAppException` (6-digit mock OTP mismatch)
 *    - `class FileSizeLimitExceededException extends RotaAppException` (Selected file > 20,971,520 bytes; holds `final int actualBytes;`)
 *    - `class UnsupportedFileFormatException extends RotaAppException` (Extension not in `jpg, jpeg, png, pdf`; holds `final String extension;`)
 *    - `class PdfRenderException extends RotaAppException` (`pdfx` failed to open or rasterize PDF pages)
 *    - `class OcrProcessingException extends RotaAppException` (`google_mlkit_text_recognition` failure or empty text)
 *    - `class NonEnglishNoteException extends RotaAppException` (Rule 3: holds `final String detectedLanguageCode;` and `final double confidence;`)
 *    - `class UnauthorizedObjectionApprovalException extends RotaAppException` (Rule 4: user is not `note.ownerId` or attempted to approve own objection)
 *    - `class TextPatchException extends RotaAppException` (Rule 4: target erroneous snippet not found or already patched)
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `RotaAppException` base class and `toString()`.
 * - [ ] Implement all 11 typed exception subclasses with descriptive fields.
 * ============================================================================
 */
