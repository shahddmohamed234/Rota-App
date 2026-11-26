/*
 * ============================================================================
 * FILE: lib/core/services/local_seed_service.dart
 * OWNER: Developer 3 (Local Persistence & On-Device ML/OCR Lead)
 * PHASE: Phase 1 — Core Services, DTOs, Utils, Shared Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Seeds initial offline demo data into Hive on first application launch so the
 * 6-developer team and evaluators can immediately test `.edu` login, course
 * browsing, full-text OCR search, Human-in-the-Loop OCR objections, and the
 * Student A <-> Student B Demo Account Switcher completely offline.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/config/app_config.dart`
 * - `lib/core/services/hive_init_service.dart`
 * - `lib/core/services/local_perferences_service.dart`
 * - `lib/core/services/security_hash_service.dart`
 * - `lib/features/auth/data/models/user_model.dart`
 * - `lib/features/courses/data/models/course_model.dart`
 * - `lib/features/courses/data/models/note_model.dart`
 * - `lib/features/courses/data/models/discussion_post_model.dart`
 * - `lib/features/objections/data/models/objection_model.dart`
 * - `lib/features/profile/data/models/local_notification_model.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 1 (.edu Domain Gate): Seeds pre-hashed SHA-256 credentials for two
 *   valid `.edu.tr` accounts:
 *   - Student A (Note Owner): `student.a@rota.edu.tr` (`id: 'user_student_a'`)
 *   - Student B (Reviewer / Objection Submitter): `student.b@rota.edu.tr` (`id: 'user_student_b'`)
 *   - Default demo password for both: `'Rota2026!'` (stored as SHA-256 hash).
 * - Rule 3 (English Language Filter Gate): All seeded lecture notes have rich
 *   English `ocrText` (`languageCode: 'en'`, `languageStatus: LanguageFilterStatus.validEnglish`).
 * - Rule 4 (Human-in-the-Loop OCR Objections & Note Owner Approval): Seeds
 *   notes owned by Student A (`ownerId: 'user_student_a'`) and an active
 *   `In Review` objection submitted by Student B (`submitterId: 'user_student_b'`)
 *   pointing to an intentional OCR typo in Student A's note (e.g., erroneous
 *   snippet `"backpropogation gradients"` -> proposed correction
 *   `"backpropagation gradients"`) ready for live owner-approval demonstration.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class LocalSeedService`:
 *    - Constructor receives `HiveInitService`, `LocalPreferencesService`, and `SecurityHashService`.
 * 2. Method `Future<void> seedInitialDataIfNeeded({bool forceReseed = false}) async`:
 *    - Checks `if (!forceReseed && preferencesService.isDbSeeded && hiveInitService.usersBox.isNotEmpty) return;`.
 *    - Seeds 2 `UserModel` records (`user_student_a` and `user_student_b`) with SHA-256 hashed passwords into `usersBox`.
 *    - Seeds 4 university `CourseModel` records (e.g., `COMP301 — Clean Architecture & Mobile Systems`, `COMP302 — Operating Systems`, `COMP305 — Artificial Intelligence & ML`, `MATH204 — Linear Algebra`) into `coursesBox`.
 *    - Seeds 6 English `NoteModel` records across those courses with multi-paragraph English `ocrText` into `notesBox`.
 *    - Seeds 3 `DiscussionPostModel` records into `discussionsBox`.
 *    - Seeds 2 `ObjectionModel` records into `objectionsBox`:
 *      - Objection 1 (`status: ObjectionStatus.inReview`): submitted by Student B on Student A's COMP305 note (`ownerId: 'user_student_a'`, `submitterId: 'user_student_b'`).
 *      - Objection 2 (`status: ObjectionStatus.inReview`): submitted by Student A on Student B's COMP302 note (`ownerId: 'user_student_b'`, `submitterId: 'user_student_a'`).
 *    - Seeds initial `LocalNotificationModel` items into `notificationsBox`.
 *    - Marks `await preferencesService.setDbSeeded(true)`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `seedInitialDataIfNeeded` populating users, courses, notes, discussions, objections, and notifications.
 * - [ ] Ensure Student A and Student B have cross-owned notes and `In Review` objections for instant Rule 4 demo testing.
 * ============================================================================
 */
