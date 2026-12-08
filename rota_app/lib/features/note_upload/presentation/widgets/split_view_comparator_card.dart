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
                color: AppColors.accentSky,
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

    return DecoratedBox(
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.all(Radius.circular(16)),
        boxShadow: AppColors.softCardShadows,
      ),
      child: Card(
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        color: AppColors.cardSurface,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
          side: BorderSide(color: AppColors.dividerBorder),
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
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          color: AppColors.accentSkySurface,
                          borderRadius: BorderRadius.all(
                            Radius.circular(10),
                          ),
                          border: Border.fromBorderSide(
                            BorderSide(color: Color(0xFFBAE6FD)),
                          ),
                        ),
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ExcludeSemantics(
                                child: Padding(
                                  padding: EdgeInsets.only(top: 1),
                                  child: Icon(
                                    Icons.compare_outlined,
                                    size: 16,
                                    color: AppColors.accentSky,
                                  ),
                                ),
                              ),
                              SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Split-View OCR Verification • Edit text below before publishing',
                                  style: TextStyle(
                                    fontSize: 12.5,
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
                              color: AppColors.accentSky,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(_editorLabel, style: heading),
                            ),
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
      ),
    );
  }

  Widget _buildPreview(String path, OcrPipelineResultEntity result) {
    final draft = result.draft;
    final textTheme = Theme.of(context).textTheme;
    final zoomButtonStyle = TextButton.styleFrom(
      foregroundColor: AppColors.accentSky,
      textStyle: const TextStyle(fontWeight: FontWeight.w600),
    );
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
                  color: AppColors.accentSkySurface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFBAE6FD)),
                ),
                alignment: Alignment.center,
                child: const Icon(
                  Icons.image_not_supported_outlined,
                  size: 20,
                  color: AppColors.accentSky,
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
                            color: AppColors.accentSky,
                            semanticsLabel: 'Loading source image',
                          ),
                        )
                      : ValueListenableBuilder(
                          valueListenable: _zoom,
                          builder: (context, transform, child) =>
                              InteractiveViewer(
                                transformationController: _zoom,
                                panEnabled:
                                    transform.getMaxScaleOnAxis() > 1,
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
                    style: zoomButtonStyle,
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
                    style: zoomButtonStyle,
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