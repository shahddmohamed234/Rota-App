/*
 * ============================================================================
 * FILE: lib/core/enums/objection_status.dart
 * OWNER: Developer 1 (Team Lead & Core Architecture)
 * PHASE: Phase 0 — Foundation
 * ============================================================================
 *
 * PURPOSE:
 * Models the lifecycle state of a Human-in-the-Loop OCR Objection submitted
 * against an erroneous text snippet in a published lecture note.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - None (Pure Dart enum)
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 4 (Human-in-the-Loop OCR Objections & Note Owner Approval):
 *   Every newly submitted objection starts as `inReview`. Only the Note Owner
 *   can transition an `inReview` objection to `resolved` (Approved — triggers
 *   automatic OCR text patching in Hive) or `rejected` (Rejected — leaves OCR
 *   text unchanged).
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Define `enum ObjectionStatus`:
 *    - `inReview` — Display label: `'In Review'`. Newly submitted objection awaiting
 *      Note Owner decision.
 *    - `resolved` — Display label: `'Resolved'`. Approved by Note Owner; the note's
 *      searchable OCR text has been patched in Hive.
 *    - `rejected` — Display label: `'Rejected'`. Rejected by Note Owner; original
 *      OCR text remains intact.
 * 2. Add helper getters and serialization converters:
 *    - `final String displayLabel;`
 *    - `bool get isPendingOwnerAction => this == ObjectionStatus.inReview;`
 *    - `bool get isFinalized => this == ObjectionStatus.resolved || this == ObjectionStatus.rejected;`
 *    - `String get key => name;`
 *    - `static ObjectionStatus fromKey(String key)` defaulting to `ObjectionStatus.inReview`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Define `ObjectionStatus` enum with `inReview`, `resolved`, and `rejected`.
 * - [ ] Add `displayLabel`, `isPendingOwnerAction`, `isFinalized`, and `fromKey` helper.
 * ============================================================================
 */
