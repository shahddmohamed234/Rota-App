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
  static const Color _verifiedText = Color(0xFF065F46);

  final NoteEntity note;
  final bool isSaved;
  final bool isCurrentUserOwner;
  final VoidCallback onTap;
  final VoidCallback onToggleSave;
  final VoidCallback? onReportOcrIssue;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final detailStyle = textTheme.bodySmall?.copyWith(
      color: AppColors.textSecondary,
      height: 1.4,
    );
    final week = note.weekLabel.trim();
    final title = note.title.trim();
    final owner = note.ownerName.trim();
    final patches = note.appliedObjectionPatchesCount;
    final verified =
        note.languageStatus.isAllowedToPublish &&
        note.detectedLanguageCode == AppConfig.requiredLanguageCode;
    final fileMeta = [
      note.fileType.label,
      if (note.fileSizeBytes >= 0) '${note.fileSizeMB.toStringAsFixed(2)} MB',
    ].join(' • ');
    final formattedDate = DateTimeHelper.formatShortDate(note.updatedAt);
    const inset = EdgeInsets.symmetric(horizontal: 14);
    const actionSize = Size.square(kMinInteractiveDimension);

    return DecoratedBox(
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.all(Radius.circular(14)),
        boxShadow: AppColors.softCardShadows,
      ),
      child: Card(
        elevation: 0,
        color: AppColors.cardSurface,
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(14)),
          side: BorderSide(color: AppColors.dividerBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 8, 6, 0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (week.isNotEmpty)
                          _badge(
                            context,
                            week,
                            AppColors.primaryNavy,
                            foreground: AppColors.textOnNavy,
                            bold: true,
                          ),
                        if (verified)
                          _badge(
                            context,
                            'EN Verified',
                            AppColors.successSurface,
                            foreground: _verifiedText,
                            icon: Icons.verified_outlined,
                            bold: true,
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppDimensions.spaceXXS),
                  Tooltip(
                    message: isSaved ? 'Remove bookmark' : 'Save note',
                    excludeFromSemantics: true,
                    child: IconButton(
                      color: isSaved
                          ? AppColors.accentSky
                          : AppColors.textSecondary,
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
                          size: 21,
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
                        const EdgeInsets.fromLTRB(0, 4, 0, 14),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            title.isEmpty ? 'Open note' : title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.titleMedium?.copyWith(
                              fontSize: 15.5,
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w600,
                              letterSpacing: -0.2,
                              height: 1.28,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            fileMeta,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.labelSmall?.copyWith(
                              color: AppColors.textMuted,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          if (note.ocrText.trim().isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text(
                              note.ocrText,
                              semanticsLabel: _accessiblePreview(
                                note.ocrText,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: detailStyle,
                            ),
                          ],
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              if (owner.isNotEmpty)
                                Text(
                                  isCurrentUserOwner
                                      ? 'By $owner (You)'
                                      : 'By $owner',
                                  style: textTheme.bodySmall?.copyWith(
                                    color: isCurrentUserOwner
                                        ? AppColors.accentSky
                                        : AppColors.textSecondary,
                                    fontWeight: FontWeight.w500,
                                  ),
                                )
                              else if (isCurrentUserOwner)
                                Text(
                                  'You',
                                  style: textTheme.bodySmall?.copyWith(
                                    color: AppColors.accentSky,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              if (owner.isNotEmpty || isCurrentUserOwner)
                                Text(
                                  '•',
                                  style: textTheme.labelSmall?.copyWith(
                                    color: AppColors.textMuted,
                                  ),
                                ),
                              Text(
                                formattedDate,
                                style: textTheme.labelSmall?.copyWith(
                                  color: AppColors.textMuted,
                                ),
                              ),
                              if (patches > 0) ...[
                                Text(
                                  '•',
                                  style: textTheme.labelSmall?.copyWith(
                                    color: AppColors.textMuted,
                                  ),
                                ),
                                Text(
                                  patches == 1
                                      ? '1 OCR Patch'
                                      : '$patches OCR Patches',
                                  style: textTheme.labelSmall?.copyWith(
                                    color: AppColors.accentSky,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (onReportOcrIssue != null) ...[
              const Divider(height: 1, color: AppColors.dividerBorder),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 6,
                  vertical: 2,
                ),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton.icon(
                    onPressed: onReportOcrIssue,
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.accentSky,
                      minimumSize: const Size(0, 40),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      textStyle: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    icon: const Icon(Icons.flag_outlined, size: 15),
                    label: const Text('Report OCR Error'),
                  ),
                ),
              ),
            ],
          ],
        ),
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
    BuildContext context,
    String label,
    Color background, {
    Color foreground = AppColors.primaryNavy,
    IconData? icon,
    bool bold = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: const BorderRadius.all(Radius.circular(6)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: foreground),
            const SizedBox(width: 3.5),
          ],
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: foreground,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
              letterSpacing: bold ? 0.2 : 0.1,
            ),
          ),
        ],
      ),
    );
  }
}