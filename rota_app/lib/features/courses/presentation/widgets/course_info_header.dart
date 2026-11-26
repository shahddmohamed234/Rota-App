/*
 * ============================================================================
 * FILE: lib/features/courses/presentation/widgets/course_info_header.dart
 * OWNER: Developer 2 (UI/UX & Design Lead)
 * PHASE: Phase 2 — Local Data Layer, Cubits, Feature Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Renders the hero course metadata card at the top of `CourseDetailPage`,
 * displaying the course code badge, title, instructor name, department,
 * semester, total verified English notes count, and quick "Upload Note" CTA.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/constants/app_colors.dart`
 * - `lib/core/constants/app_dimensions.dart`
 * - `lib/features/courses/domain/entities/course_entity.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - UI Identity Constraint: Dark Navy Blue & Turquoise pill tags inside a
 *   rounded elevated card.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class CourseInfoHeader extends StatelessWidget`:
 *    - Properties:
 *      - `final CourseEntity course;`
 *      - `final int actualNotesCount;`
 *      - `final VoidCallback onUploadNoteTap;`
 * 2. Layout:
 *    - Top row: Turquoise pill badge with `course.code`, department label, and
 *      `"Semester ${course.semester}"` chip.
 *    - Title: Bold Navy `course.title` and subtitle `"Instructor: ${course.instructorName}"`.
 *    - Bottom stats & action bar: `"$actualNotesCount Verified English Notes"` badge
 *      and compact `"Upload Note"` button invoking `onUploadNoteTap`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `CourseInfoHeader` widget displaying `CourseEntity` metadata and upload shortcut.
 * ============================================================================
 */
