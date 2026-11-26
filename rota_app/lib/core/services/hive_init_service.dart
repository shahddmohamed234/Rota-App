/*
 * ============================================================================
 * FILE: lib/core/services/hive_init_service.dart
 * OWNER: Developer 3 (Local Persistence & On-Device ML/OCR Lead)
 * PHASE: Phase 1 — Core Services, DTOs, Utils, Shared Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Initializes local Hive storage on device startup, opens all 8 ROTA NoSQL
 * boxes defined in `HiveBoxes`, and provides typed box accessors and reset
 * utilities for offline-first persistence and unit testing.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/constants/hive_boxes.dart`
 * - `lib/core/error/exceptions.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Constraint 1 (100% Local Offline-First Persistence): Manages all local
 *   Hive boxes (`usersBox`, `coursesBox`, `notesBox`, `savedNotesBox`,
 *   `discussionsBox`, `objectionsBox`, `notificationsBox`, `draftsBox`) with
 *   zero cloud dependencies.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class HiveInitService`:
 *    - `Future<void> initHive({String? subDir}) async`:
 *      - Calls `await Hive.initFlutter(subDir)` (or `Hive.init(path)` in tests).
 *      - Opens every box in `HiveBoxes.allBoxes` as `Box<dynamic>` (storing
 *        `Map<String, dynamic>` representations of models keyed by entity `id`).
 *    - Box accessor getters (throwing `LocalCacheException` if box is not open):
 *      - `Box<dynamic> get usersBox => Hive.box(HiveBoxes.usersBox);`
 *      - `Box<dynamic> get coursesBox => Hive.box(HiveBoxes.coursesBox);`
 *      - `Box<dynamic> get notesBox => Hive.box(HiveBoxes.notesBox);`
 *      - `Box<dynamic> get savedNotesBox => Hive.box(HiveBoxes.savedNotesBox);`
 *      - `Box<dynamic> get discussionsBox => Hive.box(HiveBoxes.discussionsBox);`
 *      - `Box<dynamic> get objectionsBox => Hive.box(HiveBoxes.objectionsBox);`
 *      - `Box<dynamic> get notificationsBox => Hive.box(HiveBoxes.notificationsBox);`
 *      - `Box<dynamic> get draftsBox => Hive.box(HiveBoxes.draftsBox);`
 *    - Utility methods:
 *      - `Future<void> clearAllBoxes() async` — clears all 8 boxes for clean re-seeding or testing.
 *      - `Future<void> closeAllBoxes() async` — closes all open boxes on tearDown.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `initHive()` to open all 8 boxes declared in `HiveBoxes.allBoxes`.
 * - [ ] Expose strongly-named box getters for DataSources.
 * - [ ] Implement `clearAllBoxes()` and `closeAllBoxes()`.
 * ============================================================================
 */
