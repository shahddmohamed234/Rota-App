/*
 * ============================================================================
 * FILE: lib/features/objections/presentation/widgets/objection_list_card.dart
 * OWNER: Developer 2 (UI/UX & Design Lead)
 * PHASE: Phase 2 — Local Data Layer, Cubits, Feature Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Renders a rounded summary card for an `ObjectionEntity` inside
 * `ObjectionsHubPage`, showing the course code, note title, `ObjectionStatusBadge`,
 * compact red-to-green snippet diff preview, submitter vs Note Owner badges,
 * and an `"Action Required (You are Note Owner)"` highlight when applicable.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/constants/app_colors.dart`
 * - `lib/core/constants/app_dimensions.dart`
 * - `lib/core/utils/date_time_helper.dart`
 * - `lib/features/objections/domain/entities/objection_entity.dart`
 * - `lib/features/objections/presentation/widgets/objection_status_badge.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 4 (Human-in-the-Loop OCR Objections & Note Owner Approval): Clearly
 *   distinguishes objections where the logged-in student is the **Note Owner**
 *   (and can Approve/Reject) vs objections where they are the **Submitter** or
 *   a general peer viewer.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class ObjectionListCard extends StatelessWidget`:
 *    - Properties:
 *      - `final ObjectionEntity objection;`
 *      - `final String currentUserId;`
 *      - `final VoidCallback onTap;`
 * 2. Layout:
 *    - Top Row: `objection.courseCode` Navy badge, `Expanded(child: Text(objection.noteTitle))`, and `ObjectionStatusBadge(status: objection.status)`.
 *    - Role Banner (if `objection.canBeReviewedBy(currentUserId)`): Turquoise highlight strip `"You are the Note Owner • Tap to Approve & Patch or Reject"`.
 *    - Inline Diff Box: Strikethrough red `objection.erroneousSnippet` -> Arrow -> Bold green `objection.proposedCorrection`.
 *    - Footer Row: `"Submitted by ${objection.submitterName}"`, `"Owner: ${objection.noteOwnerName}"`, and relative date (`DateTimeHelper.formatRelativeTime(objection.createdAt)`).
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `ObjectionListCard` with role highlight and compact diff preview.
 * ============================================================================
 */
