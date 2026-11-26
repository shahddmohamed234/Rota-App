/*
 * ============================================================================
 * FILE: lib/features/courses/presentation/widgets/course_tab_selector.dart
 * OWNER: Developer 2 (UI/UX & Design Lead)
 * PHASE: Phase 2 — Local Data Layer, Cubits, Feature Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Renders the 3-segment custom pill tab selector (`Lecture Notes`, `Summary`,
 * `Discussions`) on `CourseDetailPage`.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/constants/app_colors.dart`
 * - `lib/core/constants/app_dimensions.dart`
 * - `lib/features/courses/presentation/cubit/course_detail_state.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - UI Identity Constraint: Dark Navy Blue active tab pill with white text and
 *   Turquoise count badges.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class CourseTabSelector extends StatelessWidget`:
 *    - Properties:
 *      - `final CourseDetailTab activeTab;`
 *      - `final int notesCount;`
 *      - `final int discussionsCount;`
 *      - `final ValueChanged<CourseDetailTab> onTabSelected;`
 * 2. Layout:
 *    - Rounded `AppColors.elevatedSurface` container holding 3 equal-width
 *      animated segment buttons for `CourseDetailTab.lectureNotes`,
 *      `CourseDetailTab.summary`, and `CourseDetailTab.discussions`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `CourseTabSelector` switching between `CourseDetailTab` values.
 * ============================================================================
 */
