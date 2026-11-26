/*
 * ============================================================================
 * FILE: lib/features/home/presentation/widgets/course_showcase_card.dart
 * OWNER: Developer 2 (UI/UX & Design Lead)
 * PHASE: Phase 2 — Local Data Layer, Cubits, Feature Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Horizontal carousel card on `HomeDashboardPage` showcasing a university
 * `CourseEntity` with its course code pill, title, instructor, and verified
 * English note count.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/constants/app_colors.dart`
 * - `lib/core/constants/app_dimensions.dart`
 * - `lib/features/courses/domain/entities/course_entity.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - UI Identity Constraint & Rule 5: Uses Dark Navy Blue & Turquoise accent
 *   cards bound directly to `CourseEntity`.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class CourseShowcaseCard extends StatelessWidget`:
 *    - Properties:
 *      - `final CourseEntity course;`
 *      - `final VoidCallback onTap;`
 * 2. Layout:
 *    - Fixed-width (`220.0`) rounded white card with a top Dark Navy Blue banner
 *      strip containing `course.code` and `"Sem ${course.semester}"`, bold
 *      2-line `course.title`, muted `course.instructorName`, and bottom
 *      Turquoise badge `"${course.notesCount} English Notes"`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `CourseShowcaseCard` widget for the horizontal course list on Home.
 * ============================================================================
 */
