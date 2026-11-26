/*
 * ============================================================================
 * FILE: lib/features/profile/presentation/pages/about_rota_page.dart
 * OWNER: Developer 6 (Feature Screens & QA Lead)
 * PHASE: Phase 3 — Screens & App Wiring
 * ============================================================================
 *
 * PURPOSE:
 * Informational screen detailing ROTA's Clean Architecture design, 100%
 * offline-first Hive + On-Device Google ML Kit pipeline, and the 5 Critical
 * Business Rules enforced across the platform.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/config/app_config.dart`
 * - `lib/core/constants/app_colors.dart`
 * - `lib/core/constants/app_dimensions.dart`
 * - `lib/core/widgets/rota_wave_header.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Documents Rules 1–5 and technical architecture (`Hive`, `SharedPreferences`,
 *   `flutter_bloc` Cubit, `go_router`, `pdfx`, `google_mlkit_text_recognition`,
 *   `google_mlkit_language_id`) for evaluators and students.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class AboutRotaPage extends StatelessWidget`:
 * 2. UI Layout:
 *    - `RotaWaveHeader(title: 'About ROTA', subtitle: '${AppConfig.appFullTitle} • v${AppConfig.appVersion}', showBackButton: true)`
 *    - Card 1: `"Mission & Offline-First Architecture"` (100% local Hive NoSQL + SharedPreferences, Clean Architecture layers).
 *    - Card 2: `"5 Core Academic & AI Rules"`:
 *      - Rule 1: `.edu / .edu.tr Domain Gate, SHA-256 & No Guest Access`
 *      - Rule 2: `Handwritten Images & PDF (pdfx) up to 20 MB`
 *      - Rule 3: `On-Device Google ML Kit English Language Filter Gate`
 *      - Rule 4: `Human-in-the-Loop OCR Objections & Note Owner Approval Patching`
 *      - Rule 5: `Single Source of Truth & Clean Layer Isolation`
 *    - Card 3: `"Delivery Target: ${AppConfig.deliveryTarget}"`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `AboutRotaPage` summarizing ROTA's offline architecture and 5 business rules.
 * ============================================================================
 */
