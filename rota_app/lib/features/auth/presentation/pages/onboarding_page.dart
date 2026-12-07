/*
 * ============================================================================
 * FILE: lib/features/auth/presentation/pages/onboarding_page.dart
 * OWNER: Developer 6 (Feature Screens & QA Lead)
 * PHASE: Phase 3 — Screens & App Wiring
 * ============================================================================
 *
 * PURPOSE:
 * 3-slide interactive onboarding carousel introducing first-time students to
 * ROTA's `.edu` community gate, On-Device ML Kit OCR + English Filter, and
 * Human-in-the-Loop OCR Objections before directing them to `LoginPage` or
 * `SignupPage`.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/constants/app_colors.dart`
 * - `lib/core/constants/app_dimensions.dart`
 * - `lib/core/router/route_names.dart`
 * - `lib/core/services/local_perferences_service.dart`
 * - `lib/core/widgets/rota_primary_button.dart`
 * - `lib/core/widgets/rota_wave_header.dart`
 * - `lib/features/auth/presentation/widgets/onboarding_slide_card.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 1 (No Guest Access): Does NOT provide any "Continue as Guest" button.
 *   Completing onboarding marks `isOnboarded = true` and navigates strictly to
 *   `LoginPage` or `SignupPage`.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class OnboardingPage extends StatefulWidget`:
 *    - Uses `PageController _pageController` and `int _currentIndex = 0`.
 *    - Defines 3 `OnboardingSlideData` items:
 *      1. `"Verified .edu Campus Network"` (Rule 1)
 *      2. `"On-Device OCR & English Filter Gate"` (Rules 2 & 3)
 *      3. `"Collaborative OCR Objections"` (Rule 4)
 * 2. Actions:
 *    - `"Next"` / `"Get Started with .edu Email"` (`RotaPrimaryButton`): advances
 *      slide or sets `await sl<LocalPreferencesService>().setOnboarded(true)`
 *      and calls `context.go(RouteNames.loginPath)`.
 *    - `"Skip"` button in header: marks onboarded and navigates to `RouteNames.loginPath`.
 *    - Dispose `_pageController` in `dispose()`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement 3-slide `PageView` using `OnboardingSlideCard` and dot indicators.
 * - [ ] Persist `isOnboarded = true` and navigate to `RouteNames.loginPath` with zero guest bypass option.
 * ============================================================================
 */

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/services/local_perferences_service.dart';
import '../../../../core/widgets/rota_primary_button.dart';
import '../widgets/onboarding_slide_card.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;
  bool _isCompleting = false;

  static const _slides = [
    OnboardingSlideData(
      icon: Icons.school_outlined,
      badgeText: 'Verified Students',
      title: 'Verified .edu Campus Network',
      description:
          'Join a trusted student community using your university '
          '.edu or .edu.tr email address.',
    ),
    OnboardingSlideData(
      icon: Icons.document_scanner_outlined,
      badgeText: 'OCR & English Filter',
      title: 'On-Device OCR & English Filter Gate',
      description:
          'Upload handwritten images or PDF lecture notes up to '
          '20 MB. On-device OCR extracts text and verifies English content.',
    ),
    OnboardingSlideData(
      icon: Icons.fact_check_outlined,
      badgeText: 'Collaborative Review',
      title: 'Collaborative OCR Objections',
      description:
          'Suggest corrections to extracted OCR text. Only the note '
          'owner can approve or reject an objection.',
    ),
  ];

  Future<void> _completeOnboarding() async {
    if (_isCompleting) return;

    setState(() => _isCompleting = true);

    try {
      final preferences = sl<LocalPreferencesService>();
      final saved = await preferences.setOnboarded(true);

      if (!mounted) return;

      if (!saved) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Unable to save onboarding progress. Please try again.',
            ),
          ),
        );
        return;
      }

      context.go(RouteNames.loginPath);
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to complete onboarding. Please try again.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isCompleting = false);
      }
    }
  }

  Future<void> _nextSlide() async {
    if (_isCompleting) return;

    if (_currentIndex == _slides.length - 1) {
      await _completeOnboarding();
      return;
    }

    await _pageController.nextPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isLastSlide = _currentIndex == _slides.length - 1;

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
                  Container(
                    width: 34,
                    height: 34,
                    decoration: const BoxDecoration(
                      color: AppColors.primaryNavy,
                      borderRadius: BorderRadius.all(Radius.circular(10)),
                    ),
                    child: const Icon(
                      Icons.explore_outlined,
                      size: 18,
                      color: AppColors.accentTurquoise,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Welcome to ROTA',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.25,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          'Student Notes System',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodySmall?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: _isCompleting ? null : _completeOnboarding,
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.textSecondary,
                    ),
                    child: const Text('Skip'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _slides.length,
                physics: _isCompleting
                    ? const NeverScrollableScrollPhysics()
                    : null,
                onPageChanged: (index) {
                  setState(() => _currentIndex = index);
                },
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimensions.pageHorizontalPadding,
                      vertical: AppDimensions.spaceLG,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 440),
                        child: OnboardingSlideCard(slide: _slides[index]),
                      ),
                    ),
                  );
                },
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                _slides.length,
                (index) => AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: _currentIndex == index ? 24 : 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: _currentIndex == index
                        ? AppColors.primaryNavy
                        : AppColors.dividerBorder,
                    borderRadius: const BorderRadius.all(
                      Radius.circular(AppDimensions.radiusPill),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppDimensions.pageHorizontalPadding,
                AppDimensions.spaceMD,
                AppDimensions.pageHorizontalPadding,
                AppDimensions.spaceLG,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: RotaPrimaryButton(
                  label: isLastSlide ? 'Get Started with .edu Email' : 'Next',
                  isLoading: _isCompleting,
                  onPressed: _isCompleting ? null : _nextSlide,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
