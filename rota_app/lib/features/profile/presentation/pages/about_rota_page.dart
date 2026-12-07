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

import 'package:flutter/material.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';

class AboutRotaPage extends StatelessWidget {
  const AboutRotaPage({super.key});

  static const Color _accentTeal = Color(0xFF007A91);

  static const _techStack = [
    'Hive NoSQL',
    'SharedPreferences',
    'Clean Architecture',
    'flutter_bloc Cubit',
    'go_router',
    'pdfx',
    'Google ML Kit OCR',
    'Google ML Kit Language ID',
  ];

  Widget _buildSection(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      margin: EdgeInsets.zero,
      color: AppColors.cardSurface,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(AppDimensions.radiusMD)),
        side: BorderSide(color: AppColors.dividerBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.spaceMD),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: const BoxDecoration(
                    color: AppColors.accentTurquoiseSurface,
                    borderRadius: BorderRadius.all(Radius.circular(10)),
                  ),
                  child: Icon(icon, size: 19, color: _accentTeal),
                ),
                const SizedBox(width: AppDimensions.spaceSM),
                Expanded(
                  child: Text(
                    title,
                    style: textTheme.titleMedium?.copyWith(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.25,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            child,
          ],
        ),
      ),
    );
  }

  Widget _buildRule(
    BuildContext context, {
    required int number,
    required String title,
    required String description,
  }) {
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppDimensions.spaceSM),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: AppColors.primaryNavy,
              borderRadius: BorderRadius.all(Radius.circular(8)),
            ),
            child: Text(
              '$number',
              style: textTheme.labelMedium?.copyWith(
                color: AppColors.textOnNavy,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: AppDimensions.spaceSM),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: textTheme.bodySmall?.copyWith(
                    fontSize: 13,
                    height: 1.48,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildArchitectureCard(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return _buildSection(
      context,
      title: 'Mission & Offline-First Architecture',
      icon: Icons.architecture_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'ROTA is designed to help university students share, search and '
            'collaboratively improve verified English lecture notes through an '
            'offline-first academic platform.',
            style: textTheme.bodyMedium?.copyWith(
              height: 1.5,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppDimensions.spaceMD),
          Text(
            'TECHNICAL ARCHITECTURE',
            style: textTheme.labelSmall?.copyWith(
              color: AppColors.textMuted,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.7,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: AppDimensions.spaceXS,
            runSpacing: AppDimensions.spaceXS,
            children: [
              for (final item in _techStack)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: const BoxDecoration(
                    color: AppColors.scaffoldBackground,
                    borderRadius: BorderRadius.all(Radius.circular(8)),
                    border: Border.fromBorderSide(
                      BorderSide(color: AppColors.dividerBorder),
                    ),
                  ),
                  child: Text(
                    item,
                    style: textTheme.labelSmall?.copyWith(
                      fontSize: 12,
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppDimensions.spaceMD),
          Text(
            'The architecture separates presentation, domain and data layers, '
            'with local storage and on-device OCR and language identification.',
            style: textTheme.bodySmall?.copyWith(
              fontSize: 13,
              height: 1.5,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBusinessRulesCard(BuildContext context) {
    return _buildSection(
      context,
      title: '5 Core Academic & AI Rules',
      icon: Icons.rule_outlined,
      child: Column(
        children: [
          _buildRule(
            context,
            number: 1,
            title: '.edu / .edu.tr Domain Gate, SHA-256 & No Guest Access',
            description:
                'Access is restricted to eligible university email accounts. '
                'The project specifies local SHA-256 password hashing and no '
                'guest access.',
          ),
          const Divider(height: 1, color: AppColors.dividerBorder),
          _buildRule(
            context,
            number: 2,
            title: 'Handwritten Images & PDF (pdfx)',
            description:
                'Supports handwritten JPG, JPEG and PNG images and PDF '
                'documents up to '
                '${AppConfig.maxUploadFileSizeMB.toStringAsFixed(0)} MB.',
          ),
          const Divider(height: 1, color: AppColors.dividerBorder),
          _buildRule(
            context,
            number: 3,
            title: 'On-Device Google ML Kit English Language Filter Gate',
            description:
                'Extracted OCR text must pass the English language '
                'verification gate before publication.',
          ),
          const Divider(height: 1, color: AppColors.dividerBorder),
          _buildRule(
            context,
            number: 4,
            title:
                'Human-in-the-Loop OCR Objections & Note Owner Approval Patching',
            description:
                'Students can report erroneous OCR text. Only the eligible '
                'Note Owner can approve a correction and patch the stored OCR '
                'text. The Demo Account Switcher supports evaluation of this '
                'workflow.',
          ),
          const Divider(height: 1, color: AppColors.dividerBorder),
          _buildRule(
            context,
            number: 5,
            title: 'Single Source of Truth & Clean Layer Isolation',
            description:
                'Hive provides the local source of truth for academic records. '
                'Clean Architecture maintains separation between presentation, '
                'domain and data layers.',
          ),
        ],
      ),
    );
  }

  Widget _buildDeliveryCard(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return _buildSection(
      context,
      title: 'Delivery Target: ${AppConfig.deliveryTarget}',
      icon: Icons.calendar_today_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppConfig.appFullTitle,
            style: textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Application Version: ${AppConfig.appVersion}',
            style: textTheme.bodySmall?.copyWith(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Student Notes System - Academic Project',
            style: textTheme.bodySmall?.copyWith(
              fontSize: 13,
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final navigator = Navigator.maybeOf(context);
    final canPop =
        ModalRoute.of(context)?.canPop ?? navigator?.canPop() ?? false;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              decoration: const BoxDecoration(
                color: AppColors.cardSurface,
                border: Border(
                  bottom: BorderSide(color: AppColors.dividerBorder),
                ),
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.pageHorizontalPadding,
                vertical: AppDimensions.spaceSM,
              ),
              child: Row(
                children: [
                  IconButton(
                    tooltip: MaterialLocalizations.of(
                      context,
                    ).backButtonTooltip,
                    onPressed: canPop ? () => navigator?.maybePop() : null,
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.scaffoldBackground,
                      foregroundColor: AppColors.textPrimary,
                      side: const BorderSide(color: AppColors.dividerBorder),
                      shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.all(Radius.circular(11)),
                      ),
                      minimumSize: const Size(40, 40),
                      tapTargetSize: MaterialTapTargetSize.padded,
                    ),
                    icon: const BackButtonIcon(),
                  ),
                  const SizedBox(width: AppDimensions.spaceSM),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Semantics(
                          header: true,
                          child: Text(
                            'About ROTA',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.35,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        Text(
                          '${AppConfig.appFullTitle} • v${AppConfig.appVersion}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodySmall?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.pageHorizontalPadding,
                  vertical: AppDimensions.spaceMD,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 680),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Application Architecture & Business Rules',
                          style: textTheme.titleLarge?.copyWith(
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.35,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'This page describes the intended system architecture and requirements.',
                          style: textTheme.bodySmall?.copyWith(
                            fontSize: 13.5,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: AppDimensions.spaceMD),
                        _buildArchitectureCard(context),
                        const SizedBox(height: 14),
                        _buildBusinessRulesCard(context),
                        const SizedBox(height: 14),
                        _buildDeliveryCard(context),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
