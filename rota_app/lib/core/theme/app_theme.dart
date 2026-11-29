/*
 * ============================================================================
 * FILE: lib/core/theme/app_theme.dart
 * OWNER: Developer 2 (UI/UX & Design Lead)
 * PHASE: Phase 0 — Foundation
 * ============================================================================
 *
 * PURPOSE:
 * Constructs the global Material 3 `ThemeData` for ROTA's clean light visual
 * identity using Dark Navy Blue (`AppColors.primaryNavy`), Turquoise
 * (`AppColors.accentTurquoise`), and White surfaces with rounded cards and
 * custom input/button themes.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/constants/app_colors.dart`
 * - `lib/core/constants/app_dimensions.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - UI Identity Constraint: Strictly configures the clean light theme with
 *   Dark Navy Blue, Turquoise, and White palette, rounded cards
 *   (`AppDimensions.radiusMD`), and consistent 5-tab bottom navigation styling.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `abstract final class AppTheme` with private constructor `AppTheme._()`.
 * 2. Expose `static ThemeData get lightTheme`:
 *    - `useMaterial3: true`
 *    - `brightness: Brightness.light`
 *    - `scaffoldBackgroundColor: AppColors.scaffoldBackground`
 *    - `colorScheme: const ColorScheme.light(primary: AppColors.primaryNavy, secondary: AppColors.accentTurquoise, surface: AppColors.cardSurface, error: AppColors.errorRed, onPrimary: AppColors.textOnNavy, onSecondary: AppColors.textOnNavy, onSurface: AppColors.textPrimary)`
 *    - `appBarTheme`: Dark Navy Blue or transparent wave-header compatible AppBar with `foregroundColor: AppColors.textOnNavy`, `centerTitle: false`, `elevation: 0`.
 *    - `cardTheme`: `CardThemeData` with `color: AppColors.cardSurface`, `elevation: AppDimensions.cardElevation`, `shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppDimensions.radiusMD))`.
 *    - `inputDecorationTheme`: Filled white inputs with `AppDimensions.radiusSM`, border color `AppColors.dividerBorder`, focused border `AppColors.accentTurquoise` (2.0px), error border `AppColors.errorRed`.
 *    - `elevatedButtonTheme`: Full-width height `AppDimensions.primaryButtonHeight`, background `AppColors.primaryNavy`, foreground `AppColors.textOnNavy`, rounded `AppDimensions.radiusSM`.
 *    - `bottomNavigationBarTheme`: White background, selected item color `AppColors.accentTurquoise`, unselected item color `AppColors.textMuted`, `type: BottomNavigationBarType.fixed`.
 *    - `chipTheme`: Turquoise accent tint for active filter chips and course tags.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `AppTheme.lightTheme` with Material 3 `ColorScheme.light`.
 * - [ ] Configure `cardTheme`, `inputDecorationTheme`, `elevatedButtonTheme`, and `bottomNavigationBarTheme`.
 * ============================================================================
 */

import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_dimensions.dart';

abstract final class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme {
    const controlRadius = BorderRadius.all(
      Radius.circular(AppDimensions.radiusSM),
    );
    const inputBorder = OutlineInputBorder(borderRadius: controlRadius);

    // Darker accents keep focus outlines and error text legible on white.
    const focusTurquoise = Color(0xFF007A91);
    const errorText = Color(0xFFB91C1C);

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.scaffoldBackground,
      colorScheme: const ColorScheme.light(
        primary: AppColors.primaryNavy,
        onPrimary: AppColors.textOnNavy,
        secondary: AppColors.accentTurquoise,
        onSecondary: AppColors.primaryNavy,
        secondaryContainer: AppColors.accentTurquoiseSurface,
        onSecondaryContainer: AppColors.primaryNavy,
        surface: AppColors.cardSurface,
        onSurface: AppColors.textPrimary,
        onSurfaceVariant: AppColors.textSecondary,
        error: AppColors.errorRed,
        onError: AppColors.primaryNavy,
        errorContainer: AppColors.errorSurface,
        onErrorContainer: errorText,
      ),
      appBarTheme: const AppBarThemeData(
        backgroundColor: AppColors.primaryNavy,
        foregroundColor: AppColors.textOnNavy,
        centerTitle: false,
        elevation: 0,
      ),
      cardTheme: const CardThemeData(
        color: AppColors.cardSurface,
        elevation: AppDimensions.cardElevation,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(
            Radius.circular(AppDimensions.radiusMD),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: AppColors.cardSurface,
        border: inputBorder.copyWith(
          borderSide: const BorderSide(color: AppColors.dividerBorder),
        ),
        enabledBorder: inputBorder.copyWith(
          borderSide: const BorderSide(color: AppColors.textSecondary),
        ),
        disabledBorder: inputBorder.copyWith(
          borderSide: const BorderSide(color: AppColors.dividerBorder),
        ),
        focusedBorder: inputBorder.copyWith(
          borderSide: const BorderSide(color: focusTurquoise, width: 2),
        ),
        errorBorder: inputBorder.copyWith(
          borderSide: const BorderSide(color: AppColors.errorRed),
        ),
        focusedErrorBorder: inputBorder.copyWith(
          borderSide: const BorderSide(color: AppColors.errorRed, width: 2),
        ),
        errorStyle: const TextStyle(color: errorText),
        floatingLabelStyle: const WidgetStateTextStyle.fromMap({
          WidgetState.error: TextStyle(color: errorText),
          WidgetState.focused: TextStyle(color: AppColors.primaryNavy),
          WidgetState.any: TextStyle(color: AppColors.textSecondary),
        }),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(
            double.infinity,
            AppDimensions.primaryButtonHeight,
          ),
          backgroundColor: AppColors.primaryNavy,
          foregroundColor: AppColors.textOnNavy,
          shape: const RoundedRectangleBorder(borderRadius: controlRadius),
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.cardSurface,
        selectedItemColor: AppColors.primaryNavy,
        unselectedItemColor: AppColors.textSecondary,
        selectedLabelStyle: TextStyle(fontWeight: FontWeight.w600),
        type: BottomNavigationBarType.fixed,
      ),
      chipTheme: const ChipThemeData(
        backgroundColor: AppColors.elevatedSurface,
        selectedColor: AppColors.accentTurquoiseSurface,
        labelStyle: TextStyle(color: AppColors.primaryNavy),
        checkmarkColor: AppColors.primaryNavy,
        shape: StadiumBorder(),
      ),
    );
  }
}
