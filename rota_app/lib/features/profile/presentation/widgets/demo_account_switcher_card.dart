/*
 * ============================================================================
 * FILE: lib/features/profile/presentation/widgets/demo_account_switcher_card.dart
 * OWNER: Developer 2 (UI/UX & Design Lead)
 * PHASE: Phase 2 — Local Data Layer, Cubits, Feature Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Renders the dedicated **Demo Account Switcher** card on `ProfilePage`
 * required by **Business Rule 4**, allowing live demonstration and testing of
 * Human-in-the-Loop OCR Objections by toggling the active session between
 * **Student A (Note Owner)** and **Student B (Objection Submitter / Reviewer)**
 * with a single tap.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/constants/app_colors.dart`
 * - `lib/core/constants/app_dimensions.dart`
 * - `lib/core/constants/app_strings.dart`
 * - `lib/features/auth/domain/entities/user_entity.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 4 (Human-in-the-Loop OCR Objections & Note Owner Approval — Demo Account Switcher):
 *   Enables instant switching between seeded `.edu.tr` accounts (e.g., Student A
 *   `user_student_a` <-> Student B `user_student_b`) so evaluators can submit
 *   an objection as Student B, switch to Student A (Note Owner), approve the
 *   objection, and watch the note's searchable OCR text get patched in Hive.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class DemoAccountSwitcherCard extends StatelessWidget`:
 *    - Properties:
 *      - `final UserEntity currentUser;`
 *      - `final List<UserEntity> availableDemoAccounts;`
 *      - `final ValueChanged<String> onSwitchAccount;`
 * 2. Layout:
 *    - Rounded card with Dark Navy Blue & Turquoise border and a `"LIVE EVALUATION TOOL • RULE 4"` pill badge.
 *    - Title: `AppStrings.demoSwitcherTitle` (`"Demo Account Switcher (Live Evaluation)"`).
 *    - Subtitle: `AppStrings.demoSwitcherSubtitle`.
 *    - Account Selector Tiles for each `UserEntity` in `availableDemoAccounts`:
 *      - Displays avatar initials, `account.fullName`, `account.email`, role hint (`account.id == 'user_student_a' ? 'Student A — Default Note Owner' : 'Student B — Peer Reviewer / Submitter'`), and an `"Active"` green badge or `"Switch"` Turquoise button invoking `onSwitchAccount(account.id)`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `DemoAccountSwitcherCard` listing seeded `.edu` demo accounts and highlighting the active account.
 * ============================================================================
 */
