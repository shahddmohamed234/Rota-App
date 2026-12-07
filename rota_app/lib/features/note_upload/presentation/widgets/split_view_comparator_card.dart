/*
 * ============================================================================
 * FILE: lib/features/note_upload/presentation/widgets/split_view_comparator_card.dart
 * OWNER: Developer 2 (UI/UX & Design Lead)
 * PHASE: Phase 2 — Local Data Layer, Cubits, Feature Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Renders the pre-publication Split-View Comparator on `OcrSplitReviewPage`,
 * placing the original Handwritten Image / `pdfx`-rendered PDF pages in the top
 * zoomable pane and an editable `TextFormField` containing the verified English
 * OCR text in the bottom pane so the uploading student can fix any minor OCR
 * artifacts before publishing.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/constants/app_colors.dart`
 * - `lib/core/constants/app_dimensions.dart`
 * - `lib/features/note_upload/domain/entities/ocr_pipeline_result_entity.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 2 & Rule 3: Only accessible after a note passes the English Language
 *   Filter Gate (`LanguageFilterStatus.validEnglish`). Displays the rasterized
 *   PDF pages or handwritten image side-by-side / top-and-bottom with the
 *   editable English OCR text.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class SplitViewComparatorCard extends StatefulWidget`:
 *    - Properties:
 *      - `final OcrPipelineResultEntity pipelineResult;`
 *      - `final TextEditingController ocrTextController;`
 *      - `final ValueChanged<String> onOcrTextChanged;`
 * 2. Layout:
 *    - Top Pane ("Original Source Document / Rendered PDF Page"):
 *      - Page navigation bar (`Page 1 of N`) if `pipelineResult.renderedImagePaths.length > 1`.
 *      - `InteractiveViewer` rendering the local image file (or a rich preview card with file metadata when testing with simulated sample drafts).
 *    - Divider bar with `"Split-View OCR Verification • Edit text below before publishing"`.
 *    - Bottom Pane ("Extracted English OCR Text (Editable)"):
 *      - Multi-line `TextFormField` bound to `ocrTextController` and `onChanged: onOcrTextChanged`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [x] Implement `SplitViewComparatorCard` with zoomable top image/PDF page pane and editable bottom OCR text pane.
 * ============================================================================
 */

import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../domain/entities/ocr_pipeline_result_entity.dart';

class SplitViewComparatorCard extends StatefulWidget {
  const SplitViewComparatorCard({
    super.key,
    required this.pipelineResult,
    required this.ocrTextController,
    required this.onOcrTextChanged,
  });

  final OcrPipelineResultEntity pipelineResult;

  /// The caller initializes and disposes this controller.
  final TextEditingController ocrTextController;
  final ValueChanged<String> onOcrTextChanged;

  @override
  State<SplitViewComparatorCard> createState() =>
      _SplitViewComparatorCardState();
}

class _SplitViewComparatorCardState extends State<SplitViewComparatorCard> {
  static const _maxScale = 5.0;
  static const _editorLabel = 'Extracted English OCR Text (Editable)';

  final _zoom = TransformationController();
  late List<String> _paths;
  int _page = 0;

  @override
  void initState() {
    super.initState();
    _paths = List.of(widget.pipelineResult.renderedImagePaths);
  }

  @override
  void didUpdateWidget(covariant SplitViewComparatorCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    final previous = oldWidget.pipelineResult.draft;
    final current = widget.pipelineResult.draft;
    final paths = widget.pipelineResult.renderedImagePaths;
    if (previous.draftId != current.draftId ||
        previous.filePath != current.filePath ||
        !listEquals(_paths, paths)) {
      _paths = List.of(paths);
      _page = 0;
      _resetZoom();
    }
  }

  @override
  void dispose() {
    _zoom.dispose();
    super.dispose();
  }

  void _resetZoom() => _zoom.value = Matrix4.identity();

  void _showPage(int index) {
    setState(() => _page = index);
    _resetZoom();
  }

  @override
  Widget build(BuildContext context) {
    final result = widget.pipelineResult;
    final path = _paths.isEmpty ? '' : _paths[_page];
    final textTheme = Theme.of(context).textTheme;
    final heading = textTheme.titleSmall?.copyWith(
      color: AppColors.textPrimary,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.2,
    );
    final source = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const ExcludeSemantics(
              child: Icon(
                Icons.description_outlined,
                size: 18,
                color: Color(0xFF007A91),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text('Original Source Document', style: heading),
            ),
          ],
        ),
        if (_paths.length > 1) ...[
          const SizedBox(height: 10),
          DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.scaffoldBackground,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.dividerBorder),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  tooltip: 'Previous page',
                  visualDensity: VisualDensity.compact,
                  onPressed: _page == 0 ? null : () => _showPage(_page - 1),
                  icon: const Icon(Icons.chevron_left_rounded),
                ),
                Flexible(
                  child: Semantics(
                    liveRegion: true,
                    child: Text(
                      'Page ${_page + 1} of ${_paths.length}',
                      style: textTheme.labelLarge?.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Next page',
                  visualDensity: VisualDensity.compact,
                  onPressed: _page == _paths.length - 1
                      ? null
                      : () => _showPage(_page + 1),
                  icon: const Icon(Icons.chevron_right_rounded),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 10),
        _buildPreview(path, result),
      ],
    );

    return Card(
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      color: AppColors.cardSurface,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.dividerBorder),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          const padding = EdgeInsets.all(18);
          final contentWidth = math.max(
            0.0,
            constraints.maxWidth - padding.horizontal,
          );
          final textScale = MediaQuery.textScalerOf(context).scale(14) / 14;
          final wide = contentWidth >= 560 * textScale;
          final paneWidth = wide
              ? (contentWidth - AppDimensions.spaceMD) / 2
              : contentWidth;

          final panes = Flex(
            direction: wide ? Axis.horizontal : Axis.vertical,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 18,
            children: [
              SizedBox(width: paneWidth, child: source),
              SizedBox(
                width: paneWidth,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppColors.accentTurquoiseSurface.withValues(
                          alpha: 0.45,
                        ),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: AppColors.accentTurquoise.withValues(
                            alpha: 0.3,
                          ),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const ExcludeSemantics(
                              child: Padding(
                                padding: EdgeInsets.only(top: 1),
                                child: Icon(
                                  Icons.compare_outlined,
                                  size: 16,
                                  color: Color(0xFF007A91),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Split-View OCR Verification • Edit text below before publishing',
                                style: textTheme.bodySmall?.copyWith(
                                  color: AppColors.primaryNavy,
                                  fontWeight: FontWeight.w600,
                                  height: 1.38,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    ExcludeSemantics(
                      child: Row(
                        children: [
                          const Icon(
                            Icons.edit_note_rounded,
                            size: 19,
                            color: Color(0xFF007A91),
                          ),
                          const SizedBox(width: 6),
                          Expanded(child: Text(_editorLabel, style: heading)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Semantics(
                      label: _editorLabel,
                      container: true,
                      child: TextFormField(
                        controller: widget.ocrTextController,
                        onChanged: widget.onOcrTextChanged,
                        keyboardType: TextInputType.multiline,
                        minLines: 6,
                        maxLines: null,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 14,
                          height: 1.55,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
          if (!constraints.hasBoundedHeight) {
            return Padding(padding: padding, child: panes);
          }
          return SingleChildScrollView(
            primary: false,
            padding: padding,
            child: panes,
          );
        },
      ),
    );
  }

  Widget _buildPreview(String path, OcrPipelineResultEntity result) {
    final draft = result.draft;
    final textTheme = Theme.of(context).textTheme;
    final fallback = DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.scaffoldBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.dividerBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ExcludeSemantics(
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.accentTurquoiseSurface,
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: const Icon(
                  Icons.image_not_supported_outlined,
                  size: 20,
                  color: Color(0xFF007A91),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Source image unavailable\n${draft.fileName}\n'
                '${draft.fileType.label} • ${draft.fileSizeMB.toStringAsFixed(2)} MB',
                style: textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                  height: 1.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );

    final uri = Uri.tryParse(path);
    if (kIsWeb ||
        path.trim().isEmpty ||
        (uri != null &&
            uri.hasScheme &&
            uri.scheme != 'file' &&
            !RegExp(r'^[A-Za-z]:[\\/]').hasMatch(path))) {
      return fallback;
    }
    final File file;
    try {
      file = uri?.scheme == 'file' ? File.fromUri(uri!) : File(path);
    } on ArgumentError {
      return fallback;
    } on UnsupportedError {
      return fallback;
    }

    return Image.file(
      file,
      fit: BoxFit.contain,
      semanticLabel: 'Original lecture note, page ${_page + 1}',
      errorBuilder: (context, error, stackTrace) => fallback,
      frameBuilder: (context, image, frame, synchronouslyLoaded) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.scaffoldBackground,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.dividerBorder),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(11),
                child: SizedBox(
                  height: AppDimensions.splitViewPaneMinHeight,
                  child: frame == null
                      ? const Center(
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            semanticsLabel: 'Loading source image',
                          ),
                        )
                      : ValueListenableBuilder(
                          valueListenable: _zoom,
                          builder: (context, transform, child) =>
                              InteractiveViewer(
                                transformationController: _zoom,
                                panEnabled: transform.getMaxScaleOnAxis() > 1,
                                maxScale: _maxScale,
                                child: child!,
                              ),
                          child: image,
                        ),
                ),
              ),
            ),
            if (frame != null) ...[
              const SizedBox(height: 6),
              Wrap(
                spacing: AppDimensions.spaceXS,
                children: [
                  TextButton.icon(
                    onPressed: () {
                      final scale = math.min(
                        _zoom.value.getMaxScaleOnAxis() * 1.5,
                        _maxScale,
                      );
                      _zoom.value = Matrix4.diagonal3Values(scale, scale, 1);
                    },
                    icon: const Icon(Icons.zoom_in_rounded, size: 17),
                    label: const Text('Zoom in'),
                  ),
                  TextButton.icon(
                    onPressed: _resetZoom,
                    icon: const Icon(Icons.restart_alt_rounded, size: 17),
                    label: const Text('Reset zoom'),
                  ),
                ],
              ),
            ],
          ],
        );
      },
    );
  }
}
