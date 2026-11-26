/*
 * ============================================================================
 * FILE: lib/core/utils/text_patch_helper.dart
 * OWNER: Developer 1 (Team Lead & Core Architecture) & Developer 5 (State & Business Logic Lead)
 * PHASE: Phase 1 — Core Services, DTOs, Utils, Shared Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Pure deterministic string-patching utility that replaces an erroneous OCR
 * text snippet inside a published note's `ocrText` with the approved correction
 * when the Note Owner approves (`Resolved`) an objection, and computes diff
 * segments for the UI diff preview box.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/error/exceptions.dart` (`TextPatchException`)
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 4 (Human-in-the-Loop OCR Objections & Note Owner Approval):
 *   When the Note Owner approves an objection, the note's searchable OCR text
 *   must be automatically patched by replacing `erroneousSnippet` with
 *   `proposedCorrection` and persisted back to Hive so subsequent full-text
 *   searches match the corrected text.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `abstract final class TextPatchHelper` with private constructor `TextPatchHelper._()`.
 * 2. Implement primary patching algorithm:
 *    `static String applyApprovedPatch({required String originalOcrText, required String erroneousSnippet, required String proposedCorrection})`:
 *    - Validate that `originalOcrText.trim().isNotEmpty`, `erroneousSnippet.trim().isNotEmpty`, and `proposedCorrection.trim().isNotEmpty`; otherwise throw `TextPatchException('Invalid patch parameters.')`.
 *    - Exact match pass: If `originalOcrText.contains(erroneousSnippet)`, replace the first occurrence using `originalOcrText.replaceFirst(erroneousSnippet, proposedCorrection)` and return the patched text.
 *    - Case-insensitive / whitespace-normalized fallback pass: Build a `RegExp` escaping special characters in `erroneousSnippet.trim()` with flexible whitespace (`\s+`) and case-insensitivity (`caseSensitive: false`). If a match is found, replace the matched range with `proposedCorrection.trim()`.
 *    - If still not found, throw `TextPatchException('Target snippet "$erroneousSnippet" was not found in the note OCR text.')`.
 * 3. Implement verification helper:
 *    `static bool canPatch({required String originalOcrText, required String erroneousSnippet})` -> returns `true` if `erroneousSnippet.trim().isNotEmpty` and either exact or normalized match exists in `originalOcrText`.
 * 4. Implement surrounding context extractor for `TextDiffPreviewBox`:
 *    `static ({String prefix, String matchedErroneous, String proposedCorrection, String suffix}) buildDiffPreview({required String fullOcrText, required String erroneousSnippet, required String proposedCorrection, int contextChars = 40})` so the UI can show surrounding context around the red/green diff.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `applyApprovedPatch` with exact and normalized whitespace fallback matching.
 * - [ ] Implement `canPatch` validation helper used during objection submission.
 * - [ ] Implement `buildDiffPreview` record helper for `TextDiffPreviewBox`.
 * ============================================================================
 */
