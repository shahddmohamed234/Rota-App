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
      color: AppColors.textPrimary,
    );
    final before = _SnippetPanel(
      label: 'Erroneous OCR Snippet — Before',
      snippet: beforeText,
      icon: Icons.remove_circle_outline,
      background: AppColors.diffRemovedBg,
      snippetStyle: const TextStyle(
        fontFamily: 'monospace',
        decoration: TextDecoration.lineThrough,
      ),
    );
    final after = _SnippetPanel(
      label: isAlreadyPatched
          ? 'Submitted Correction — After'
          : 'Proposed Correction — After Patch',
      snippet: afterText,
      icon: Icons.add_circle_outline,
      background: AppColors.diffAddedBg,
      snippetStyle: const TextStyle(fontWeight: FontWeight.bold),
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.spaceMD),
        child: SelectionArea(
          child: DefaultTextStyle.merge(
            style: textTheme.bodyMedium?.copyWith(color: AppColors.textPrimary),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppDimensions.spaceSM,
              children: [
                Semantics(
                  header: true,
                  child: Text('OCR Patch Diff Comparison', style: heading),
                ),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final scale =
                        MediaQuery.textScalerOf(context).scale(14) / 14;
                    if (constraints.hasBoundedWidth &&
                        constraints.maxWidth >= 480 * scale) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: AppDimensions.spaceSM,
                        children: [
                          Expanded(child: before),
                          Expanded(child: after),
                        ],
                      );
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: AppDimensions.spaceSM,
                      children: [before, after],
                    );
                  },
                ),
                Text('In-Context Note OCR Preview', style: heading),
                _buildContextPreview(beforeText, afterText),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContextPreview(String beforeText, String afterText) {
    if (isAlreadyPatched) {
      return const Text(
        'This objection has been patched. Historical OCR context is unavailable.',
      );
    }
    if (beforeText.trim().isEmpty || afterText.trim().isEmpty) {
      return const Text('Enter both snippets to preview the correction.');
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
      if (error != null) return Text(error);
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
      return const Text(
        'The erroneous snippet was not found in the current OCR text.',
      );
    }

    final replacement = preview.proposedCorrection.characters.take(
      _previewLimit + 1,
    );
    final truncated = replacement.length > _previewLimit;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppDimensions.spaceXS,
      children: [
        Text(
          exact ? 'Preview shows the first exact match.' : 'One replacement is previewed. The first exact match takes priority.',
        ),
        Text.rich(
          TextSpan(
            children: [
              TextSpan(text: preview.prefix),
              TextSpan(
                text: truncated
                    ? '${replacement.take(_previewLimit)}…'
                    : replacement.toString(),
                style: const TextStyle(
                  backgroundColor: AppColors.diffAddedBg,
                  fontWeight: FontWeight.bold,
                ),
              ),
              TextSpan(text: preview.suffix),
            ],
          ),
        ),
        if (truncated) const Text('In-context preview truncated.'),
      ],
    );
  }
}

const _previewLimit = 240;

class _SnippetPanel extends StatelessWidget {
  const _SnippetPanel({
    required this.label,
    required this.snippet,
    required this.icon,
    required this.background,
    required this.snippetStyle,
  });

  final String label;
  final String snippet;
  final IconData icon;
  final Color background;
  final TextStyle snippetStyle;

  @override
  Widget build(BuildContext context) {
    final excerpt = snippet.characters.take(_previewLimit + 1);
    final truncated = excerpt.length > _previewLimit;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppDimensions.radiusSM),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.spaceSM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppDimensions.spaceXS,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppDimensions.spaceXS,
              children: [
                ExcludeSemantics(
                  child: Icon(
                    icon,
                    size: AppDimensions.iconSM,
                    color: AppColors.textPrimary,
                  ),
                ),
                Expanded(
                  child: Text(
                    label,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            if (snippet.trim().isEmpty)
              const Text('No snippet provided.')
            else
              Text(
                truncated ? '${excerpt.take(_previewLimit)}…' : snippet,
                style: snippetStyle,
              ),
            if (truncated) const Text('Snippet preview truncated.'),
          ],
        ),
      ),
    );
  }
}
