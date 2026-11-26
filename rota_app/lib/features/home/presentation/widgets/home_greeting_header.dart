/*
 * ============================================================================
 * FILE: lib/features/home/presentation/widgets/home_greeting_header.dart
 * OWNER: Developer 2 (UI/UX & Design Lead)
 * PHASE: Phase 2 — Local Data Layer, Cubits, Feature Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Renders the top Dark Navy Blue & Turquoise hero greeting header on
 * `HomeDashboardPage`, displaying the time-of-day greeting, student's full name,
 * verified `.edu` university badge, pending owner objection alert pill, and
 * embedded full-text OCR search bar trigger.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/constants/app_colors.dart`
 * - `lib/core/constants/app_dimensions.dart`
 * - `lib/core/utils/date_time_helper.dart`
 * - `lib/features/auth/domain/entities/user_entity.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 1 (.edu Domain Gate): Displays the student's verified `.edu` /
 *   `.edu.tr` campus badge.
 * - Rule 4 (Note Owner Objection Alert): Shows an interactive badge if the
 *   current user has pending `In Review` OCR objections on their uploaded notes.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class HomeGreetingHeader extends StatelessWidget`:
 *    - Properties:
 *      - `final UserEntity user;`
 *      - `final int pendingOwnerObjectionsCount;`
 *      - `final VoidCallback onSearchBarTap;`
 *      - `final ValueChanged<String>? onSearchSubmitted;`
 *      - `final VoidCallback onPendingObjectionsTap;`
 * 2. Layout:
 *    - Curved Dark Navy Blue wave container with:
 *      - Greeting line (`"${DateTimeHelper.getTimeOfDayGreeting()}, ${user.fullName}"`).
 *      - Subtitle pill (`"${user.department} • ${user.email}"`).
 *      - If `pendingOwnerObjectionsCount > 0`, an amber/turquoise alert chip:
 *        `"$pendingOwnerObjectionsCount OCR Objection(s) Awaiting Your Owner Approval"`.
 *      - Full-width white search bar (`"Search notes, courses, or inside OCR text..."`)
 *        that opens `GlobalSearchResultsPage`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `HomeGreetingHeader` with student identity, owner objection alert, and OCR search bar.
 * ============================================================================
 */
