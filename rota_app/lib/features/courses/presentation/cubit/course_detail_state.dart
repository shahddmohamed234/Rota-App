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
 * - [x] Define `CourseDetailStatus`, `CourseDetailTab`, and `CourseDetailState` extending `Equatable`.
 * ============================================================================
 */

import 'package:equatable/equatable.dart';

import '../../domain/entities/course_entity.dart';
import '../../domain/entities/discussion_post_entity.dart';
import '../../domain/entities/note_entity.dart';

/// Lifecycle states for the Course Details screen and Note Detail Reader.
enum CourseDetailStatus { initial, loading, loaded, postingDiscussion, error }

/// Three segmented tabs inside the Course Details view.
enum CourseDetailTab { lectureNotes, summary, discussions }

/// Immutable state managed by [CourseDetailCubit].
class CourseDetailState extends Equatable {
  final CourseDetailStatus status;
  final CourseDetailTab activeTab;
  final CourseEntity? course;

  /// Complete list of verified course notes (never overwritten by search).
  final List<NoteEntity> notes;

  /// Search-filtered course notes for the Lecture Notes tab.
  final List<NoteEntity> filteredNotes;

  final List<DiscussionPostEntity> discussions;
  final Set<String> savedNoteIds;
  final NoteEntity? selectedNote;
  final String noteSearchQuery;
  final String? errorMessage;

  /// Creates a [CourseDetailState].
  const CourseDetailState({
    this.status = CourseDetailStatus.initial,
    this.activeTab = CourseDetailTab.lectureNotes,
    this.course,
    this.notes = const <NoteEntity>[],
    this.filteredNotes = const <NoteEntity>[],
    this.discussions = const <DiscussionPostEntity>[],
    this.savedNoteIds = const <String>{},
    this.selectedNote,
    this.noteSearchQuery = '',
    this.errorMessage,
  });

  /// Creates the initial [CourseDetailState].
  factory CourseDetailState.initial() => const CourseDetailState();

  /// Returns `true` if [noteId] is currently bookmarked by the active student.
  bool isNoteSaved(String noteId) => savedNoteIds.contains(noteId);

  /// Whether a discussion post submission is currently in progress.
  bool get isPostingDiscussion =>
      status == CourseDetailStatus.postingDiscussion;

  /// Notes currently visible in the Lecture Notes tab.
  List<NoteEntity> get displayedNotes =>
      noteSearchQuery.trim().isEmpty ? notes : filteredNotes;

  /// Returns a copy of this state with the provided fields updated.
  CourseDetailState copyWith({
    CourseDetailStatus? status,
    CourseDetailTab? activeTab,
    CourseEntity? course,
    bool clearCourse = false,
    List<NoteEntity>? notes,
    List<NoteEntity>? filteredNotes,
    List<DiscussionPostEntity>? discussions,
    Set<String>? savedNoteIds,
    NoteEntity? selectedNote,
    bool clearSelectedNote = false,
    String? noteSearchQuery,
    String? errorMessage,
    bool clearErrorMessage = false,
  }) {
    return CourseDetailState(
      status: status ?? this.status,
      activeTab: activeTab ?? this.activeTab,
      course: clearCourse ? null : (course ?? this.course),
      notes: notes ?? this.notes,
      filteredNotes: filteredNotes ?? this.filteredNotes,
      discussions: discussions ?? this.discussions,
      savedNoteIds: savedNoteIds ?? this.savedNoteIds,
      selectedNote: clearSelectedNote
          ? null
          : (selectedNote ?? this.selectedNote),
      noteSearchQuery: noteSearchQuery ?? this.noteSearchQuery,
      errorMessage: clearErrorMessage
          ? null
          : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => <Object?>[
    status,
    activeTab,
    course,
    notes,
    filteredNotes,
    discussions,
    savedNoteIds,
    selectedNote,
    noteSearchQuery,
    errorMessage,
  ];
}
