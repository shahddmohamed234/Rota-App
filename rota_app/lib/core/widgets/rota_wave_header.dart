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

    return SingleChildScrollView(
      primary: false,
      child: Stack(
        children: [
          const Positioned.fill(
            child: ExcludeSemantics(
              child: ClipPath(
                clipper: _RotaWaveClipper(AppDimensions.spaceXS),
                child: ColoredBox(color: AppColors.accentTurquoise),
              ),
            ),
          ),
          Positioned.fill(
            child: ExcludeSemantics(
              child: ClipPath(
                clipper: const _RotaWaveClipper(AppDimensions.spaceLG),
                child: DecoratedBox(
                  decoration: const BoxDecoration(
                    gradient: AppColors.navyTurquoiseGradient,
                  ),
                  // Keep white content legible near the turquoise gradient stop.
                  child: ColoredBox(
                    color: AppColors.primaryNavy.withValues(alpha: 0.65),
                  ),
                ),
              ),
            ),
          ),
          ConstrainedBox(
            constraints: BoxConstraints(minHeight: height),
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppDimensions.pageHorizontalPadding,
                AppDimensions.spaceMD,
                AppDimensions.pageHorizontalPadding,
                AppDimensions.spaceXXL,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (showBackButton)
                        IconButton(
                          color: AppColors.textOnNavy,
                          disabledColor: AppColors.accentTurquoiseLight,
                          tooltip: MaterialLocalizations.of(context)
                              .backButtonTooltip,
                          onPressed:
                              onBackPressed ??
                              (canPop ? () => navigator?.maybePop() : null),
                          icon: const BackButtonIcon(),
                        ),
                      Expanded(
                        child: Semantics(
                          header: true,
                          child: Text(
                            title,
                            style: textTheme.headlineSmall?.copyWith(
                              color: AppColors.textOnNavy,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (description != null) ...[
                    const SizedBox(height: AppDimensions.spaceXS),
                    Text(
                      description,
                      style: textTheme.bodyMedium?.copyWith(
                        color: AppColors.textOnNavy,
                      ),
                    ),
                  ],
                  if (action != null) ...[
                    const SizedBox(height: AppDimensions.spaceSM),
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: action,
                    ),
                  ],
                  if (footer != null) ...[
                    const SizedBox(height: AppDimensions.spaceSM),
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
