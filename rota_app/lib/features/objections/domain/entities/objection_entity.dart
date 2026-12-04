/*
 * ============================================================================
 * FILE: lib/features/objections/domain/entities/objection_entity.dart
 * OWNER: Developer 4 (Data Models & Domain Contracts Lead)
 * PHASE: Phase 0 — Foundation
 * ============================================================================
 *
 * PURPOSE:
 * Immutable Domain entity representing a Human-in-the-Loop OCR Objection
 * submitted by a student reviewer against an erroneous OCR text snippet inside
 * a published lecture note, tracking both the Note Owner (`noteOwnerId`) and
 * the Submitter (`submitterId`) to enforce strict approval permissions.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `package:equatable/equatable.dart`
 * - `lib/core/enums/objection_status.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 4 (Human-in-the-Loop OCR Objections & Note Owner Approval):
 *   - Every new objection starts with `status == ObjectionStatus.inReview`.
 *   - **Only the Note Owner** (`noteOwnerId == currentUserId`) AND **never the
 *     submitter** (`submitterId != currentUserId`) can Approve (`Resolved`) or
 *     Reject (`Rejected`) an `inReview` objection.
 * - Rule 5 (Clean Layer Isolation): Pure Domain entity with zero Flutter or
 *   Hive imports and zero Karma points.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class ObjectionEntity extends Equatable`:
 *    - `final String id;`
 *    - `final String noteId;`
 *    - `final String noteTitle;`
 *    - `final String courseId;`
 *    - `final String courseCode;`
 *    - `final String noteOwnerId;` (ID of the student who uploaded the note — ONLY person allowed to approve/reject)
 *    - `final String noteOwnerName;`
 *    - `final String submitterId;` (ID of the student who spotted the OCR error and submitted the objection)
 *    - `final String submitterName;`
 *    - `final String submitterEmail;`
 *    - `final String erroneousSnippet;` (exact OCR text segment flagged as inaccurate)
 *    - `final String proposedCorrection;` (replacement text to patch into `note.ocrText` upon approval)
 *    - `final String? explanation;` (optional explanation from the submitter)
 *    - `final ObjectionStatus status;` (`inReview`, `resolved`, `rejected`)
 *    - `final String? ownerReviewComment;`
 *    - `final DateTime createdAt;`
 *    - `final DateTime? reviewedAt;`
 * 2. Authorization Helper Method (Critical for Rule 4):
 *    - `bool canBeReviewedBy(String currentUserId) => status == ObjectionStatus.inReview && noteOwnerId == currentUserId && submitterId != currentUserId;`
 *    - `bool isNoteOwner(String currentUserId) => noteOwnerId == currentUserId;`
 *    - `bool isSubmittedBy(String currentUserId) => submitterId == currentUserId;`
 * 3. Implement `const ObjectionEntity({...})`, `copyWith`, and `props`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Define `ObjectionEntity` extending `Equatable` with all 17 fields.
 * - [ ] Implement `canBeReviewedBy(String currentUserId)` enforcing Rule 4 (`noteOwnerId == currentUserId && submitterId != currentUserId && status == ObjectionStatus.inReview`).
 * ============================================================================
 */
import 'package:equatable/equatable.dart';

import '../../../../core/enums/objection_status.dart';

class ObjectionEntity extends Equatable {
  final String id;
  final String noteId;
  final String noteTitle;
  final String courseId;
  final String courseCode;
  final String noteOwnerId;
  final String noteOwnerName;
  final String submitterId;
  final String submitterName;
  final String submitterEmail;
  final String erroneousSnippet;
  final String proposedCorrection;
  final String? explanation;
  final ObjectionStatus status;
  final String? ownerReviewComment;
  final DateTime createdAt;
  final DateTime? reviewedAt;

  const ObjectionEntity({
    required this.id,
    required this.noteId,
    required this.noteTitle,
    required this.courseId,
    required this.courseCode,
    required this.noteOwnerId,
    required this.noteOwnerName,
    required this.submitterId,
    required this.submitterName,
    required this.submitterEmail,
    required this.erroneousSnippet,
    required this.proposedCorrection,
    this.explanation,
    this.status = ObjectionStatus.inReview,
    this.ownerReviewComment,
    required this.createdAt,
    this.reviewedAt,
  });

  bool canBeReviewedBy(String currentUserId) =>
      status == ObjectionStatus.inReview &&
      noteOwnerId == currentUserId &&
      submitterId != currentUserId;

  bool isNoteOwner(String currentUserId) => noteOwnerId == currentUserId;

  bool isSubmittedBy(String currentUserId) => submitterId == currentUserId;

  ObjectionEntity copyWith({
    String? id,
    String? noteId,
    String? noteTitle,
    String? courseId,
    String? courseCode,
    String? noteOwnerId,
    String? noteOwnerName,
    String? submitterId,
    String? submitterName,
    String? submitterEmail,
    String? erroneousSnippet,
    String? proposedCorrection,
    String? explanation,
    bool clearExplanation = false,
    ObjectionStatus? status,
    String? ownerReviewComment,
    bool clearOwnerReviewComment = false,
    DateTime? createdAt,
    DateTime? reviewedAt,
    bool clearReviewedAt = false,
  }) {
    return ObjectionEntity(
      id: id ?? this.id,
      noteId: noteId ?? this.noteId,
      noteTitle: noteTitle ?? this.noteTitle,
      courseId: courseId ?? this.courseId,
      courseCode: courseCode ?? this.courseCode,
      noteOwnerId: noteOwnerId ?? this.noteOwnerId,
      noteOwnerName: noteOwnerName ?? this.noteOwnerName,
      submitterId: submitterId ?? this.submitterId,
      submitterName: submitterName ?? this.submitterName,
      submitterEmail: submitterEmail ?? this.submitterEmail,
      erroneousSnippet: erroneousSnippet ?? this.erroneousSnippet,
      proposedCorrection: proposedCorrection ?? this.proposedCorrection,
      explanation: clearExplanation
          ? null
          : explanation ?? this.explanation,
      status: status ?? this.status,
      ownerReviewComment: clearOwnerReviewComment
          ? null
          : ownerReviewComment ?? this.ownerReviewComment,
      createdAt: createdAt ?? this.createdAt,
      reviewedAt: clearReviewedAt ? null : reviewedAt ?? this.reviewedAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    noteId,
    noteTitle,
    courseId,
    courseCode,
    noteOwnerId,
    noteOwnerName,
    submitterId,
    submitterName,
    submitterEmail,
    erroneousSnippet,
    proposedCorrection,
    explanation,
    status,
    ownerReviewComment,
    createdAt,
    reviewedAt,
  ];
}
