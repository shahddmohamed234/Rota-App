/*
 * ============================================================================
 * FILE: lib/core/utils/date_time_helper.dart
 * OWNER: Developer 1 (Team Lead & Core Architecture)
 * PHASE: Phase 1 — Core Services, DTOs, Utils, Shared Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Provides pure Dart date/time formatting and relative timestamp utilities for
 * displaying lecture note upload dates, discussion timestamps, objection review
 * timestamps, and time-of-day greetings on the Home Dashboard.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - None (Pure Dart utility)
 *
 * BUSINESS RULES ENFORCED:
 * - Supports human-readable offline timestamp rendering across `Home`, `Courses`,
 *   `Objections`, and `Profile` notifications.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `abstract final class DateTimeHelper` with private constructor `DateTimeHelper._()`.
 * 2. Implement formatting methods:
 *    - `static String formatShortDate(DateTime date)` -> returns `"Nov 26, 2026"` or `"DD/MM/YYYY"`.
 *    - `static String formatDateWithTime(DateTime date)` -> returns `"Nov 26, 2026 • 14:30"`.
 *    - `static String formatRelativeTime(DateTime date, {DateTime? now})`:
 *      - `< 1 minute`: `"Just now"`
 *      - `< 60 minutes`: `"${diff.inMinutes}m ago"`
 *      - `< 24 hours`: `"${diff.inHours}h ago"`
 *      - `< 7 days`: `"${diff.inDays}d ago"`
 *      - Otherwise falls back to `formatShortDate(date)`.
 *    - `static String getTimeOfDayGreeting({DateTime? now})`:
 *      - Hours 5..11 -> `"Good Morning"`
 *      - Hours 12..17 -> `"Good Afternoon"`
 *      - Hours 18..21 -> `"Good Evening"`
 *      - Otherwise -> `"Happy Studying"`
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `formatShortDate`, `formatDateWithTime`, `formatRelativeTime`, and `getTimeOfDayGreeting`.
 * - [ ] Support optional `now` parameter for deterministic unit testing.
 * ============================================================================
 */
