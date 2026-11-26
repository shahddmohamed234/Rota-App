/*
 * ============================================================================
 * FILE: lib/features/courses/presentation/cubit/course_detail_state.dart
 * OWNER: Developer 5 (State & Business Logic Lead)
 * PHASE: Phase 2 — Local Data Layer, Cubits, Feature Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Immutable `Equatable` state for `CourseDetailCubit` managing the active
 * `CourseEntity`, its 3-tab view (`Lecture Notes`, `Course Summary`,
 * `Discussions`), the list of `NoteEntity` items, `DiscussionPostEntity` thread,
 * saved note IDs, and the currently opened `selectedNote` for the Split-View Reader.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `package:equatable/equatable.dart`
 * - `lib/features/courses/domain/entities/course_entity.dart`
 * - `lib/features/courses/domain/entities/discussion_post_entity.dart`
 * - `lib/features/courses/domain/entities/note_entity.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Constraint 2 & Rule 5: Reuses `NoteEntity`, `CourseEntity`, and
 *   `DiscussionPostEntity` inside a single value-comparable state.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Define `enum CourseDetailStatus { initial, loading, loaded, postingDiscussion, error }`.
 * 2. Define `enum CourseDetailTab { lectureNotes, summary, discussions }`.
 * 3. Create `class CourseDetailState extends Equatable`:
 *    - `final CourseDetailStatus status;`
 *    - `final CourseDetailTab activeTab;`
 *    - `final CourseEntity? course;`
 *    - `final List<NoteEntity> notes;`
 *    - `final List<DiscussionPostEntity> discussions;`
 *    - `final Set<String> savedNoteIds;`
 *    - `final NoteEntity? selectedNote;` (used by `NoteDetailReaderPage`)
 *    - `final String noteSearchQuery;`
 *    - `final String? errorMessage;`
 * 4. Convenience method `bool isNoteSaved(String noteId) => savedNoteIds.contains(noteId);`.
 * 5. Implement `const CourseDetailState({...})`, `factory CourseDetailState.initial()`, `copyWith`, and `props`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Define `CourseDetailStatus`, `CourseDetailTab`, and `CourseDetailState` extending `Equatable`.
 * ============================================================================
 */
