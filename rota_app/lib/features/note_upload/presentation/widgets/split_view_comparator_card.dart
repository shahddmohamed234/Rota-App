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
    final heading = Theme.of(context).textTheme.titleMedium
        ?.copyWith(color: AppColors.textPrimary);
    final source = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Original Source Document', style: heading),
        if (_paths.length > 1)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                tooltip: 'Previous page',
                onPressed: _page == 0 ? null : () => _showPage(_page - 1),
                icon: const Icon(Icons.chevron_left),
              ),
              Flexible(
                child: Semantics(
                  liveRegion: true,
                  child: Text('Page ${_page + 1} of ${_paths.length}'),
                ),
              ),
              IconButton(
                tooltip: 'Next page',
                onPressed: _page == _paths.length - 1
                    ? null
                    : () => _showPage(_page + 1),
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
        const SizedBox(height: AppDimensions.spaceXS),
        _buildPreview(path, result),
      ],
    );

    return Card(
      clipBehavior: Clip.antiAlias,
      child: LayoutBuilder(
        builder: (context, constraints) {
          const padding = EdgeInsets.all(AppDimensions.spaceMD);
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
            spacing: AppDimensions.spaceMD,
            children: [
              SizedBox(width: paneWidth, child: source),
              SizedBox(
                width: paneWidth,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppColors.accentTurquoiseSurface,
                        borderRadius: BorderRadius.circular(
                          AppDimensions.radiusSM,
                        ),
                      ),
                      child: const Padding(
                        padding: EdgeInsets.all(AppDimensions.spaceSM),
                        child: Text(
                          'Split-View OCR Verification • Edit text below before publishing',
                          style: TextStyle(color: AppColors.primaryNavy),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppDimensions.spaceSM),
                    ExcludeSemantics(child: Text(_editorLabel, style: heading)),
                    const SizedBox(height: AppDimensions.spaceXS),
                    Semantics(
                      label: _editorLabel,
                      container: true,
                      child: TextFormField(
                        controller: widget.ocrTextController,
                        onChanged: widget.onOcrTextChanged,
                        keyboardType: TextInputType.multiline,
                        minLines: 5,
                        maxLines: null,
                        style: const TextStyle(color: AppColors.textPrimary),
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
    final fallback = DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.elevatedSurface,
        borderRadius: BorderRadius.circular(AppDimensions.radiusSM),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.spaceMD),
        child: Text(
          'Source image unavailable\n${draft.fileName}\n'
          '${draft.fileType.label} • ${draft.fileSizeMB.toStringAsFixed(2)} MB',
          style: const TextStyle(color: AppColors.textPrimary),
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
            SizedBox(
              height: AppDimensions.splitViewPaneMinHeight,
              child: ColoredBox(
                color: AppColors.elevatedSurface,
                child: frame == null
                    ? const Center(
                        child: CircularProgressIndicator(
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
            if (frame != null)
              Wrap(
                spacing: AppDimensions.spaceXS,
                children: [
                  TextButton(
                    onPressed: () {
                      final scale = math.min(
                        _zoom.value.getMaxScaleOnAxis() * 1.5,
                        _maxScale,
                      );
                      _zoom.value = Matrix4.diagonal3Values(scale, scale, 1);
                    },
                    child: const Text('Zoom in'),
                  ),
                  TextButton(
                    onPressed: _resetZoom,
                    child: const Text('Reset zoom'),
                  ),
                ],
              ),
          ],
        );
      },
    );
  }
}
