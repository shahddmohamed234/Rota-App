/*
 * ============================================================================
 * FILE: lib/features/courses/domain/usecases/manage_course_discussions_usecase.dart
 * OWNER: Developer 5 (State & Business Logic Lead)
 * PHASE: Phase 1 — Core Services, DTOs, Utils, Shared Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Retrieves and publishes student Q&A discussion posts within a course's
 * Discussions tab.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/error/failures.dart`
 * - `lib/features/courses/domain/entities/discussion_post_entity.dart`
 * - `lib/features/courses/domain/repositories/courses_repository.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 1 & Rule 5: Validates that discussion content is non-empty and links
 *   every post to the authenticated `.edu` student's `authorId`, `authorName`,
 *   and `authorEmail`.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class ManageCourseDiscussionsUseCase`:
 *    - `final CoursesRepository repository;`
 *    - `const ManageCourseDiscussionsUseCase(this.repository);`
 *    - `Future<Either<Failure, List<DiscussionPostEntity>>> getDiscussions(String courseId) => repository.getCourseDiscussions(courseId);`
 *    - `Future<Either<Failure, DiscussionPostEntity>> postDiscussion({required String courseId, required String authorId, required String authorName, required String authorEmail, required String content}) async`:
 *      - Trim `content`. If `content.trim().isEmpty`, return `const Left(ValidationFailure('Discussion message cannot be empty.'))`.
 *      - Delegate to `repository.addCourseDiscussionPost(...)`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [x] Implement `getDiscussions` and `postDiscussion` in `ManageCourseDiscussionsUseCase`.
 * ============================================================================
 */

import '../../../../core/error/failures.dart';
import '../entities/discussion_post_entity.dart';
import '../repositories/courses_repository.dart';

/// Retrieves and creates peer Q&A discussion posts within a course.
class ManageCourseDiscussionsUseCase {
  final CoursesRepository repository;

  /// Creates a [ManageCourseDiscussionsUseCase] backed by [repository].
  const ManageCourseDiscussionsUseCase(this.repository);

  /// Lists discussion posts for [courseId].
  Future<Either<Failure, List<DiscussionPostEntity>>> getDiscussions(
    String courseId,
  ) {
    return repository.getCourseDiscussions(courseId);
  }

  /// Validates non-empty [content] and publishes a discussion post.
  Future<Either<Failure, DiscussionPostEntity>> postDiscussion({
    required String courseId,
    required String authorId,
    required String authorName,
    required String authorEmail,
    required String content,
  }) async {
    final String trimmedContent = content.trim();
    if (trimmedContent.isEmpty) {
      return const Left<Failure, DiscussionPostEntity>(
        ValidationFailure('Discussion message cannot be empty.'),
      );
    }

    return repository.addCourseDiscussionPost(
      courseId: courseId,
      authorId: authorId,
      authorName: authorName,
      authorEmail: authorEmail,
      content: trimmedContent,
    );
  }
}
