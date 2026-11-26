/*
 * ============================================================================
 * FILE: lib/features/courses/domain/entities/discussion_post_entity.dart
 * OWNER: Developer 4 (Data Models & Domain Contracts Lead)
 * PHASE: Phase 0 — Foundation
 * ============================================================================
 *
 * PURPOSE:
 * Immutable Domain entity representing a student Q&A discussion post inside a
 * course's Discussions tab.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `package:equatable/equatable.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 5 (Clean Layer Isolation): Pure Domain entity with zero Flutter or
 *   Hive imports and no Karma upvote points.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class DiscussionPostEntity extends Equatable`:
 *    - `final String id;`
 *    - `final String courseId;`
 *    - `final String authorId;` (links to `UserEntity.id`)
 *    - `final String authorName;`
 *    - `final String authorEmail;`
 *    - `final String content;`
 *    - `final DateTime createdAt;`
 * 2. Implement `const DiscussionPostEntity({...})`, `copyWith`, and `props`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Define `DiscussionPostEntity` extending `Equatable` with all 7 fields.
 * ============================================================================
 */
