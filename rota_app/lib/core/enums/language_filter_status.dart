/*
 * ============================================================================
 * FILE: lib/core/enums/language_filter_status.dart
 * OWNER: Developer 1 (Team Lead & Core Architecture)
 * PHASE: Phase 0 — Foundation
 * ============================================================================
 *
 * PURPOSE:
 * Represents the deterministic verdict of the On-Device Google ML Kit Language
 * Identification gate during the lecture note upload pipeline.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - None (Pure Dart enum)
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 3 (On-Device English Language Filter Gate): Categorizes extracted OCR
 *   text into `validEnglish` (allowed to proceed to Split-View review and
 *   publishing) vs `invalidNonEnglish` or `insufficientText` (strictly blocked
 *   on the "Not Valid" screen).
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Define `enum LanguageFilterStatus`:
 *    - `pending` — Initial state before ML Kit Language ID has evaluated the OCR output.
 *    - `validEnglish` — Detected language code is `'en'` with confidence >= `0.65`
 *      and text length >= 20 characters.
 *    - `invalidNonEnglish` — Detected language is not English (e.g., `'tr'`, `'de'`,
 *      `'es'`, `'und'`). Note must be blocked.
 *    - `insufficientText` — OCR extracted fewer than 20 characters or blank/unreadable
 *      page. Note must be blocked.
 * 2. Add helper getters on the enum:
 *    - `bool get isAllowedToPublish => this == LanguageFilterStatus.validEnglish;`
 *    - `bool get isBlocked => this == LanguageFilterStatus.invalidNonEnglish || this == LanguageFilterStatus.insufficientText;`
 *    - `String get key => name;`
 *    - `static LanguageFilterStatus fromKey(String key)` defaulting to `LanguageFilterStatus.pending`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Define `LanguageFilterStatus` enum values (`pending`, `validEnglish`, `invalidNonEnglish`, `insufficientText`).
 * - [ ] Add `isAllowedToPublish`, `isBlocked`, and serialization helpers.
 * ============================================================================
 */
