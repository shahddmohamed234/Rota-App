/*
 * ============================================================================
 * FILE: lib/core/widgets/rota_wave_header.dart
 * OWNER: Developer 2 (UI/UX & Design Lead)
 * PHASE: Phase 1 — Core Services, DTOs, Utils, Shared Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Renders ROTA's signature curved Dark Navy Blue & Turquoise wave header at the
 * top of authentication screens, feature hubs, and detail pages.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/constants/app_colors.dart`
 * - `lib/core/constants/app_dimensions.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - UI Identity Constraint: Establishes the Dark Navy Blue and Turquoise brand
 *   identity with a custom bezier wave clipper (`ClipPath`).
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class RotaWaveHeader extends StatelessWidget`:
 *    - Properties:
 *      - `final String title;`
 *      - `final String? subtitle;`
 *      - `final Widget? trailing;`
 *      - `final bool showBackButton;`
 *      - `final VoidCallback? onBackPressed;`
 *      - `final double height;` (defaults to `AppDimensions.waveHeaderHeight`)
 *      - `final Widget? bottomChild;` (e.g., embedded search bar on Home/Courses)
 * 2. Create `class _RotaWaveClipper extends CustomClipper<Path>`:
 *    - Draws a smooth quadratic bezier curve along the bottom edge of the Navy
 *      gradient container with a Turquoise accent wave overlay.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `_RotaWaveClipper` extending `CustomClipper<Path>`.
 * - [ ] Implement `RotaWaveHeader` with optional back button, title, subtitle, trailing action, and `bottomChild`.
 * ============================================================================
 */

import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_dimensions.dart';

class RotaWaveHeader extends StatelessWidget {
  const RotaWaveHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
    this.showBackButton = false,
    this.onBackPressed,
    this.height = AppDimensions.waveHeaderHeight,
    this.bottomChild,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;
  final bool showBackButton;
  final VoidCallback? onBackPressed;
  final double height;
  final Widget? bottomChild;

  static const double _compactMinHeight = 116;
  static const double _outerWaveDepth = 12;
  static const double _innerWaveDepth = 16;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final description = subtitle;
    final action = trailing;
    final footer = bottomChild;
    final navigator = showBackButton ? Navigator.maybeOf(context) : null;
    final canPop =
        showBackButton &&
        (ModalRoute.of(context)?.canPop ?? navigator?.canPop() ?? false);
    final effectiveMinHeight = height == AppDimensions.waveHeaderHeight
        ? _compactMinHeight
        : height;

    return SingleChildScrollView(
      primary: false,
      child: Stack(
        children: [
          const Positioned.fill(
            child: ExcludeSemantics(
              child: ClipPath(
                clipper: _RotaWaveClipper(_outerWaveDepth),
                child: ColoredBox(color: AppColors.accentTurquoise),
              ),
            ),
          ),
          const Positioned.fill(
            child: ExcludeSemantics(
              child: ClipPath(
                clipper: _RotaWaveClipper(_innerWaveDepth),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppColors.primaryNavy,
                        AppColors.primaryNavyLight,
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          ConstrainedBox(
            constraints: BoxConstraints(minHeight: effectiveMinHeight),
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppDimensions.pageHorizontalPadding,
                AppDimensions.spaceMD,
                AppDimensions.pageHorizontalPadding,
                AppDimensions.spaceLG + AppDimensions.spaceXS,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      if (showBackButton) ...[
                        IconButton(
                          color: AppColors.textOnNavy,
                          disabledColor: AppColors.textOnNavy.withValues(
                            alpha: 0.45,
                          ),
                          tooltip: MaterialLocalizations.of(
                            context,
                          ).backButtonTooltip,
                          onPressed:
                              onBackPressed ??
                              (canPop ? () => navigator?.maybePop() : null),
                          style: IconButton.styleFrom(
                            backgroundColor: AppColors.textOnNavy.withValues(
                              alpha: 0.12,
                            ),
                            side: BorderSide(
                              color: AppColors.textOnNavy.withValues(
                                alpha: 0.14,
                              ),
                            ),
                            shape: const RoundedRectangleBorder(
                              borderRadius: BorderRadius.all(
                                Radius.circular(12),
                              ),
                            ),
                            minimumSize: const Size(42, 42),
                            tapTargetSize: MaterialTapTargetSize.padded,
                          ),
                          icon: const BackButtonIcon(),
                        ),
                        const SizedBox(width: AppDimensions.spaceSM),
                      ],
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Semantics(
                              header: true,
                              child: Text(
                                title,
                                style: textTheme.headlineSmall?.copyWith(
                                  color: AppColors.textOnNavy,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: -0.35,
                                  height: 1.2,
                                ),
                              ),
                            ),
                            if (description != null) ...[
                              const SizedBox(height: AppDimensions.spaceXXS),
                              Text(
                                description,
                                style: textTheme.bodyMedium?.copyWith(
                                  color: AppColors.textOnNavy.withValues(
                                    alpha: 0.82,
                                  ),
                                  height: 1.35,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      if (action != null) ...[
                        const SizedBox(width: AppDimensions.spaceXS),
                        action,
                      ],
                    ],
                  ),
                  if (footer != null) ...[
                    const SizedBox(height: AppDimensions.spaceMD),
                    footer,
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RotaWaveClipper extends CustomClipper<Path> {
  const _RotaWaveClipper(this.depth);

  final double depth;

  @override
  Path getClip(Size size) {
    return Path()
      ..lineTo(0, size.height - depth)
      ..quadraticBezierTo(
        size.width / 2,
        size.height,
        size.width,
        size.height - depth,
      )
      ..lineTo(size.width, 0)
      ..close();
  }

  @override
  bool shouldReclip(_RotaWaveClipper oldClipper) => depth != oldClipper.depth;
}
