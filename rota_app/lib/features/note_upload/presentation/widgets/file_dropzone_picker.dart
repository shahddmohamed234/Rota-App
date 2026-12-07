/*
 * ============================================================================
 * FILE: lib/features/note_upload/presentation/widgets/file_dropzone_picker.dart
 * OWNER: Developer 2 (UI/UX & Design Lead)
 * PHASE: Phase 2 — Local Data Layer, Cubits, Feature Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Renders the dashed/rounded file dropzone card on `UploadNotePage` offering
 * 3 input sources (`Camera Handwritten Photo`, `Gallery Image`, `Browse PDF / Image File`)
 * while displaying the strict **20 MB cap** and supported formats (`.jpg`, `.jpeg`, `.png`, `.pdf`),
 * plus a preview of the currently selected `UploadDraftEntity`.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/constants/app_colors.dart`
 * - `lib/core/constants/app_dimensions.dart`
 * - `lib/core/config/app_config.dart`
 * - `lib/features/note_upload/domain/entities/upload_draft_entity.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 2 (Dual File Format & 20 MB Cap): Clearly communicates the allowed
 *   formats (`JPG, JPEG, PNG, PDF`) and `20 MB` maximum limit, and displays the
 *   selected file's exact size in MB and `NoteFileType` badge.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class FileDropzonePicker extends StatelessWidget`:
 *    - Properties:
 *      - `final UploadDraftEntity? selectedDraft;`
 *      - `final VoidCallback onPickCamera;`
 *      - `final VoidCallback onPickGallery;`
 *      - `final VoidCallback onPickDocument;`
 *      - `final VoidCallback? onClearSelection;`
 * 2. Layout:
 *    - Rounded container (`AppDimensions.radiusLG`) with Turquoise border and
 *      `AppColors.accentTurquoiseSurface.withValues(alpha: 0.35)` background.
 *    - When `selectedDraft == null`:
 *      - Shows upload icon, `"Select Lecture Note Source"`, the supported formats and size limit from `AppConfig`, and 3 action buttons (`Camera`, `Gallery`, `PDF / File`).
 *    - When `selectedDraft != null`:
 *      - Shows selected file card with PDF/Image icon, `selectedDraft!.fileName`, `"${selectedDraft!.fileSizeMB.toStringAsFixed(2)} MB / 20.00 MB Max"`, green `"Size & Format Valid"` chip, and `"Change File"` button.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [x] Implement `FileDropzonePicker` supporting empty picker state and selected `UploadDraftEntity` state.
 * ============================================================================
 */

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/widgets/rota_primary_button.dart';
import '../../domain/entities/upload_draft_entity.dart';

/// Presents file source actions or a draft that the caller has already validated.
class FileDropzonePicker extends StatelessWidget {
  const FileDropzonePicker({
    super.key,
    required this.selectedDraft,
    required this.onPickCamera,
    required this.onPickGallery,
    required this.onPickDocument,
    this.onClearSelection,
  });

  /// A non-null draft must have passed the caller's size and format checks.
  final UploadDraftEntity? selectedDraft;
  final VoidCallback onPickCamera;
  final VoidCallback onPickGallery;
  final VoidCallback onPickDocument;
  final VoidCallback? onClearSelection;

  @override
  Widget build(BuildContext context) {
    final draft = selectedDraft;
    final textTheme = Theme.of(context).textTheme;
    const maxSize = AppConfig.maxUploadFileSizeMB;
    final formats = AppConfig.allAllowedExtensions
        .map((extension) => extension.toUpperCase())
        .join(', ');
    final hasDraft = draft != null;
    final outlineColor = hasDraft
        ? AppColors.successGreen.withValues(alpha: 0.55)
        : AppColors.accentTurquoise.withValues(alpha: 0.65);

    return CustomPaint(
      foregroundPainter: _DropzoneOutline(color: outlineColor),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.cardSurface,
          borderRadius: BorderRadius.circular(AppDimensions.radiusLG),
        ),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ExcludeSemantics(
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: hasDraft
                            ? AppColors.successSurface
                            : AppColors.accentTurquoiseSurface,
                        borderRadius: BorderRadius.circular(13),
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        switch (draft?.isPdf) {
                          true => Icons.picture_as_pdf_outlined,
                          false => Icons.image_outlined,
                          null => Icons.upload_file_rounded,
                        },
                        color: hasDraft
                            ? const Color(0xFF065F46)
                            : const Color(0xFF007A91),
                        size: 24,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          draft?.fileName ?? 'Select Lecture Note Source',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.titleMedium?.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.25,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '$formats • Up to ${maxSize.toStringAsFixed(0)} MB',
                          style: textTheme.bodySmall?.copyWith(
                            color: AppColors.textMuted,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (draft == null)
                Wrap(
                  spacing: AppDimensions.spaceXS,
                  runSpacing: AppDimensions.spaceXS,
                  children: [
                    for (final (label, icon, callback) in [
                      ('Camera', Icons.photo_camera_outlined, onPickCamera),
                      ('Gallery', Icons.photo_library_outlined, onPickGallery),
                      (
                        'PDF / File',
                        Icons.folder_open_outlined,
                        onPickDocument,
                      ),
                    ])
                      OutlinedButton(
                        onPressed: callback,
                        style: OutlinedButton.styleFrom(
                          backgroundColor: AppColors.scaffoldBackground,
                          foregroundColor: AppColors.primaryNavy,
                          minimumSize: const Size(0, 44),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(11),
                          ),
                          side: const BorderSide(
                            color: AppColors.dividerBorder,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ExcludeSemantics(
                              child: Icon(
                                icon,
                                size: 17,
                                color: const Color(0xFF007A91),
                              ),
                            ),
                            const SizedBox(width: 7),
                            Flexible(
                              child: Text(
                                label,
                                style: textTheme.labelLarge?.copyWith(
                                  color: AppColors.primaryNavy,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                )
              else ...[
                const Divider(
                  height: 1,
                  thickness: 1,
                  color: AppColors.dividerBorder,
                ),
                const SizedBox(height: 14),
                Text(
                  '${draft.fileType.label} • '
                  '${draft.fileSizeMB.toStringAsFixed(2)} MB / '
                  '${maxSize.toStringAsFixed(2)} MB Max',
                  style: textTheme.bodyMedium?.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 10),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.successSurface,
                      borderRadius: BorderRadius.circular(
                        AppDimensions.radiusPill,
                      ),
                      border: Border.all(
                        color: AppColors.successGreen.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const ExcludeSemantics(
                            child: Icon(
                              Icons.check_circle_outline_rounded,
                              size: 14,
                              color: Color(0xFF065F46),
                            ),
                          ),
                          const SizedBox(width: 5),
                          Text(
                            'Size & Format Valid',
                            style: textTheme.labelMedium?.copyWith(
                              color: const Color(0xFF065F46),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (onClearSelection != null) ...[
                  const SizedBox(height: 14),
                  RotaPrimaryButton(
                    label: 'Change File',
                    isOutlined: true,
                    onPressed: onClearSelection,
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _DropzoneOutline extends CustomPainter {
  const _DropzoneOutline({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 1.4;
    const dashLength = 6.0;
    const gapLength = 5.0;
    final outline = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(strokeWidth / 2),
          const Radius.circular(AppDimensions.radiusLG - strokeWidth / 2),
        ),
      );
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = strokeWidth;

    for (final metric in outline.computeMetrics()) {
      for (
        var start = 0.0;
        start < metric.length;
        start += dashLength + gapLength
      ) {
        final end = math.min(start + dashLength, metric.length);
        canvas.drawPath(metric.extractPath(start, end), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DropzoneOutline oldDelegate) =>
      oldDelegate.color != color;

  @override
  bool? hitTest(Offset position) => false;
}
