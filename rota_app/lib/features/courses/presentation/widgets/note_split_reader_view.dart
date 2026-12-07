/*
 * ============================================================================
 * FILE: lib/features/courses/presentation/widgets/note_split_reader_view.dart
 * OWNER: Developer 2 (UI/UX & Design Lead)
 * PHASE: Phase 2 — Local Data Layer, Cubits, Feature Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Renders the dual-pane Split-View Reader on `NoteDetailReaderPage`, allowing
 * students to inspect the original Handwritten Image / rendered PDF pages on top
 * (or side-by-side) and the searchable, selectable English OCR text below, with
 * direct text-selection hook to submit a Human-in-the-Loop OCR Objection.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/constants/app_colors.dart`
 * - `lib/core/constants/app_dimensions.dart`
 * - `lib/features/courses/domain/entities/note_entity.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 2 (Dual File Format): Displays rendered PDF page images (`renderedImagePaths`)
 *   or original handwritten image with pinch-to-zoom (`InteractiveViewer`) and
 *   page switcher.
 * - Rule 4 (Human-in-the-Loop OCR Objections): Provides `SelectableText` for
 *   `note.ocrText` so students can highlight any erroneous OCR snippet and tap
 *   `"Submit OCR Objection"` with that snippet pre-filled.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Define `enum ReaderViewMode { splitView, originalFileOnly, ocrTextOnly }`.
 * 2. Create `class NoteSplitReaderView extends StatefulWidget`:
 *    - Properties:
 *      - `final NoteEntity note;`
 *      - `final String? highlightQuery;`
 *      - `final ValueChanged<String?> onSubmitObjectionWithSnippet;`
 * 3. State & Layout:
 *    - Top view-mode switcher bar (`Split View`, `Original Source`, `OCR Text`) + Page indicator if `note.renderedImagePaths.length > 1`.
 *    - Upper Pane (Original Handwritten Image / Rendered PDF Page):
 *      - Wrapped in `InteractiveViewer`; loads local image file if path exists on disk, or renders a rich styled document page preview placeholder containing the note title, file type (`PDF` / `Handwritten JPG`), and page number for seeded demo notes.
 *    - Lower Pane (Verified English OCR Text):
 *      - Header bar with `"Extracted English OCR Text"`, character count, `"${note.appliedObjectionPatchesCount} Owner-Approved Patches"` badge, and `"Spot a typo? Submit Objection"` action chip.
 *      - `SelectableText(note.ocrText)` tracking `_selectedSnippet` via `onSelectionChanged` so tapping `"Submit OCR Objection"` passes `_selectedSnippet` directly to `onSubmitObjectionWithSnippet`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [x] Implement `NoteSplitReaderView` with `ReaderViewMode` toggle, `InteractiveViewer` source pane, and `SelectableText` OCR pane.
 * - [x] Pass highlighted/selected OCR text snippet to `onSubmitObjectionWithSnippet`.
 * ============================================================================
 */

import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../domain/entities/note_entity.dart';

enum ReaderViewMode { splitView, originalFileOnly, ocrTextOnly }

class NoteSplitReaderView extends StatefulWidget {
  const NoteSplitReaderView({
    super.key,
    required this.note,
    this.highlightQuery,
    required this.onSubmitObjectionWithSnippet,
    this.canSubmitObjection = true,
  });

  final NoteEntity note;
  final String? highlightQuery;

  /// Receives the exact selected OCR substring, or null without a selection.
  final ValueChanged<String?> onSubmitObjectionWithSnippet;

  /// Whether the current viewer is allowed to submit an OCR objection.
  final bool canSubmitObjection;

  @override
  State<NoteSplitReaderView> createState() => _NoteSplitReaderViewState();
}

class _NoteSplitReaderViewState extends State<NoteSplitReaderView> {
  static const _maxZoom = 5.0;
  static const Color _accentTeal = Color(0xFF007A91);
  final _zoom = TransformationController();
  var _mode = ReaderViewMode.splitView;
  var _page = 0;
  TextSelection? _selection;
  final _ocrFocus = FocusNode();
  var _ocrKey = GlobalKey();
  late List<String> _paths;
  late TextSpan _ocr;
  late int _characters;

  @override
  void initState() {
    super.initState();
    _ocrFocus.addListener(_handleOcrFocus);
    _paths = _sourcePaths();
    _characters = widget.note.ocrText.characters.length;
    _ocr = _highlightedText();
  }

  @override
  void didUpdateWidget(covariant NoteSplitReaderView oldWidget) {
    super.didUpdateWidget(oldWidget);
    final newNote = oldWidget.note.id != widget.note.id;
    final newText = oldWidget.note.ocrText != widget.note.ocrText;
    final paths = _sourcePaths();
    if (newNote ||
        oldWidget.note.fileType != widget.note.fileType ||
        !listEquals(paths, _paths)) {
      _paths = paths;
      _page = 0;
      _resetZoom();
    }
    final newQuery = oldWidget.highlightQuery != widget.highlightQuery;
    if (newNote || newText || newQuery) {
      _selection = null;
      _ocrKey = GlobalKey();
    }
    if (newText) _characters = widget.note.ocrText.characters.length;
    if (newText || newQuery) {
      _ocr = _highlightedText();
    }
  }

  @override
  void dispose() {
    _ocrFocus.dispose();
    _zoom.dispose();
    super.dispose();
  }

  List<String> _sourcePaths() {
    final note = widget.note;
    if (note.fileType.requiresPdfRendering) {
      return List.of(note.renderedImagePaths);
    }
    final original = note.originalFilePath;
    final paths = <String>{if (original.trim().isNotEmpty) original};
    for (final path in note.renderedImagePaths) {
      if (path.trim().isNotEmpty && paths.add(path)) break;
    }
    return paths.toList();
  }

  void _handleOcrFocus() {
    if (!_ocrFocus.hasFocus) _selection = null;
  }

  TextSpan _highlightedText() {
    final text = widget.note.ocrText;
    final query = widget.highlightQuery;
    if (query == null || query.isEmpty) return TextSpan(text: text);
    final matches = RegExp(
      RegExp.escape(query),
      caseSensitive: false,
      unicode: true,
    ).allMatches(text);
    final spans = <TextSpan>[];
    var end = 0;
    for (final match in matches) {
      if (match.start > end) {
        spans.add(TextSpan(text: text.substring(end, match.start)));
      }
      spans.add(
        TextSpan(
          text: text.substring(match.start, match.end),
          style: const TextStyle(
            color: AppColors.primaryNavy,
            backgroundColor: AppColors.accentTurquoiseSurface,
          ),
        ),
      );
      end = match.end;
    }
    if (spans.isEmpty) return TextSpan(text: text);
    if (end < text.length) spans.add(TextSpan(text: text.substring(end)));
    return TextSpan(children: spans);
  }

  void _submitObjection() {
    final selection = _selection;
    final text = widget.note.ocrText;
    widget.onSubmitObjectionWithSnippet(
      selection == null ||
              !selection.isValid ||
              selection.isCollapsed ||
              selection.end > text.length
          ? null
          : text.substring(selection.start, selection.end),
    );
  }

  void _resetZoom() => _zoom.value = Matrix4.identity();

  void _changePage(int step) {
    final next = _page + step;
    if (next < 0 || next >= _paths.length) return;
    _resetZoom();
    setState(() => _page = next);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide =
            constraints.hasBoundedWidth &&
            constraints.maxWidth >=
                640 * MediaQuery.textScalerOf(context).scale(14) / 14;
        final panes = [
          if (_mode != ReaderViewMode.ocrTextOnly) _sourcePane(context),
          if (_mode != ReaderViewMode.originalFileOnly) _ocrPane(context),
        ];
        final content = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            Container(
              padding: const EdgeInsets.all(3),
              decoration: const BoxDecoration(
                color: AppColors.elevatedSurface,
                borderRadius: BorderRadius.all(Radius.circular(11)),
                border: Border.fromBorderSide(
                  BorderSide(color: AppColors.dividerBorder),
                ),
              ),
              child: Row(
                spacing: 3,
                children: [
                  for (final mode in ReaderViewMode.values)
                    Expanded(
                      child: _modeSegment(context, textTheme, mode),
                    ),
                ],
              ),
            ),
            if (wide && panes.length == 2)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 10,
                children: [for (final pane in panes) Expanded(child: pane)],
              )
            else
              ...panes,
          ],
        );
        if (!constraints.hasBoundedHeight) return content;
        return SingleChildScrollView(
          key: ValueKey(widget.note.id),
          primary: false,
          padding: const EdgeInsets.only(bottom: AppDimensions.spaceSM),
          child: content,
        );
      },
    );
  }

  Widget _modeSegment(
    BuildContext context,
    TextTheme textTheme,
    ReaderViewMode mode,
  ) {
    final selected = _mode == mode;
    final label = switch (mode) {
      ReaderViewMode.splitView => 'Split View',
      ReaderViewMode.originalFileOnly => 'Original Source',
      ReaderViewMode.ocrTextOnly => 'OCR Text',
    };
    const shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(9)),
    );

    return Semantics(
      button: true,
      selected: selected,
      child: AnimatedContainer(
        duration: kThemeChangeDuration,
        curve: Curves.easeOutCubic,
        decoration: ShapeDecoration(
          color: selected ? AppColors.cardSurface : Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: const BorderRadius.all(Radius.circular(9)),
            side: selected
                ? const BorderSide(color: AppColors.dividerBorder)
                : BorderSide.none,
          ),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            customBorder: shape,
            onTap: () {
              if (mode == _mode) return;
              if (mode == ReaderViewMode.originalFileOnly) {
                _selection = null;
              }
              if (mode == ReaderViewMode.ocrTextOnly) _resetZoom();
              setState(() => _mode = mode);
            },
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 34),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
                child: Center(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: textTheme.labelMedium?.copyWith(
                      fontSize: 12.5,
                      color: selected
                          ? AppColors.primaryNavy
                          : AppColors.textSecondary,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _sourcePane(BuildContext context) {
    final path = _paths.isEmpty ? '' : _paths[_page];
    return _panel(
      context,
      'Original Source Document',
      Icons.article_outlined,
      [
        if (widget.note.fileType.requiresPdfRendering && _paths.length > 1)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            decoration: const BoxDecoration(
              color: AppColors.scaffoldBackground,
              borderRadius: BorderRadius.all(Radius.circular(10)),
              border: Border.fromBorderSide(
                BorderSide(color: AppColors.dividerBorder),
              ),
            ),
            child: Row(
              children: [
                IconButton(
                  style: _iconStyle,
                  tooltip: 'Previous page',
                  onPressed: _page == 0 ? null : () => _changePage(-1),
                  icon: const Icon(Icons.chevron_left_rounded),
                ),
                Expanded(
                  child: Semantics(
                    liveRegion: true,
                    child: Text(
                      'Page image ${_page + 1} of ${_paths.length}',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                IconButton(
                  style: _iconStyle,
                  tooltip: 'Next page',
                  onPressed: _page + 1 == _paths.length
                      ? null
                      : () => _changePage(1),
                  icon: const Icon(Icons.chevron_right_rounded),
                ),
              ],
            ),
          ),
        _image(
          path,
          fallbackPath:
              !widget.note.fileType.requiresPdfRendering && _paths.length > 1
              ? _paths[1]
              : null,
        ),
      ],
    );
  }

  ButtonStyle get _iconStyle => IconButton.styleFrom(
    foregroundColor: AppColors.primaryNavy,
    minimumSize: const Size.square(40),
    tapTargetSize: MaterialTapTargetSize.padded,
    visualDensity: VisualDensity.standard,
  );

  ButtonStyle get _textButtonStyle => TextButton.styleFrom(
    foregroundColor: _accentTeal,
    minimumSize: const Size(0, 38),
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    tapTargetSize: MaterialTapTargetSize.padded,
    visualDensity: VisualDensity.standard,
    textStyle: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
  );

  ImageProvider? _imageProvider(String path) {
    if (path.startsWith('assets/')) return AssetImage(path);
    if (kIsWeb || path.trim().isEmpty) return null;
    final uri = Uri.tryParse(path);
    try {
      if (uri?.scheme == 'file') return FileImage(File.fromUri(uri!));
      if (uri?.hasScheme != true || RegExp(r'^[A-Za-z]:[\\/]').hasMatch(path)) {
        return FileImage(File(path));
      }
    } on ArgumentError {
      return null;
    } on UnsupportedError {
      return null;
    }
    return null;
  }

  Widget _image(String path, {String? fallbackPath}) {
    Widget fallback() =>
        fallbackPath == null ? _sourceUnavailable() : _image(fallbackPath);
    final provider = _imageProvider(path);
    if (provider == null) return fallback();
    return Image(
      key: ValueKey(path),
      image: provider,
      fit: BoxFit.contain,
      semanticLabel: widget.note.fileType.requiresPdfRendering
          ? 'Original document, page ${_page + 1}'
          : 'Original handwritten note',
      errorBuilder: (_, _, _) => fallback(),
      frameBuilder: (context, image, frame, _) {
        if (frame == null) {
          return const LinearProgressIndicator(
            semanticsLabel: 'Loading source image',
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.all(Radius.circular(12)),
              child: Container(
                height: AppDimensions.splitViewPaneMinHeight,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: AppColors.scaffoldBackground,
                  border: Border.fromBorderSide(
                    BorderSide(color: AppColors.dividerBorder),
                  ),
                ),
                child: ValueListenableBuilder(
                  valueListenable: _zoom,
                  child: image,
                  builder: (context, matrix, child) => InteractiveViewer(
                    transformationController: _zoom,
                    minScale: 1,
                    maxScale: _maxZoom,
                    panEnabled: matrix.getMaxScaleOnAxis() > 1,
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: child,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 4),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: AppDimensions.spaceXS,
              children: [
                TextButton.icon(
                  style: _textButtonStyle,
                  onPressed: () {
                    final scale = math.min(
                      _zoom.value.getMaxScaleOnAxis() * 1.5,
                      _maxZoom,
                    );
                    _zoom.value = Matrix4.diagonal3Values(scale, scale, 1);
                  },
                  icon: const Icon(Icons.zoom_in_rounded, size: 16),
                  label: const Text('Zoom in'),
                ),
                TextButton.icon(
                  style: _textButtonStyle,
                  onPressed: _resetZoom,
                  icon: const Icon(Icons.restart_alt_rounded, size: 16),
                  label: const Text('Reset zoom'),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _sourceUnavailable() {
    final note = widget.note;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 168),
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      decoration: const BoxDecoration(
        color: AppColors.scaffoldBackground,
        borderRadius: BorderRadius.all(Radius.circular(12)),
        border: Border.fromBorderSide(
          BorderSide(color: AppColors.dividerBorder),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: const BoxDecoration(
              color: AppColors.elevatedSurface,
              borderRadius: BorderRadius.all(Radius.circular(13)),
            ),
            child: Icon(
              note.fileType.requiresPdfRendering
                  ? Icons.picture_as_pdf_outlined
                  : Icons.image_not_supported_outlined,
              size: 24,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Source image unavailable',
            textAlign: TextAlign.center,
            style: textTheme.titleSmall?.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            [
              if (note.title.trim().isNotEmpty) note.title,
              note.fileType.label,
              if (note.fileType.requiresPdfRendering && _paths.isNotEmpty)
                'Page ${_page + 1}',
            ].join(' • '),
            textAlign: TextAlign.center,
            style: textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _ocrPane(BuildContext context) {
    final note = widget.note;
    final textTheme = Theme.of(context).textTheme;
    final verified =
        note.languageStatus.isAllowedToPublish &&
        note.detectedLanguageCode == AppConfig.requiredLanguageCode;
    final selectionKey = _ocrKey;
    final patches = math.max(0, note.appliedObjectionPatchesCount);

    return _panel(
      context,
      verified ? 'Extracted English OCR Text' : 'Extracted OCR Text',
      Icons.text_snippet_outlined,
      [
        Wrap(
          spacing: 6,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              '$_characters ${_characters == 1 ? 'character' : 'characters'}',
              style: textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
            ),
            Text(
              '•',
              style: textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
            ),
            Text(
              '$patches Owner-Approved ${patches == 1 ? 'Patch' : 'Patches'}',
              style: textTheme.bodySmall?.copyWith(
                color: patches > 0 ? _accentTeal : AppColors.textMuted,
                fontWeight: patches > 0 ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ],
        ),
        if (widget.canSubmitObjection)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextFieldTapRegion(
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primaryNavy,
                  backgroundColor: AppColors.scaffoldBackground,
                  side: const BorderSide(color: AppColors.dividerBorder),
                  minimumSize: const Size(0, 36),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.all(Radius.circular(10)),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                onPressed: _submitObjection,
                icon: const Icon(Icons.flag_outlined, size: 15),
                label: const Text('Submit OCR Objection'),
              ),
            ),
          ),
        const Divider(height: 1, color: AppColors.dividerBorder),
        if (note.ocrText.isEmpty)
          Text(
            'No OCR text available.',
            style: textTheme.bodyMedium?.copyWith(color: AppColors.textMuted),
          )
        else
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: SelectableText.rich(
              _ocr,
              key: selectionKey,
              focusNode: _ocrFocus,
              style: textTheme.bodyMedium?.copyWith(
                fontSize: 14.5,
                height: 1.62,
                color: AppColors.textPrimary,
              ),
              onSelectionChanged: (selection, _) {
                if (selectionKey == _ocrKey &&
                    _mode != ReaderViewMode.originalFileOnly) {
                  _selection = selection;
                }
              },
            ),
          ),
      ],
    );
  }

  Widget _panel(
    BuildContext context,
    String title,
    IconData icon,
    List<Widget> children,
  ) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      margin: EdgeInsets.zero,
      color: AppColors.cardSurface,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(AppDimensions.radiusMD)),
        side: BorderSide(color: AppColors.dividerBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            Row(
              children: [
                Icon(icon, size: 17, color: _accentTeal),
                const SizedBox(width: AppDimensions.spaceXS),
                Expanded(
                  child: Semantics(
                    header: true,
                    container: true,
                    child: Text(
                      title,
                      style: textTheme.titleMedium?.copyWith(
                        fontSize: 15,
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.2,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            ...children,
          ],
        ),
      ),
    );
  }
}
