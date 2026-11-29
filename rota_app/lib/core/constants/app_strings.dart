/*
 * ============================================================================
 * FILE: lib/core/constants/app_strings.dart
 * OWNER: Developer 2 (UI/UX & Design Lead)
 * PHASE: Phase 0 — Foundation
 * ============================================================================
 *
 * PURPOSE:
 * Centralizes all user-facing English UI copy, labels, button titles, validation
 * error messages, onboarding copy, bottom navigation tab labels, and business
 * rule explanation banners across ROTA.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - None (Pure Dart constants)
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 1 (.edu Domain Gate & No Guest Access): Explicit error strings for
 *   non-.edu emails ("Only university .edu or .edu.tr email addresses are allowed")
 *   and guest access prohibition. No social login strings.
 * - Rule 2 (Dual File Format & 20 MB Cap): Clear upload dropzone instructions
 *   ("Supported formats: JPG, PNG, PDF • Max size: 20 MB") and file size violation
 *   messages.
 * - Rule 3 (On-Device English Language Filter Gate): Exact UI copy for the
 *   "English Valid" badge and the "Not Valid — Non-English Note Detected"
 *   blocking screen with "Upload Another Note" CTA.
 * - Rule 4 (Human-in-the-Loop OCR Objections & Note Owner Approval): Copy for
 *   "In Review", "Resolved", "Rejected" badges, Note Owner approval controls,
 *   read-only viewer notice ("Only the note owner can approve or reject this
 *   objection"), and Demo Account Switcher labels.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `abstract final class AppStrings` with private constructor `AppStrings._()`.
 * 2. Navigation Bar Tab Labels (Strict 5-Tab Layout):
 *    - `static const String navHome = 'Home';`
 *    - `static const String navCourses = 'Courses';`
 *    - `static const String navUpload = 'Upload';`
 *    - `static const String navObjections = 'Objections';`
 *    - `static const String navProfile = 'Profile';`
 * 3. Auth & Validation Copy (Rule 1):
 *    - `static const String loginTitle = 'Welcome Back to ROTA';`
 *    - `static const String signupTitle = 'Create Student Account';`
 *    - `static const String eduEmailHint = 'student@university.edu.tr';`
 *    - `static const String errInvalidEduEmail = 'Access restricted to valid .edu or .edu.tr university emails.';`
 *    - `static const String errPasswordTooShort = 'Password must be at least 8 characters long.';`
 *    - `static const String mockOtpBanner = 'Local Offline Demo: Enter 6-digit code 123456 to reset password.';`
 * 4. Note Upload & Language Filter Copy (Rules 2 & 3):
 *    - `static const String uploadHeader = 'Upload Lecture Note';`
 *    - `static const String dropzoneSubtitle = 'Handwritten Images (.jpg, .png) or .pdf up to 20 MB';`
 *    - `static const String errFileSizeExceeded = 'File exceeds the 20 MB maximum limit. Please select a smaller file.';`
 *    - `static const String errUnsupportedFormat = 'Unsupported file format. Only JPG, JPEG, PNG, and PDF are allowed.';`
 *    - `static const String languageValidTitle = 'English Language Verified';`
 *    - `static const String languageInvalidTitle = 'Not Valid — English Notes Only';`
 *    - `static const String languageInvalidMessage = 'On-device ML Kit detected non-English text. ROTA strictly requires English lecture notes. Please upload another note.';`
 *    - `static const String btnUploadAnotherNote = 'Upload Another Note';`
 *    - `static const String btnProceedToSplitReview = 'Review OCR in Split-View';`
 * 5. Objections & Demo Switcher Copy (Rule 4):
 *    - `static const String objectionStatusInReview = 'In Review';`
 *    - `static const String objectionStatusResolved = 'Resolved';`
 *    - `static const String objectionStatusRejected = 'Rejected';`
 *    - `static const String ownerOnlyApprovalNotice = 'Only the Note Owner can approve or reject this OCR objection.';`
 *    - `static const String demoSwitcherTitle = 'Demo Account Switcher (Live Evaluation)';`
 *    - `static const String demoSwitcherSubtitle = 'Switch between Student A (Note Owner) and Student B (Reviewer) to test objection approval and automatic OCR patching.';`
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Define `AppStrings` with categorized static constants for all 5 features and shared views.
 * - [ ] Ensure zero references to Karma points, cloud sync, or Google/Apple login.
 * ============================================================================
 */

abstract final class AppStrings {
  AppStrings._();

  static const String navHome = 'Home';
  static const String navCourses = 'Courses';
  static const String navUpload = 'Upload';
  static const String navObjections = 'Objections';
  static const String navProfile = 'Profile';

  static const String loginTitle = 'Welcome Back to ROTA';
  static const String signupTitle = 'Create Student Account';
  static const String eduEmailHint = 'student@university.edu.tr';
  static const String errInvalidEduEmail =
      'Access restricted to valid .edu or .edu.tr university emails.';
  static const String errPasswordTooShort =
      'Password must be at least 8 characters long.';
  static const String mockOtpBanner =
      'Local Offline Demo: Enter 6-digit code 123456 to reset password.';

  static const String uploadHeader = 'Upload Lecture Note';
  static const String dropzoneSubtitle =
      'Handwritten Images (.jpg, .png) or .pdf up to 20 MB';
  static const String errFileSizeExceeded =
      'File exceeds the 20 MB maximum limit. Please select a smaller file.';
  static const String errUnsupportedFormat =
      'Unsupported file format. Only JPG, JPEG, PNG, and PDF are allowed.';
  static const String languageValidTitle = 'English Language Verified';
  static const String languageInvalidTitle = 'Not Valid — English Notes Only';
  static const String languageInvalidMessage =
      'On-device ML Kit detected non-English text. ROTA strictly requires English lecture notes. Please upload another note.';
  static const String btnUploadAnotherNote = 'Upload Another Note';
  static const String btnProceedToSplitReview = 'Review OCR in Split-View';

  static const String objectionStatusInReview = 'In Review';
  static const String objectionStatusResolved = 'Resolved';
  static const String objectionStatusRejected = 'Rejected';
  static const String ownerOnlyApprovalNotice =
      'Only the Note Owner can approve or reject this OCR objection.';
  static const String demoSwitcherTitle =
      'Demo Account Switcher (Live Evaluation)';
  static const String demoSwitcherSubtitle =
      'Switch between Student A (Note Owner) and Student B (Reviewer) to test objection approval and automatic OCR patching.';
}
