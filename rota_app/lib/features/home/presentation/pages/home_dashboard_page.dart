/*
 * ============================================================================
 * FILE: lib/features/home/presentation/pages/home_dashboard_page.dart
 * OWNER: Developer 6 (Feature Screens & QA Lead)
 * PHASE: Phase 3 — Screens & App Wiring
 * ============================================================================
 *
 * PURPOSE:
 * Main Tab 0 screen (`Home`) presenting the student greeting header, full-text
 * OCR search bar, quick-action shortcuts, featured courses carousel, and
 * recently verified English lecture notes feed.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/constants/app_colors.dart`
 * - `lib/core/constants/app_dimensions.dart`
 * - `lib/core/router/route_names.dart`
 * - `lib/core/widgets/state_views/empty_state_view.dart`
 * - `lib/core/widgets/state_views/error_state_view.dart`
 * - `lib/core/widgets/state_views/loading_state_view.dart`
 * - `lib/features/auth/presentation/cubit/auth_cubit.dart`
 * - `lib/features/auth/presentation/cubit/auth_state.dart`
 * - `lib/features/home/presentation/cubit/home_cubit.dart`
 * - `lib/features/home/presentation/cubit/home_state.dart`
 * - `lib/features/home/presentation/widgets/course_showcase_card.dart`
 * - `lib/features/home/presentation/widgets/home_greeting_header.dart`
 * - `lib/features/home/presentation/widgets/quick_actions_row.dart`
 * - `lib/features/home/presentation/widgets/recent_note_tile.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 1 (.edu Domain Gate): Listens to `AuthCubit` and displays the active
 *   `.edu` student profile (automatically refreshing when the Demo Account
 *   Switcher toggles between Student A and Student B).
 * - Rule 4 (Note Owner Approval Alert): Surfaces a direct banner when the
 *   current user has `In Review` OCR objections on their notes.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class HomeDashboardPage extends StatefulWidget`:
 *    - In `initState()`, loads dashboard for `authCubit.state.currentUser?.id`.
 *    - Includes a `BlocListener<AuthCubit, AuthState>` that re-runs `homeCubit.loadDashboard(...)` whenever `currentUser?.id` changes (e.g., via Demo Account Switcher).
 * 2. UI Sections inside `RefreshIndicator` + `SingleChildScrollView`:
 *    - `HomeGreetingHeader` (tapping search bar navigates to `RouteNames.globalSearchPath`).
 *    - `QuickActionsRow` (navigating to Upload tab, Global Search, Saved Notes, and Objections tab).
 *    - `"Featured Courses"` section header + horizontal `ListView.separated` of `CourseShowcaseCard` items.
 *    - `"Recently Verified English Notes"` section header + vertical list of `RecentNoteTile` items (tapping opens `/courses/note/${note.id}`).
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `HomeDashboardPage` composing `HomeGreetingHeader`, `QuickActionsRow`, `CourseShowcaseCard`, and `RecentNoteTile`.
 * - [ ] Reload dashboard automatically when `AuthCubit` switches demo accounts.
 * ============================================================================
 */
