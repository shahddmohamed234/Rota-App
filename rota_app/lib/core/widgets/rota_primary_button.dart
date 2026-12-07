/*
 * ============================================================================
 * FILE: lib/core/widgets/rota_primary_button.dart
 * OWNER: Developer 2 (UI/UX & Design Lead)
 * PHASE: Phase 1 — Core Services, DTOs, Utils, Shared Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Reusable primary and secondary CTA button widget supporting loading spinners,
 * prefix icons, disabled states, and semantic color variants (Navy primary,
 * Turquoise accent, Green approve, Red reject/danger).
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/constants/app_colors.dart`
 * - `lib/core/constants/app_dimensions.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - UI Identity Constraint: Standardizes button typography, 52px height,
 *   rounded corners, and Dark Navy Blue / Turquoise colors across all forms,
 *   upload steps, and objection review actions.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class RotaPrimaryButton extends StatelessWidget`:
 *    - Properties:
 *      - `final String label;`
 *      - `final VoidCallback? onPressed;`
 *      - `final bool isLoading;`
 *      - `final bool isOutlined;`
 *      - `final IconData? icon;`
 *      - `final Color? backgroundColor;`
 *      - `final Color? foregroundColor;`
 *      - `final double? width;`
 *      - `final double height;` (defaults to `AppDimensions.primaryButtonHeight`)
 * 2. Behavior:
 *    - When `isLoading == true` or `onPressed == null`, button is disabled.
 *    - When `isLoading == true`, renders a 22x22 `CircularProgressIndicator(strokeWidth: 2.5)`
 *      instead of the text/icon to prevent duplicate form submissions.
 *    - When `isOutlined == true`, renders an `OutlinedButton` with a 1.5px border
 *      in `backgroundColor ?? AppColors.primaryNavy`; otherwise renders an
 *      `ElevatedButton` filled with `backgroundColor ?? AppColors.primaryNavy`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `RotaPrimaryButton` supporting filled, outlined, icon, and loading states.
 * ============================================================================
 */

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../constants/app_colors.dart';
import '../constants/app_dimensions.dart';

class RotaPrimaryButton extends StatelessWidget {
  const RotaPrimaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.isOutlined = false,
    this.icon,
    this.backgroundColor,
    this.foregroundColor,
    this.width,
    this.height = AppDimensions.primaryButtonHeight,
  });

  static const double _spinnerSize = 20;
  static const RoundedRectangleBorder _buttonShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(12)),
  );

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isOutlined;
  final IconData? icon;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final double? width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = backgroundColor ?? AppColors.primaryNavy;
    final foreground =
        foregroundColor ??
        (isOutlined
            ? _outlinedForegroundFor(color, theme)
            : _foregroundOn(color, theme));
    final minimumSize = Size(
      0,
      math.max(height, AppDimensions.primaryButtonHeight),
    );
    final callback = isLoading ? null : onPressed;
    final prefixIcon = icon;
    final buttonShape =
        theme.elevatedButtonTheme.style?.shape?.resolve({}) ?? _buttonShape;
    final content = ConstrainedBox(
      constraints: const BoxConstraints(
        minWidth: _spinnerSize,
        minHeight: _spinnerSize,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (prefixIcon != null) ...[
            ExcludeSemantics(
              child: Icon(prefixIcon, size: AppDimensions.iconSM),
            ),
            const SizedBox(width: AppDimensions.spaceXS),
          ],
          Flexible(
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                letterSpacing: 0.1,
              ),
            ),
          ),
        ],
      ),
    );
    final child = isLoading
        ? Stack(
            alignment: Alignment.center,
            children: [
              // Preserve the resting layout, including wrapped label lines.
              Opacity(opacity: 0, child: content),
              Semantics(
                liveRegion: true,
                label: label,
                value: 'Loading',
                excludeSemantics: true,
                child: const SizedBox.square(
                  dimension: _spinnerSize,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.2,
                    strokeCap: StrokeCap.round,
                    color: AppColors.primaryNavy,
                  ),
                ),
              ),
            ],
          )
        : content;

    final Widget button;
    if (isOutlined) {
      button = OutlinedButton(
        onPressed: callback,
        style:
            OutlinedButton.styleFrom(
              foregroundColor: foreground,
              disabledForegroundColor: AppColors.textMuted,
              minimumSize: minimumSize,
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.pageHorizontalPadding,
                vertical: AppDimensions.spaceSM,
              ),
              tapTargetSize: MaterialTapTargetSize.padded,
              shape: buttonShape,
            ).copyWith(
              side: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.disabled)) {
                  return const BorderSide(
                    color: AppColors.dividerBorder,
                    width: 1.25,
                  );
                }
                return BorderSide(color: color, width: 1.5);
              }),
            ),
        child: child,
      );
    } else {
      button = ElevatedButton(
        onPressed: callback,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: foreground,
          disabledBackgroundColor: isLoading
              ? color.withValues(alpha: 0.14)
              : AppColors.elevatedSurface,
          disabledForegroundColor: AppColors.textMuted,
          elevation: 0,
          shadowColor: Colors.transparent,
          minimumSize: minimumSize,
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.pageHorizontalPadding,
            vertical: AppDimensions.spaceSM,
          ),
          tapTargetSize: MaterialTapTargetSize.padded,
          shape: buttonShape,
        ),
        child: child,
      );
    }

    final explicitWidth = width;
    if (explicitWidth != null && explicitWidth.isFinite) {
      return SizedBox(width: explicitWidth, child: button);
    }
    return _FillAvailableWidth(child: button);
  }

  Color _outlinedForegroundFor(Color accent, ThemeData theme) {
    final surface = theme.colorScheme.surface;
    final surfaceLuminance = surface.computeLuminance();
    final accentLuminance = Color.alphaBlend(accent, surface).computeLuminance();
    final lighter = math.max(surfaceLuminance, accentLuminance);
    final darker = math.min(surfaceLuminance, accentLuminance);
    if ((lighter + 0.05) / (darker + 0.05) >= 4.5) return accent;
    return AppColors.primaryNavy;
  }

  Color _foregroundOn(Color fill, ThemeData theme) {
    final surface = theme.colorScheme.surface;
    final luminance = Color.alphaBlend(fill, surface).computeLuminance();
    final navyLuminance = AppColors.primaryNavy.computeLuminance();

    if (1.05 / (luminance + 0.05) >= 4.5) return AppColors.textOnNavy;
    if ((luminance + 0.05) / (navyLuminance + 0.05) >= 4.5) {
      return AppColors.primaryNavy;
    }
    // Mid-tone fills can fall between the white and navy AA thresholds.
    return Colors.black;
  }
}

// Unlike LayoutBuilder, this wrapper can forward intrinsic measurements while
// still filling the available width during layout.
class _FillAvailableWidth extends SingleChildRenderObjectWidget {
  const _FillAvailableWidth({required Widget super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderFillAvailableWidth();
}

class _RenderFillAvailableWidth extends RenderProxyBox {
  BoxConstraints _childConstraints(BoxConstraints constraints) {
    return constraints.hasBoundedWidth
        ? constraints.tighten(width: constraints.maxWidth)
        : constraints;
  }

  @override
  void performLayout() {
    final box = child;
    if (box == null) {
      size = constraints.smallest;
      return;
    }
    box.layout(_childConstraints(constraints), parentUsesSize: true);
    size = box.size;
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    return child?.getDryLayout(_childConstraints(constraints)) ??
        constraints.smallest;
  }

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) {
    return child?.getDryBaseline(_childConstraints(constraints), baseline);
  }
}
