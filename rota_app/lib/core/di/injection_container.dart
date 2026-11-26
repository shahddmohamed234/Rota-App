/*
 * ============================================================================
 * FILE: lib/core/di/injection_container.dart
 * OWNER: Developer 1 (Team Lead & Core Architecture)
 * PHASE: Phase 3 — Screens & App Wiring
 * ============================================================================
 *
 * PURPOSE:
 * Configures the `GetIt` service locator (`sl`) registering all Core Services,
 * Local DataSources, Repository implementations (bound to their Domain abstract
 * interfaces), UseCases, Cubits, and Router guards in dependency order.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - All `lib/core/services/*.dart`
 * - All `lib/features/*/data/datasources/*.dart`
 * - All `lib/features/*/domain/repositories/*.dart` and `data/repositories/*_impl.dart`
 * - All `lib/features/*/domain/usecases/*.dart`
 * - All `lib/features/*/presentation/cubit/*.dart`
 * - `lib/core/theme/theme_cubit.dart`, `lib/core/router/auth_guard.dart`, `lib/core/router/app_router.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Constraint 1 & Rule 5 (Clean Layer Isolation): All UseCases and Cubits
 *   resolve abstract `Repository` contracts from `GetIt`, never concrete Hive
 *   datasources. Zero Firebase or network services are registered.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Declare global service locator instance: `final GetIt sl = GetIt.instance;`.
 * 2. Implement `Future<void> initDependencies() async`:
 *    - **Step A — External & Async Core Services:**
 *      - Initialize `SharedPreferences` and register `LocalPreferencesService` (`registerLazySingleton`).
 *      - Register and run `HiveInitService.initHiveBoxes()` to open all 8 Hive boxes defined in `HiveBoxes`.
 *      - Register `SecurityHashService`, `FilePickerService`, `PdfToImageService`, `OcrEngineService`, `LanguageFilterService`, and `LocalSeedService` (`registerLazySingleton`).
 *      - Execute `await sl<LocalSeedService>().seedInitialDataIfNeeded()` so Demo Accounts (Student A & Student B), sample courses, English lecture notes, and sample OCR objections exist on first launch.
 *    - **Step B — Feature Local DataSources (`registerLazySingleton`):**
 *      - `AuthLocalDataSource`, `CoursesLocalDataSource`, `HomeLocalDataSource`, `NoteUploadLocalDataSource`, `ObjectionsLocalDataSource`, `ProfileLocalDataSource`.
 *    - **Step C — Domain Repositories -> Data Implementations (`registerLazySingleton`):**
 *      - `sl.registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl(...))`
 *      - `sl.registerLazySingleton<CoursesRepository>(() => CoursesRepositoryImpl(...))`
 *      - `sl.registerLazySingleton<HomeRepository>(() => HomeRepositoryImpl(...))`
 *      - `sl.registerLazySingleton<NoteUploadRepository>(() => NoteUploadRepositoryImpl(...))`
 *      - `sl.registerLazySingleton<ObjectionsRepository>(() => ObjectionsRepositoryImpl(...))`
 *      - `sl.registerLazySingleton<ProfileRepository>(() => ProfileRepositoryImpl(...))`
 *    - **Step D — Domain UseCases (`registerLazySingleton`):**
 *      - Auth (5): `LoginWithEduMailUseCase`, `RegisterStudentUseCase`, `LogoutUseCase`, `GetCurrentUserUseCase`, `ResetPasswordOtpUseCase`.
 *      - Courses (5): `GetCoursesUseCase`, `GetCourseNotesUseCase`, `GetSavedNotesUseCase`, `ToggleSaveNoteUseCase`, `ManageCourseDiscussionsUseCase`.
 *      - Home (2): `GetDashboardDataUseCase`, `SearchLibraryUseCase`.
 *      - Note Upload (3): `PickNoteFileUseCase`, `ExecuteOcrAndEnglishFilterUseCase`, `PublishVerifiedNoteUseCase`.
 *      - Objections (3): `SubmitOcrObjectionUseCase`, `GetObjectionsUseCase`, `ReviewObjectionByOwnerUseCase`.
 *      - Profile (3): `UpdateStudentProfileUseCase`, `ChangePasswordUseCase`, `ManageLocalNotificationsUseCase`.
 *    - **Step E — Presentation Cubits & Router:**
 *      - `ThemeCubit` (`registerLazySingleton`)
 *      - `AuthCubit` (`registerLazySingleton` — singleton so session & Demo Account Switcher state persists across app & router)
 *      - `HomeCubit`, `CoursesCubit`, `CourseDetailCubit`, `SavedNotesCubit`, `NoteUploadCubit`, `ObjectionsCubit`, `ProfileCubit` (`registerFactory`)
 *      - `AuthGuard` and `AppRouter` (`registerLazySingleton`)
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `initDependencies()` registering services, datasources, repositories, usecases, cubits, and router.
 * - [ ] Ensure `HiveInitService` and `LocalSeedService` complete before `AuthCubit` checks initial session.
 * ============================================================================
 */
