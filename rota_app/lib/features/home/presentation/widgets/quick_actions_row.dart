/*
 * ============================================================================
 * FILE: lib/features/home/presentation/widgets/quick_actions_row.dart
 * OWNER: Developer 2 (UI/UX & Design Lead)
 * PHASE: Phase 2 — Local Data Layer, Cubits, Feature Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Renders the 4 quick-action shortcut tiles on `HomeDashboardPage`:
 * `Upload Note (OCR)`, `Full-Text Search`, `Saved Notes`, and `OCR Objections`.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/constants/app_colors.dart`
 * - `lib/core/constants/app_dimensions.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - UI Identity Constraint: Gives one-tap access to ROTA's core workflows with
 *   Dark Navy Blue and Turquoise icon badges and zero Karma counters.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class QuickActionsRow extends StatelessWidget`:
 *    - Callbacks:
 *      - `final VoidCallback onUploadTap;`
 *      - `final VoidCallback onSearchTap;`
 *      - `final VoidCallback onSavedNotesTap;`
 *      - `final VoidCallback onObjectionsTap;`
 *      - `final int pendingObjectionsCount;`
 * 2. Layout:
 *    - `Row` of 4 expanded rounded white action cards with Turquoise/Navy icons
 *      and concise labels (`"Upload Note"`, `"OCR Search"`, `"Saved Notes"`, `"Objections"`).
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `QuickActionsRow` with 4 equal-width shortcut cards.
 * ============================================================================
 */
