/*
 * ============================================================================
 * FILE: lib/features/courses/presentation/widgets/lecture_note_card.dart
 * OWNER: Developer 2 (UI/UX & Design Lead)
 * PHASE: Phase 2 — Local Data Layer, Cubits, Feature Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Reusable rounded card displaying a `NoteEntity` summary: week badge, file
 * type badge (`Handwritten Image` or `PDF`), file size in MB, `"EN Verified"`
 * badge, note title, OCR preview snippet, owner name, applied objection patch
 * count badge, save/bookmark toggle button, and quick "Report OCR Error" action.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/constants/app_colors.dart`
 * - `lib/core/constants/app_dimensions.dart`
 * - `lib/core/enums/note_file_type.dart`
 * - `lib/core/utils/date_time_helper.dart`
 * - `lib/features/courses/domain/entities/note_entity.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 2 (Dual File Format & 20 MB Cap): Shows whether the note originated
 *   from a Handwritten Image or PDF along with its size in MB.
 * - Rule 3 (English Filter Gate): Displays the green `"EN Verified"` pill.
 * - Rule 4 (Human-in-the-Loop OCR Objections): Shows how many OCR patches have
 *   been applied (`note.appliedObjectionPatchesCount`) and exposes an action to
 *   open the note in Split-View or submit an OCR objection.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class LectureNoteCard extends StatelessWidget`:
 *    - Properties:
 *      - `final NoteEntity note;`
 *      - `final bool isSaved;`
 *      - `final bool isCurrentUserOwner;`
 *      - `final VoidCallback onTap;`
 *      - `final VoidCallback onToggleSave;`
 *      - `final VoidCallback? onReportOcrIssue;`
 * 2. Layout:
 *    - Top metadata row: `note.weekLabel` Navy pill, `note.fileType.label` chip,
 *      green `"EN"` badge, and bookmark `IconButton(icon: Icon(isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded))`.
 *    - Title & OCR snippet: bold `note.title` + 2-line `Text(note.ocrText, maxLines: 2, overflow: TextOverflow.ellipsis)`.
 *    - Footer row: Owner name (`"By ${note.ownerName}"` + `" (You)"` badge if `isCurrentUserOwner`), date (`DateTimeHelper.formatShortDate(note.updatedAt)`), and `"${note.appliedObjectionPatchesCount} OCR Patches"` indicator if > 0.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [x] Implement `LectureNoteCard` rendering `NoteEntity` metadata, bookmark toggle, and owner badge.
 * ============================================================================
 */

import 'package:flutter/material.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/utils/date_time_helper.dart';
import '../../domain/entities/note_entity.dart';

class LectureNoteCard extends StatelessWidget {
  const LectureNoteCard({
    super.key,
    required this.note,
    required this.isSaved,
    required this.isCurrentUserOwner,
    required this.onTap,
    required this.onToggleSave,
    this.onReportOcrIssue,
  });

  static const int _maxAccessiblePreviewLength = 160;
  static final _previewWhitespace = RegExp(r'[\s\u0085]+');

  final NoteEntity note;
  final bool isSaved;
  final bool isCurrentUserOwner;
  final VoidCallback onTap;
  final VoidCallback onToggleSave;
  final VoidCallback? onReportOcrIssue;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final detailStyle = textTheme.bodyMedium?.copyWith(
      color: AppColors.textSecondary,
    );
    final week = note.weekLabel.trim();
    final title = note.title.trim();
    final owner = note.ownerName.trim();
    final patches = note.appliedObjectionPatchesCount;
    final verified =
        note.languageStatus.isAllowedToPublish &&
        note.detectedLanguageCode == AppConfig.requiredLanguageCode;
    const inset = EdgeInsets.symmetric(horizontal: AppDimensions.spaceMD);
    const actionSize = Size.square(kMinInteractiveDimension);

    return Card(
      color: AppColors.cardSurface,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: inset.add(
              const EdgeInsets.only(top: AppDimensions.spaceXS),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Wrap(
                    spacing: AppDimensions.spaceXS,
                    runSpacing: AppDimensions.spaceXXS,
                    children: [
                      if (week.isNotEmpty)
                        _badge(
                          week,
                          AppColors.primaryNavy,
                          foreground: AppColors.textOnNavy,
                        ),
                      _badge(note.fileType.label, AppColors.elevatedSurface),
                      if (note.fileSizeBytes >= 0)
                        _badge(
                          '${note.fileSizeMB.toStringAsFixed(2)} MB',
                          AppColors.elevatedSurface,
                        ),
                      if (verified)
                        _badge('EN Verified', AppColors.successSurface),
                    ],
                  ),
                ),
                const SizedBox(width: AppDimensions.spaceXS),
                Tooltip(
                  message: isSaved ? 'Remove bookmark' : 'Save note',
                  excludeFromSemantics: true,
                  child: IconButton(
                    color: AppColors.primaryNavy,
                    onPressed: onToggleSave,
                    style: IconButton.styleFrom(
                      minimumSize: actionSize,
                      tapTargetSize: MaterialTapTargetSize.padded,
                      visualDensity: VisualDensity.standard,
                    ),
                    icon: Semantics(
                      toggled: isSaved,
                      child: Icon(
                        isSaved
                            ? Icons.bookmark_rounded
                            : Icons.bookmark_border_rounded,
                        semanticLabel: 'Bookmark note',
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          MergeSemantics(
            child: Semantics(
              button: true,
              child: InkWell(
                onTap: onTap,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: kMinInteractiveDimension,
                  ),
                  child: Padding(
                    padding: inset.add(
                      const EdgeInsets.symmetric(
                        vertical: AppDimensions.spaceSM,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      spacing: AppDimensions.spaceXS,
                      children: [
                        Text(
                          title.isEmpty ? 'Open note' : title,
                          style: textTheme.titleMedium?.copyWith(
                            color: AppColors.primaryNavy,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (note.ocrText.trim().isNotEmpty)
                          Text(
                            note.ocrText,
                            semanticsLabel: _accessiblePreview(note.ocrText),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: detailStyle,
                          ),
                        Wrap(
                          spacing: AppDimensions.spaceXS,
                          runSpacing: AppDimensions.spaceXXS,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            if (owner.isNotEmpty)
                              Text('By $owner', style: detailStyle),
                            if (isCurrentUserOwner)
                              _badge('You', AppColors.accentTurquoiseSurface),
                            Text(
                              DateTimeHelper.formatShortDate(note.updatedAt),
                              style: detailStyle,
                            ),
                            if (patches > 0)
                              _badge(
                                patches == 1
                                    ? '1 OCR Patch'
                                    : '$patches OCR Patches',
                                AppColors.accentTurquoiseSurface,
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (onReportOcrIssue != null)
            Padding(
              padding: inset.add(
                const EdgeInsets.only(bottom: AppDimensions.spaceXS),
              ),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton(
                  onPressed: onReportOcrIssue,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.primaryNavy,
                    minimumSize: actionSize,
                    tapTargetSize: MaterialTapTargetSize.padded,
                    visualDensity: VisualDensity.standard,
                  ),
                  child: const Text('Report OCR Error'),
                ),
              ),
            ),
        ],
      ),
    );
  }

  String _accessiblePreview(String preview) {
    final prefix = preview
        .replaceAll(_previewWhitespace, ' ')
        .trim()
        .characters
        .take(_maxAccessiblePreviewLength + 1);
    if (prefix.length <= _maxAccessiblePreviewLength) {
      return prefix.toString();
    }
    return '${prefix.take(_maxAccessiblePreviewLength - 1).toString().trimRight()}…';
  }

  Widget _badge(
    String label,
    Color background, {
    Color foreground = AppColors.primaryNavy,
  }) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppDimensions.radiusSM),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.spaceXS,
          vertical: AppDimensions.spaceXXS,
        ),
        child: Text(label, style: TextStyle(color: foreground)),
      ),
    );
  }
}
