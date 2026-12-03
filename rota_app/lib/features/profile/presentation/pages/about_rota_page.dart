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
import '../../../../core/widgets/rota_wave_header.dart';

class AboutRotaPage extends StatelessWidget {
  const AboutRotaPage({super.key});

  Widget _buildSection({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Card(
      color: AppColors.cardSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.accentTurquoiseSurface,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    icon,
                    color: AppColors.primaryNavy,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryNavy,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }

  Widget _buildRule({
    required int number,
    required String title,
    required String description,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: AppColors.primaryNavy,
            child: Text(
              '$number',
              style: const TextStyle(
                color: AppColors.textOnNavy,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryNavy,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  description,
                  style: const TextStyle(
                    height: 1.5,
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

  Widget _buildArchitectureCard() {
    return _buildSection(
      title: 'Mission & Offline-First Architecture',
      icon: Icons.architecture_outlined,
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'ROTA is designed to help university students '
            'share, search and collaboratively improve '
            'verified English lecture notes through an '
            'offline-first academic platform.',
            style: TextStyle(
              height: 1.5,
              color: AppColors.textSecondary,
            ),
          ),
          SizedBox(height: 16),
          Text(
            'Technical Architecture',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.primaryNavy,
            ),
          ),
          SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Chip(label: Text('Hive NoSQL')),
              Chip(label: Text('SharedPreferences')),
              Chip(label: Text('Clean Architecture')),
              Chip(label: Text('flutter_bloc Cubit')),
              Chip(label: Text('go_router')),
              Chip(label: Text('pdfx')),
              Chip(label: Text('Google ML Kit OCR')),
              Chip(label: Text('Google ML Kit Language ID')),
            ],
          ),
          SizedBox(height: 16),
          Text(
            'The architecture separates presentation, '
            'domain and data layers, with local storage '
            'and on-device OCR and language identification.',
            style: TextStyle(
              height: 1.5,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBusinessRulesCard() {
    return _buildSection(
      title: '5 Core Academic & AI Rules',
      icon: Icons.rule_outlined,
      child: Column(
        children: [
          _buildRule(
            number: 1,
            title: '.edu / .edu.tr Domain Gate, '
                'SHA-256 & No Guest Access',
            description:
                'Access is restricted to eligible university '
                'email accounts. The project specifies local '
                'SHA-256 password hashing and no guest access.',
          ),
          const Divider(),
          _buildRule(
            number: 2,
            title: 'Handwritten Images & PDF (pdfx)',
            description:
                'Supports handwritten JPG, JPEG and PNG '
                'images and PDF documents up to '
                '${AppConfig.maxUploadFileSizeMB.toStringAsFixed(0)} MB.',
          ),
          const Divider(),
          _buildRule(
            number: 3,
            title: 'On-Device Google ML Kit '
                'English Language Filter Gate',
            description:
                'Extracted OCR text must pass the English '
                'language verification gate before publication.',
          ),
          const Divider(),
          _buildRule(
            number: 4,
            title: 'Human-in-the-Loop OCR Objections '
                '& Note Owner Approval Patching',
            description:
                'Students can report erroneous OCR text. '
                'Only the eligible Note Owner can approve '
                'a correction and patch the stored OCR text. '
                'The Demo Account Switcher supports evaluation '
                'of this workflow.',
          ),
          const Divider(),
          _buildRule(
            number: 5,
            title: 'Single Source of Truth '
                '& Clean Layer Isolation',
            description:
                'Hive provides the local source of truth '
                'for academic records. Clean Architecture '
                'maintains separation between presentation, '
                'domain and data layers.',
          ),
        ],
      ),
    );
  }

  Widget _buildDeliveryCard() {
    return _buildSection(
      title: 'Delivery Target: ${AppConfig.deliveryTarget}',
      icon: Icons.calendar_today_outlined,
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppConfig.appFullTitle,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.primaryNavy,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Application Version: ${AppConfig.appVersion}',
            style: TextStyle(
              color: AppColors.textSecondary,
            ),
          ),
          SizedBox(height: 12),
          Text(
            'Student Notes System - Academic Project',
            style: TextStyle(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              const RotaWaveHeader(
                title: 'About ROTA',
                subtitle:
                    '${AppConfig.appFullTitle} '
                    '• v${AppConfig.appVersion}',
                showBackButton: true,
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Application Architecture & '
                      'Business Rules',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryNavy,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'This page describes the intended '
                      'system architecture and requirements.',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildArchitectureCard(),
                    const SizedBox(height: 16),
                    _buildBusinessRulesCard(),
                    const SizedBox(height: 16),
                    _buildDeliveryCard(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
