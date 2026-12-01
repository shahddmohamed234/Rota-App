/*
 * ============================================================================
 * FILE: lib/features/home/presentation/widgets/recent_note_tile.dart
 * OWNER: Developer 2 (UI/UX & Design Lead)
 * PHASE: Phase 2 — Local Data Layer, Cubits, Feature Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Compact rounded list tile displayed under "Recently Verified English Notes" on
 * `HomeDashboardPage` and inside `GlobalSearchResultsPage` showing the note's
 * course code, title, file type (`Image` / `PDF`), owner, and matched OCR snippet.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/constants/app_colors.dart`
 * - `lib/core/constants/app_dimensions.dart`
 * - `lib/core/utils/date_time_helper.dart`
 * - `lib/features/courses/domain/entities/note_entity.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rules 2, 3, 4, 5: Displays `NoteEntity` metadata, `"EN"` badge, file format
 *   icon, and optional highlighted OCR search match snippet.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class RecentNoteTile extends StatelessWidget`:
 *    - Properties:
 *      - `final NoteEntity note;`
 *      - `final String? matchedOcrSnippet;`
 *      - `final VoidCallback onTap;`
 * 2. Layout:
 *    - Leading rounded Navy/Turquoise square showing PDF or Image icon and `note.courseCode`.
 *    - Center column: `note.title`, `"${note.weekLabel} • By ${note.ownerName}"`, and 2-line OCR preview (`matchedOcrSnippet ?? note.ocrText`).
 *    - Trailing column: green `"EN"` badge and relative timestamp (`DateTimeHelper.formatRelativeTime(note.updatedAt)`).
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `RecentNoteTile` rendering `NoteEntity` and optional `matchedOcrSnippet`.
 * ============================================================================
 */

import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/enums/language_filter_status.dart';
import '../../../../core/enums/note_file_type.dart';
import '../../../../core/utils/date_time_helper.dart';
import '../../../courses/domain/entities/note_entity.dart';

class RecentNoteTile extends StatelessWidget {
  const RecentNoteTile({
    super.key,
    required this.note,
    this.matchedOcrSnippet,
    this.matchQuery,
    required this.onTap,
  });

  final NoteEntity note;
  final String? matchedOcrSnippet;
  final String? matchQuery;
  final VoidCallback onTap;

  static const int _maxAccessiblePreviewLength = 160;
  static final _previewWhitespace = RegExp(r'[\s\u0085]+');

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final preview = matchedOcrSnippet ?? note.ocrText;
    final metadataStyle = textTheme.bodySmall?.copyWith(
      color: AppColors.textSecondary,
    );
    final labelSize = textTheme.bodySmall?.fontSize ?? 12;
    final largeText =
        MediaQuery.textScalerOf(context).scale(labelSize) >= labelSize * 1.5;

    final details = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppDimensions.spaceXXS,
      children: [
        Text(
          note.title,
          style: textTheme.titleMedium?.copyWith(
            color: AppColors.primaryNavy,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text('${note.weekLabel} • By ${note.ownerName}', style: metadataStyle),
        if (preview.trim().isNotEmpty)
          Text.rich(
            _highlightedPreview(preview),
            semanticsLabel: _accessiblePreview(preview),
            style: metadataStyle,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
      ],
    );
    final status = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      spacing: AppDimensions.spaceXXS,
      children: [
        if (note.languageStatus == LanguageFilterStatus.validEnglish)
          DecoratedBox(
            decoration: const BoxDecoration(
              color: AppColors.successSurface,
              borderRadius: BorderRadius.all(
                Radius.circular(AppDimensions.radiusPill),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.spaceXS,
                vertical: AppDimensions.spaceXXS,
              ),
              child: Text(
                'EN',
                semanticsLabel: 'Verified English',
                style: textTheme.labelSmall?.copyWith(
                  color: AppColors.primaryNavy,
                ),
              ),
            ),
          ),
        Text(
          DateTimeHelper.formatRelativeTime(note.updatedAt),
          textAlign: TextAlign.end,
          style: metadataStyle,
        ),
      ],
    );
    final fileBadge = Ink(
      decoration: const BoxDecoration(
        color: AppColors.primaryNavy,
        borderRadius: BorderRadius.all(Radius.circular(AppDimensions.radiusSM)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.spaceXS),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: AppDimensions.spaceXXS,
          children: [
            Icon(
              switch (note.fileType) {
                NoteFileType.pdfDocument => Icons.picture_as_pdf_outlined,
                NoteFileType.handwrittenImage => Icons.image_outlined,
              },
              size: AppDimensions.iconMD,
              color: AppColors.accentTurquoiseLight,
            ),
            Text(
              note.courseCode,
              textAlign: TextAlign.center,
              semanticsLabel: '${note.fileType.label}, ${note.courseCode}',
              style: textTheme.labelSmall?.copyWith(
                color: AppColors.textOnNavy,
              ),
            ),
          ],
        ),
      ),
    );

    return Card(
      margin: EdgeInsets.zero,
      color: AppColors.cardSurface,
      surfaceTintColor: Colors.transparent,
      clipBehavior: Clip.antiAlias,
      semanticContainer: false,
      child: MergeSemantics(
        child: Semantics(
          button: true,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(AppDimensions.spaceSM),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  const gap = AppDimensions.spaceSM;
                  final stackDetails = largeText || constraints.maxWidth < 320;
                  if (stackDetails) {
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: gap,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: gap,
                          children: [
                            SizedBox(
                              width: (constraints.maxWidth / 2).clamp(0, 120),
                              child: fileBadge,
                            ),
                            Expanded(child: status),
                          ],
                        ),
                        details,
                      ],
                    );
                  }
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: gap,
                    children: [
                      SizedBox(
                        width: AppDimensions.iconHero + AppDimensions.spaceXS,
                        child: fileBadge,
                      ),
                      Expanded(child: details),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 96),
                        child: status,
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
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

  TextSpan _highlightedPreview(String preview) {
    final query = matchQuery;
    if (query == null || query.trim().isEmpty) {
      return TextSpan(text: preview);
    }

    // Escaping keeps every query character literal and preserves match offsets.
    final matches = RegExp(
      RegExp.escape(query),
      caseSensitive: false,
      unicode: true,
    ).allMatches(preview);
    final spans = <TextSpan>[];
    var end = 0;
    for (final match in matches) {
      if (match.start > end) {
        spans.add(TextSpan(text: preview.substring(end, match.start)));
      }
      spans.add(
        TextSpan(
          text: preview.substring(match.start, match.end),
          style: const TextStyle(
            color: AppColors.primaryNavy,
            backgroundColor: AppColors.accentTurquoiseSurface,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
      end = match.end;
    }
    if (end == 0) {
      return TextSpan(text: preview);
    }
    if (end < preview.length) {
      spans.add(TextSpan(text: preview.substring(end)));
    }
    return TextSpan(children: spans);
  }
}
