/*
 * ============================================================================
 * FILE: lib/main.dart
 * OWNER: Developer 1 (Team Lead & Core Architecture)
 * PHASE: Phase 3 — Screens & App Wiring
 * ============================================================================
 *
 * PURPOSE:
 * Application entry point (`Future<void> main() async`) that initializes
 * Flutter bindings, locks portrait orientation, boots the offline-first
 * dependency graph (`initDependencies()` — opening all 8 Hive boxes,
 * initializing `SharedPreferences`, and seeding Student A & Student B demo
 * data via `LocalSeedService`), and launches `RotaApp`.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `package:flutter/material.dart`
 * - `package:flutter/services.dart`
 * - `lib/core/di/injection_container.dart`
 * - `lib/app.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Constraint 1 (100% Local Offline-First Boot): Initializes Hive boxes and
 *   SharedPreferences before `runApp(const RotaApp())` with zero Firebase or
 *   remote network calls.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Implement `Future<void> main() async`:
 *    - Call `WidgetsFlutterBinding.ensureInitialized();`
 *    - Configure system UI overlay style (`SystemChrome.setSystemUIOverlayStyle`)
 *      with Dark Navy Blue status bar compatibility.
 *    - Call `await initDependencies();` (which initializes `SharedPreferences`,
 *      opens all 8 Hive boxes via `HiveInitService`, runs `LocalSeedService.seedInitialDataIfNeeded()`,
 *      and registers all DataSources, Repositories, UseCases, Cubits, and `AppRouter`).
 *    - Call `runApp(const RotaApp());`
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement async `main()` calling `WidgetsFlutterBinding.ensureInitialized()`.
 * - [ ] Await `initDependencies()` before calling `runApp(const RotaApp())`.
 * ============================================================================
 */
