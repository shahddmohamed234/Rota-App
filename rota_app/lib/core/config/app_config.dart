/*
 * ============================================================================
 * FILE: lib/core/config/app_config.dart
 * OWNER: Developer 1 (Team Lead & Core Architecture)
 * PHASE: Phase 0 — Foundation
 * ============================================================================
 *
 * PURPOSE:
 * Centralizes immutable application-level configuration constants, file size
 * boundaries, OTP mock settings, supported file extensions, and ML Kit
 * confidence thresholds for the offline-first ROTA Student Notes System.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - None (Pure Dart foundation file, zero external dependencies)
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 1 (.edu Domain Gate & Mock OTP): Defines allowed educational domain
 *   suffixes (`.edu`, `.edu.tr`), mock 6-digit OTP length (`6`), and mock OTP
 *   code (`"123456"`) for local password recovery.
 * - Rule 2 (Dual File Format & 20 MB Cap): Enforces the strict 20 MB maximum
 *   upload size (`20 * 1024 * 1024 = 20971520` bytes) and allowed image/PDF
 *   extensions (`jpg`, `jpeg`, `png`, `pdf`).
 * - Rule 3 (On-Device English Language Filter Gate): Defines the required ISO
 *   639-1 language code (`"en"`), minimum language identification confidence
 *   threshold (`0.65`), and minimum character length (`20`) for valid OCR notes.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `abstract final class AppConfig` with a private constructor
 *    `AppConfig._()` so it cannot be instantiated.
 * 2. Define application metadata constants:
 *    - `static const String appName = 'ROTA';`
 *    - `static const String appFullTitle = 'ROTA — Student Notes System';`
 *    - `static const String appVersion = '1.0.0';`
 *    - `static const String deliveryTarget = 'December 21, 2026';`
 * 3. Define Rule 1 (Auth & .edu validation) constants:
 *    - `static const List<String> allowedEmailDomains = ['.edu', '.edu.tr'];`
 *    - `static const int minPasswordLength = 8;`
 *    - `static const int mockOtpLength = 6;`
 *    - `static const String defaultMockOtpCode = '123456';`
 * 4. Define Rule 2 (File upload & PDF rendering) constants:
 *    - `static const int maxUploadFileSizeBytes = 20 * 1024 * 1024;` (20,971,520 bytes)
 *    - `static const double maxUploadFileSizeMB = 20.0;`
 *    - `static const List<String> allowedImageExtensions = ['jpg', 'jpeg', 'png'];`
 *    - `static const List<String> allowedPdfExtensions = ['pdf'];`
 *    - `static const List<String> allAllowedExtensions = ['jpg', 'jpeg', 'png', 'pdf'];`
 *    - `static const int maxPdfPagesToProcess = 30;`
 *    - `static const double pdfRenderScale = 2.0;` (High-DPI rendering for OCR accuracy)
 * 5. Define Rule 3 (ML Kit Language ID) constants:
 *    - `static const String requiredLanguageCode = 'en';`
 *    - `static const double minEnglishConfidence = 0.65;`
 *    - `static const int minOcrTextCharacters = 20;`
 * 6. Define Rule 4 (Demo Account Switcher) constants:
 *    - `static const String demoStudentAId = 'user_student_a';`
 *    - `static const String demoStudentBId = 'user_student_b';`
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Define `AppConfig` abstract final class with private constructor.
 * - [ ] Declare all compile-time `static const` fields for Rules 1, 2, 3, and 4.
 * - [ ] Add helper method `static bool isBytesWithinLimit(int bytes) => bytes > 0 && bytes <= maxUploadFileSizeBytes;`.
 * ============================================================================
 */
