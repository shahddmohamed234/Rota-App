/*
 * ============================================================================
 * FILE: lib/core/constants/app_colors.dart
 * OWNER: Developer 2 (UI/UX & Design Lead)
 * PHASE: Phase 0 — Foundation
 * ============================================================================
 *
 * PURPOSE:
 * Defines the official ROTA visual identity color palette featuring Dark Navy
 * Blue, Turquoise, and crisp White surfaces for the clean light theme, plus
 * semantic colors for English filter validation and OCR objection statuses.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - Flutter SDK (`package:flutter/material.dart`)
 *
 * BUSINESS RULES ENFORCED:
 * - UI Identity Constraint: Enforces the clean light theme palette using Dark
 *   Navy Blue, Turquoise, and White without any Karma points or social login
 *   brand colors.
 * - Rule 3 & Rule 4 Visual Semantics: Provides dedicated semantic badge/banner
 *   colors for English Valid (`successGreen`), Not Valid (`errorRed`), and
 *   Objection statuses (`In Review` amber, `Resolved` green, `Rejected` red).
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `abstract final class AppColors` with private constructor `AppColors._()`.
 * 2. Primary & Secondary Brand Palette:
 *    - `static const Color primaryNavy = Color(0xFF0A192F);` (Dark Navy Blue)
 *    - `static const Color primaryNavyLight = Color(0xFF172A45);`
 *    - `static const Color primaryNavyDark = Color(0xFF050D1A);`
 *    - `static const Color accentTurquoise = Color(0xFF00B4D8);` (Vibrant Turquoise)
 *    - `static const Color accentTurquoiseLight = Color(0xFF90E0EF);`
 *    - `static const Color accentTurquoiseSurface = Color(0xFFE0F7FA);`
 * 3. Background & Surface Palette (Clean Light Theme):
 *    - `static const Color scaffoldBackground = Color(0xFFF8FAFC);`
 *    - `static const Color cardSurface = Color(0xFFFFFFFF);`
 *    - `static const Color elevatedSurface = Color(0xFFF1F5F9);`
 *    - `static const Color dividerBorder = Color(0xFFE2E8F0);`
 * 4. Typography Colors:
 *    - `static const Color textPrimary = Color(0xFF0F172A);`
 *    - `static const Color textSecondary = Color(0xFF475569);`
 *    - `static const Color textMuted = Color(0xFF94A3B8);`
 *    - `static const Color textOnNavy = Color(0xFFFFFFFF);`
 * 5. Semantic & Status Colors (English Filter Gate & Objections):
 *    - `static const Color successGreen = Color(0xFF10B981);` (English Valid / Objection Resolved)
 *    - `static const Color successSurface = Color(0xFFD1FAE5);`
 *    - `static const Color warningAmber = Color(0xFFF59E0B);` (Objection In Review)
 *    - `static const Color warningSurface = Color(0xFFFEF3C7);`
 *    - `static const Color errorRed = Color(0xFFEF4444);` (Not Valid Language / Objection Rejected / >20MB Error)
 *    - `static const Color errorSurface = Color(0xFFFEE2E2);`
 *    - `static const Color diffRemovedBg = Color(0xFFFEE2E2);` (Red diff highlight)
 *    - `static const Color diffAddedBg = Color(0xFFD1FAE5);` (Green diff highlight)
 * 6. Gradient Definitions:
 *    - `static const LinearGradient navyTurquoiseGradient` from `primaryNavy` to `primaryNavyLight` with `accentTurquoise` accent for wave headers.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Define `AppColors` class with all brand, surface, text, and semantic `Color` constants.
 * - [ ] Define `navyTurquoiseGradient` for `RotaWaveHeader` and hero banners.
 * - [ ] Verify WCAG AA contrast compliance between `primaryNavy`, `accentTurquoise`, and `cardSurface`.
 * ============================================================================
 */

import 'package:flutter/material.dart';

abstract final class AppColors {
  AppColors._();

  static const Color primaryNavy = Color(0xFF0A192F);
  static const Color primaryNavyLight = Color(0xFF172A45);
  static const Color primaryNavyDark = Color(0xFF050D1A);
  static const Color accentTurquoise = Color(0xFF00B4D8);
  static const Color accentTurquoiseLight = Color(0xFF90E0EF);
  static const Color accentTurquoiseSurface = Color(0xFFE0F7FA);

  static const Color scaffoldBackground = Color(0xFFF8FAFC);
  static const Color cardSurface = Color(0xFFFFFFFF);
  static const Color elevatedSurface = Color(0xFFF1F5F9);
  static const Color dividerBorder = Color(0xFFE2E8F0);

  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF475569);
  static const Color textMuted = Color(0xFF94A3B8);
  static const Color textOnNavy = Color(0xFFFFFFFF);

  static const Color successGreen = Color(0xFF10B981);
  static const Color successSurface = Color(0xFFD1FAE5);
  static const Color warningAmber = Color(0xFFF59E0B);
  static const Color warningSurface = Color(0xFFFEF3C7);
  static const Color errorRed = Color(0xFFEF4444);
  static const Color errorSurface = Color(0xFFFEE2E2);
  static const Color diffRemovedBg = Color(0xFFFEE2E2);
  static const Color diffAddedBg = Color(0xFFD1FAE5);

  static const LinearGradient navyTurquoiseGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryNavy, primaryNavyLight, accentTurquoise],
    stops: [0.0, 0.9, 1.0],
  );
}
