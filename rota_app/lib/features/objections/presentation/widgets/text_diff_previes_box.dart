/*
 * ============================================================================
 * FILE: lib/features/objections/presentation/widgets/text_diff_previes_box.dart
 * OWNER: Developer 2 (UI/UX & Design Lead)
 * PHASE: Phase 2 — Local Data Layer, Cubits, Feature Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Renders the visual side-by-side / stacked red-vs-green OCR text diff preview
 * card on `ObjectionReviewDetailPage` and `SubmitObjectionPage`, showing the
 * erroneous OCR snippet in red (`AppColors.diffRemovedBg`), the proposed
 * correction in green (`AppColors.diffAddedBg`), and surrounding note context
 * computed via `TextPatchHelper.buildDiffPreview`.
 * (Note: Keep exact filename `text_diff_previes_box.dart` as committed in repo.)
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/constants/app_colors.dart`
 * - `lib/core/constants/app_dimensions.dart`
 * - `lib/core/utils/text_patch_helper.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 4 (Human-in-the-Loop OCR Objections & Automatic Patch Preview):
 *   Shows the Note Owner and reviewers the exact before-and-after effect that
 *   approving the objection will have on the note's searchable `ocrText`.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class TextDiffPreviewBox extends StatelessWidget`:
 *    - Properties:
 *      - `final String fullNoteOcrText;`
 *      - `final String erroneousSnippet;`
 *      - `final String proposedCorrection;`
 *      - `final bool isAlreadyPatched;`
 * 2. Layout:
 *    - Rounded card with header `"OCR Patch Diff Comparison"`.
 *    - Block 1 ("Erroneous OCR Snippet — Before"): red background (`AppColors.diffRemovedBg`), minus icon (`Icons.remove_circle_outline`), strikethrough monospace/serif text of `erroneousSnippet`.
 *    - Block 2 ("Proposed Correction — After Patch"): green background (`AppColors.diffAddedBg`), plus icon (`Icons.add_circle_outline`), bold green text of `proposedCorrection`.
 *    - Block 3 ("In-Context Note OCR Preview"): uses `TextPatchHelper.buildDiffPreview(...)` to render `RichText` showing surrounding paragraph text with the highlighted replacement inline.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [x] Implement `TextDiffPreviewBox` rendering Before (red), After (green), and in-context `RichText` preview.
 * ============================================================================
 */

import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/utils/text_patch_helper.dart';
import '../../../../core/utils/validators.dart';

enum TextDiffMatchingMode {
  /// Uses the trimmed snippets and exact matching required by submission.
  exact,

  /// Uses the patch helper's exact-first matching for existing objections.
  normalized,
}

class TextDiffPreviewBox extends StatelessWidget {
  const TextDiffPreviewBox({
    super.key,
    required this.fullNoteOcrText,
    required this.erroneousSnippet,
    required this.proposedCorrection,
    required this.isAlreadyPatched,
    this.matchingMode = TextDiffMatchingMode.normalized,
  });

  final String fullNoteOcrText;
  final String erroneousSnippet;
  final String proposedCorrection;
  final bool isAlreadyPatched;
  final TextDiffMatchingMode matchingMode;

  static const Color _accentTeal = Color(0xFF007A91);
  static const Color _removedText = Color(0xFF991B1B);
  static const Color _addedText = Color(0xFF065F46);

  @override
  Widget build(BuildContext context) {
    final trimInputs =
        !isAlreadyPatched && matchingMode == TextDiffMatchingMode.exact;
    final beforeText = trimInputs ? erroneousSnippet.trim() : erroneousSnippet;
    final afterText = trimInputs
        ? proposedCorrection.trim()
        : proposedCorrection;
    final textTheme = Theme.of(context).textTheme;
    final heading = textTheme.titleMedium?.copyWith(
      fontSize: 15.5,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.25,
      color: AppColors.textPrimary,
    );
    final before = _SnippetSection(
      label: 'Erroneous OCR Snippet — Before',
      snippet: beforeText,
      icon: Icons.remove_circle_outline,
      background: AppColors.diffRemovedBg.withValues(alpha: 0.55),
      accentColor: _removedText,
      snippetStyle: const TextStyle(
        fontFamily: 'monospace',
        decoration: TextDecoration.lineThrough,
        decorationColor: _removedText,
        height: 1.42,
      ),
    );
    final after = _SnippetSection(
      label: isAlreadyPatched
          ? 'Submitted Correction — After'
          : 'Proposed Correction — After Patch',
      snippet: afterText,
      icon: Icons.add_circle_outline,
      background: AppColors.diffAddedBg.withValues(alpha: 0.55),
      accentColor: _addedText,
      snippetStyle: const TextStyle(
        fontWeight: FontWeight.w600,
        height: 1.42,
      ),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const ExcludeSemantics(
              child: Icon(
                Icons.compare_arrows_rounded,
                size: 17,
                color: _accentTeal,
              ),
            ),
            const SizedBox(width: 7),
            Expanded(
              child: Semantics(
                header: true,
                child: Text('OCR Patch Diff Comparison', style: heading),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Card(
          margin: EdgeInsets.zero,
          color: AppColors.cardSurface,
          surfaceTintColor: Colors.transparent,
          clipBehavior: Clip.antiAlias,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(
              Radius.circular(AppDimensions.radiusMD),
            ),
            side: BorderSide(color: AppColors.dividerBorder),
          ),
          child: SelectionArea(
            child: DefaultTextStyle.merge(
              style: textTheme.bodyMedium?.copyWith(
                color: AppColors.textPrimary,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final scale =
                          MediaQuery.textScalerOf(context).scale(14) / 14;
                      if (constraints.hasBoundedWidth &&
                          constraints.maxWidth >= 520 * scale) {
                        return IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(child: before),
                              const VerticalDivider(
                                width: 1,
                                thickness: 1,
                                color: AppColors.dividerBorder,
                              ),
                              Expanded(child: after),
                            ],
                          ),
                        );
                      }
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          before,
                          const Divider(
                            height: 1,
                            thickness: 1,
                            color: AppColors.dividerBorder,
                          ),
                          after,
                        ],
                      );
                    },
                  ),
                  const Divider(
                    height: 1,
                    thickness: 1,
                    color: AppColors.dividerBorder,
                  ),
                  Padding(
                    padding: const EdgeInsets.all(13),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'In-Context Note OCR Preview',
                          style: textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppColors.textSecondary,
                            letterSpacing: 0.15,
                          ),
                        ),
                        const SizedBox(height: 6),
                        _buildContextPreview(context, beforeText, afterText),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildContextPreview(
    BuildContext context,
    String beforeText,
    String afterText,
  ) {
    final mutedStyle = Theme.of(context).textTheme.bodySmall?.copyWith(
      color: AppColors.textSecondary,
      height: 1.45,
    );

    if (isAlreadyPatched) {
      return Text(
        'This objection has been patched. Historical OCR context is unavailable.',
        style: mutedStyle,
      );
    }
    if (beforeText.trim().isEmpty || afterText.trim().isEmpty) {
      return Text(
        'Enter both snippets to preview the correction.',
        style: mutedStyle,
      );
    }

    final exact = matchingMode == TextDiffMatchingMode.exact;
    if (exact) {
      final error =
          Validators.validateErroneousSnippet(
            beforeText,
            fullNoteOcrText: fullNoteOcrText,
          ) ??
          Validators.validateProposedCorrection(
            afterText,
            erroneousSnippet: beforeText,
          );
      if (error != null) return Text(error, style: mutedStyle);
    }

    // Exact mode reaches the helper only after an exact match is confirmed.
    final preview = TextPatchHelper.buildDiffPreview(
      fullOcrText: fullNoteOcrText,
      erroneousSnippet: beforeText,
      proposedCorrection: afterText,
    );

    // The helper's unmatched result has no context on either side. A real
    // match can also have no context when it covers the entire note.
    if (preview.prefix.isEmpty &&
        preview.suffix.isEmpty &&
        preview.matchedErroneous != fullNoteOcrText) {
      return Text(
        'The erroneous snippet was not found in the current OCR text.',
        style: mutedStyle,
      );
    }

    final replacement = preview.proposedCorrection.characters.take(
      _previewLimit + 1,
    );
    final truncated = replacement.length > _previewLimit;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 5,
      children: [
        Text(
          exact
              ? 'Preview shows the first exact match.'
              : 'One replacement is previewed. The first exact match takes priority.',
          style: mutedStyle?.copyWith(color: AppColors.textMuted),
        ),
        Text.rich(
          TextSpan(
            style: const TextStyle(
              fontSize: 13.5,
              height: 1.5,
              color: AppColors.textPrimary,
            ),
            children: [
              TextSpan(text: preview.prefix),
              TextSpan(
                text: truncated
                    ? '${replacement.take(_previewLimit)}…'
                    : replacement.toString(),
                style: const TextStyle(
                  color: _addedText,
                  backgroundColor: AppColors.diffAddedBg,
                  fontWeight: FontWeight.w700,
                ),
              ),
              TextSpan(text: preview.suffix),
            ],
          ),
        ),
        if (truncated)
          Text(
            'In-context preview truncated.',
            style: mutedStyle?.copyWith(color: AppColors.textMuted),
          ),
      ],
    );
  }
}

const _previewLimit = 240;

class _SnippetSection extends StatelessWidget {
  const _SnippetSection({
    required this.label,
    required this.snippet,
    required this.icon,
    required this.background,
    required this.accentColor,
    required this.snippetStyle,
  });

  final String label;
  final String snippet;
  final IconData icon;
  final Color background;
  final Color accentColor;
  final TextStyle snippetStyle;

  @override
  Widget build(BuildContext context) {
    final excerpt = snippet.characters.take(_previewLimit + 1);
    final truncated = excerpt.length > _previewLimit;
    final textTheme = Theme.of(context).textTheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        border: Border(left: BorderSide(color: accentColor, width: 3)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 11),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 5,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              spacing: 6,
              children: [
                ExcludeSemantics(
                  child: Icon(icon, size: 15, color: accentColor),
                ),
                Expanded(
                  child: Text(
                    label,
                    style: textTheme.labelMedium?.copyWith(
                      color: accentColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            if (snippet.trim().isEmpty)
              Text(
                'No snippet provided.',
                style: textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                ),
              )
            else
              Text(
                truncated ? '${excerpt.take(_previewLimit)}…' : snippet,
                style: snippetStyle.copyWith(
                  fontSize: 13.5,
                  color: AppColors.textPrimary,
                ),
              ),
            if (truncated)
              Text(
                'Snippet preview truncated.',
                style: textTheme.labelSmall?.copyWith(
                  color: AppColors.textMuted,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
