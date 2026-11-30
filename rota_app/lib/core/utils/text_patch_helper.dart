import '../error/exceptions.dart';

abstract final class TextPatchHelper {
  TextPatchHelper._();

  static String applyApprovedPatch({
    required String originalOcrText,
    required String erroneousSnippet,
    required String proposedCorrection,
  }) {
    if (originalOcrText.trim().isEmpty ||
        erroneousSnippet.trim().isEmpty ||
        proposedCorrection.trim().isEmpty) {
      throw const TextPatchException('Invalid patch parameters.');
    }

    final ({int start, int end, bool isExact})? match = _findMatchRange(
      originalOcrText,
      erroneousSnippet,
    );

    if (match == null) {
      throw TextPatchException(
        'Target snippet "$erroneousSnippet" was not found in the note OCR text.',
      );
    }

    final String replacement = match.isExact
        ? proposedCorrection
        : proposedCorrection.trim();

    return originalOcrText.replaceRange(match.start, match.end, replacement);
  }

  static ({
    String prefix,
    String matchedErroneous,
    String proposedCorrection,
    String suffix,
  })
  buildDiffPreview({
    required String fullOcrText,
    required String erroneousSnippet,
    required String proposedCorrection,
    int contextChars = 40,
  }) {
    final ({int start, int end, bool isExact})? match = _findMatchRange(
      fullOcrText,
      erroneousSnippet,
    );

    if (match == null) {
      return (
        prefix: '',
        matchedErroneous: erroneousSnippet.trim(),
        proposedCorrection: proposedCorrection.trim(),
        suffix: '',
      );
    }

    final int safeContext = contextChars < 0 ? 0 : contextChars;
    final int prefixStart = (match.start - safeContext).clamp(0, match.start);
    final int suffixEnd = (match.end + safeContext).clamp(
      match.end,
      fullOcrText.length,
    );

    final String rawPrefix = fullOcrText.substring(prefixStart, match.start);
    final String rawSuffix = fullOcrText.substring(match.end, suffixEnd);

    final String prefix = prefixStart > 0 ? '...$rawPrefix' : rawPrefix;
    final String suffix = suffixEnd < fullOcrText.length
        ? '$rawSuffix...'
        : rawSuffix;

    return (
      prefix: prefix,
      matchedErroneous: fullOcrText.substring(match.start, match.end),
      proposedCorrection: match.isExact
          ? proposedCorrection
          : proposedCorrection.trim(),
      suffix: suffix,
    );
  }

  static ({int start, int end, bool isExact})? _findMatchRange(
    String source,
    String target,
  ) {
    if (source.trim().isEmpty || target.trim().isEmpty) {
      return null;
    }

    final int exactIndex = source.indexOf(target);
    if (exactIndex != -1) {
      return (
        start: exactIndex,
        end: exactIndex + target.length,
        isExact: true,
      );
    }

    final RegExp normalizedRegex = _buildNormalizedRegex(target);
    final RegExpMatch? fallbackMatch = normalizedRegex.firstMatch(source);
    if (fallbackMatch != null) {
      return (
        start: fallbackMatch.start,
        end: fallbackMatch.end,
        isExact: false,
      );
    }
    return null;
  }

  static RegExp _buildNormalizedRegex(String snippet) {
    final List<String> tokens = snippet
        .trim()
        .split(RegExp(r'\s+'))
        .where((String token) => token.isNotEmpty)
        .toList(growable: false);

    final String pattern = tokens.map(RegExp.escape).join(r'\s+');
    return RegExp(pattern, caseSensitive: false);
  }
}
