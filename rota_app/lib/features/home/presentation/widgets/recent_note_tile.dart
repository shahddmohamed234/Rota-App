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
  static const Color _accentTeal = Color(0xFF007A91);
  static const Color _verifiedText = Color(0xFF065F46);
  static const Color _pdfTint = Color(0xFFEEF3F8);

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final preview = matchedOcrSnippet ?? note.ocrText;
    final isMatchedSnippet = matchedOcrSnippet != null;
    final isPdf = note.fileType == NoteFileType.pdfDocument;
    final isVerifiedEnglish =
        note.languageStatus == LanguageFilterStatus.validEnglish;
    final metadataStyle = textTheme.bodySmall?.copyWith(
      color: AppColors.textSecondary,
    );

    return Card(
      margin: EdgeInsets.zero,
      color: AppColors.cardSurface,
      surfaceTintColor: Colors.transparent,
      clipBehavior: Clip.antiAlias,
      semanticContainer: false,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(14)),
        side: BorderSide(color: AppColors.dividerBorder),
      ),
      child: MergeSemantics(
        child: Semantics(
          button: true,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: isPdf
                              ? _pdfTint
                              : AppColors.accentTurquoiseSurface,
                          borderRadius: const BorderRadius.all(
                            Radius.circular(9),
                          ),
                        ),
                        child: Icon(
                          isPdf
                              ? Icons.picture_as_pdf_outlined
                              : Icons.image_outlined,
                          size: 17,
                          color: isPdf ? AppColors.primaryNavy : _accentTeal,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 3,
                        ),
                        decoration: const BoxDecoration(
                          color: AppColors.elevatedSurface,
                          borderRadius: BorderRadius.all(Radius.circular(6)),
                        ),
                        child: Text(
                          note.courseCode,
                          semanticsLabel:
                              '${note.fileType.label}, ${note.courseCode}',
                          style: textTheme.labelSmall?.copyWith(
                            color: AppColors.primaryNavy,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.25,
                          ),
                        ),
                      ),
                      if (isVerifiedEnglish) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 3,
                          ),
                          decoration: const BoxDecoration(
                            color: AppColors.successSurface,
                            borderRadius: BorderRadius.all(Radius.circular(6)),
                          ),
                          child: Text(
                            'EN',
                            semanticsLabel: 'Verified English',
                            style: textTheme.labelSmall?.copyWith(
                              color: _verifiedText,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.3,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(width: AppDimensions.spaceXS),
                      Expanded(
                        child: Text(
                          DateTimeHelper.formatRelativeTime(note.updatedAt),
                          textAlign: TextAlign.end,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.labelSmall?.copyWith(
                            color: AppColors.textMuted,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    note.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleMedium?.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.2,
                      height: 1.28,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${note.weekLabel} • By ${note.ownerName}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: metadataStyle,
                  ),
                  if (preview.trim().isNotEmpty) ...[
                    const SizedBox(height: AppDimensions.spaceXS),
                    if (isMatchedSnippet)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: AppDimensions.spaceXS,
                        ),
                        decoration: const BoxDecoration(
                          color: AppColors.scaffoldBackground,
                          borderRadius: BorderRadius.all(Radius.circular(9)),
                          border: Border.fromBorderSide(
                            BorderSide(color: AppColors.dividerBorder),
                          ),
                        ),
                        child: Text.rich(
                          _highlightedPreview(preview),
                          semanticsLabel: _accessiblePreview(preview),
                          style: metadataStyle?.copyWith(height: 1.42),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      )
                    else
                      Text.rich(
                        _highlightedPreview(preview),
                        semanticsLabel: _accessiblePreview(preview),
                        style: metadataStyle?.copyWith(height: 1.42),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ],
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
