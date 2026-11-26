/*
 * ============================================================================
 * FILE: lib/features/courses/presentation/widgets/course_summary_view.dart
 * OWNER: Developer 2 (UI/UX & Design Lead)
 * PHASE: Phase 2 — Local Data Layer, Cubits, Feature Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Renders the "Course Summary" tab inside `CourseDetailPage`, displaying the
 * course syllabus overview, key academic topics, and aggregate OCR statistics
 * across all verified English lecture notes for that course.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/constants/app_colors.dart`
 * - `lib/core/constants/app_dimensions.dart`
 * - `lib/features/courses/domain/entities/course_entity.dart`
 * - `lib/features/courses/domain/entities/note_entity.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 3 & Rule 5: Summarizes `CourseEntity.summaryDescription`, `keyTopics`,
 *   and verified English note count from `List<NoteEntity>`.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class CourseSummaryView extends StatelessWidget`:
 *    - Properties:
 *      - `final CourseEntity course;`
 *      - `final List<NoteEntity> notes;`
 * 2. Layout:
 *    - Card 1 ("Course Syllabus Overview"): displays `course.summaryDescription`.
 *    - Card 2 ("Key Topics Covered"): `Wrap` of Turquoise-bordered chips for each item in `course.keyTopics`.
 *    - Card 3 ("ROTA Library Coverage"): displays total English notes, total handwritten image notes vs PDF notes, and total applied OCR objection patches.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `CourseSummaryView` displaying syllabus description, topic chips, and note format breakdown.
 * ============================================================================
 */
