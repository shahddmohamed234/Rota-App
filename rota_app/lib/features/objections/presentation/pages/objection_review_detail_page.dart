/*
 * ============================================================================
 * FILE: lib/features/objections/presentation/pages/objection_review_detail_page.dart
 * OWNER: Developer 6 (Feature Screens & QA Lead)
 * PHASE: Phase 3 — Screens & App Wiring
 * ============================================================================
 *
 * PURPOSE:
 * Detailed inspection and Note Owner decision screen for a single
 * `ObjectionEntity` (`objectionId`), combining `ObjectionStatusBadge`,
 * `TextDiffPreviewBox`, a link to open the target lecture note, and
 * `OwnerApprovalActionBar` to enforce **Business Rule 4**.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/constants/app_colors.dart`
 * - `lib/core/constants/app_dimensions.dart`
 * - `lib/core/router/route_names.dart`
 * - `lib/core/utils/date_time_helper.dart`
 * - `lib/core/widgets/rota_wave_header.dart`
 * - `lib/core/widgets/state_views/error_state_view.dart`
 * - `lib/core/widgets/state_views/loading_state_view.dart`
 * - `lib/features/auth/presentation/cubit/auth_cubit.dart`
 * - `lib/features/objections/presentation/cubit/objections_cubit.dart`
 * - `lib/features/objections/presentation/cubit/objections_state.dart`
 * - `lib/features/objections/presentation/widgets/objection_status_badge.dart`
 * - `lib/features/objections/presentation/widgets/owner_approval_action_bar.dart`
 * - `lib/features/objections/presentation/widgets/text_diff_previes_box.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 4 (Human-in-the-Loop OCR Objections & Note Owner Approval):
 *   - Checks `currentUser.id` from `AuthCubit`.
 *   - Only when `objection.canBeReviewedBy(currentUser.id)` is `true` (`noteOwnerId == currentUser.id && submitterId != currentUser.id && status == ObjectionStatus.inReview`) does `OwnerApprovalActionBar` allow tapping **"Approve & Patch OCR"** or **"Reject"**.
 *   - When the Note Owner taps **"Approve & Patch OCR"**, `ObjectionsCubit.reviewObjectionAsOwner(..., approve: true)` automatically patches `targetNote.ocrText` in Hive, transitions the badge to `Resolved (Patched)`, and displays the updated note OCR text immediately.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class ObjectionReviewDetailPage extends StatefulWidget`:
 *    - Property: `final String objectionId;`
 *    - In `initState()`, calls `context.read<ObjectionsCubit>().loadObjectionDetail(widget.objectionId)`.
 * 2. UI Sections inside `BlocConsumer<ObjectionsCubit, ObjectionsState>`:
 *    - Listener: on `ObjectionsCubitStatus.reviewSuccess`, shows a green confirmation `SnackBar` (`"Objection updated and OCR text patched in Hive!"`).
 *    - Builder:
 *      - `RotaWaveHeader(title: 'Objection Review Detail', subtitle: '${objection.courseCode} • ${objection.noteTitle}', showBackButton: true)`
 *      - Metadata Card: `ObjectionStatusBadge`, Submitter (`objection.submitterName`, `objection.submitterEmail`), Note Owner (`objection.noteOwnerName`), Submitted timestamp, and Submitter's explanation (`objection.explanation`).
 *      - `TextDiffPreviewBox(fullNoteOcrText: targetNote.ocrText, erroneousSnippet: objection.erroneousSnippet, proposedCorrection: objection.proposedCorrection, isAlreadyPatched: objection.status == ObjectionStatus.resolved)`
 *      - `"Open Full Lecture Note in Split-View Reader"` action tile navigating to `/courses/note/${objection.noteId}`.
 *      - `OwnerApprovalActionBar` wired to `cubit.reviewObjectionAsOwner(objectionId: objection.id, actingUserId: currentUser.id, approve: true / false, ownerReviewComment: comment)` and `onGoToProfileSwitcher: () => context.go(RouteNames.profilePath)`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `ObjectionReviewDetailPage` composing metadata card, `TextDiffPreviewBox`, and `OwnerApprovalActionBar`.
 * - [ ] Verify live UI refresh when Note Owner approves and patches `targetNote.ocrText`.
 * ============================================================================
 */
