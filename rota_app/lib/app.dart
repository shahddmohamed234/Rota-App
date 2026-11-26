// ============================================================================
// FILE: lib/app.dart
// OWNER: Developer 1 (Team Lead & Core Architecture) & Developer 2 (UI/UX & Design Lead)
// PHASE: Phase 3 — Screens & App Wiring
// ============================================================================
//
// PURPOSE:
// Root `RotaApp` widget that provides top-level `MultiBlocProvider` Cubits
// (`ThemeCubit`, `AuthCubit`, `HomeCubit`, `CoursesCubit`, `CourseDetailCubit`,
// `SavedNotesCubit`, `NoteUploadCubit`, `ObjectionsCubit`, `ProfileCubit`) from
// the `GetIt` service locator (`sl`) and configures `MaterialApp.router` with
// `AppTheme.lightTheme` and `AppRouter.router`.
//
// DEPENDS ON (Must be ready before implementing):
// - `lib/core/config/app_config.dart`
// - `lib/core/di/injection_container.dart`
// - `lib/core/router/app_router.dart`
// - `lib/core/theme/app_theme.dart`
// - `lib/core/theme/theme_cubit.dart`
// - All feature Cubits under `lib/features/*/presentation/cubit/`
//
// BUSINESS RULES ENFORCED:
// - Constraint 2 (Cubit & GoRouter): Wires `MultiBlocProvider` for all Cubits
//   and connects `AppRouter` (with `AuthGuard`) to `MaterialApp.router`.
// - Constraint 4 (Clean Light Theme): Integrates Developer 2's
//   `AppTheme.lightTheme` (Dark Navy Blue, Turquoise, and White) with
//   `debugShowCheckedModeBanner: false`.
//
// DETAILED IMPLEMENTATION SPECIFICATION:
// 1. Create `class RotaApp extends StatelessWidget`:
//    - `const RotaApp({super.key});`
// 2. In `build(BuildContext context)`:
//    - Wrap tree in `MultiBlocProvider` providing:
//      - `BlocProvider<ThemeCubit>.value(value: sl<ThemeCubit>())`
//      - `BlocProvider<AuthCubit>.value(value: sl<AuthCubit>()..checkSession())`
//      -