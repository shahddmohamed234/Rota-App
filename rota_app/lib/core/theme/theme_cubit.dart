/*
 * ============================================================================
 * FILE: lib/core/theme/theme_cubit.dart
 * OWNER: Developer 2 (UI/UX & Design Lead)
 * PHASE: Phase 0 — Foundation
 * ============================================================================
 *
 * PURPOSE:
 * Provides a lightweight `Cubit<ThemeMode>` wired into `lib/app.dart` that
 * defaults to `ThemeMode.light` in compliance with ROTA's Clean Light Theme
 * identity while keeping theme state management extensible.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `package:flutter/material.dart`
 * - `package:flutter_bloc/flutter_bloc.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Constraint 2 & 4 (Cubit Only & Clean Light Theme): Uses `Cubit<ThemeMode>`
 *   (no BLoC events) initialized strictly to `ThemeMode.light`.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class ThemeCubit extends Cubit<ThemeMode>`:
 *    - Constructor: `ThemeCubit() : super(ThemeMode.light);`
 *    - Method `void setLightMode() => emit(ThemeMode.light);`
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `ThemeCubit` extending `Cubit<ThemeMode>` defaulting to `ThemeMode.light`.
 * ============================================================================
 */

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit() : super(ThemeMode.light);

  void setLightMode() => emit(ThemeMode.light);
}
