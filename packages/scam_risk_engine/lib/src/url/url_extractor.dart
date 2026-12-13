import 'package:scam_risk_engine/src/url/parsed_url.dart';
import 'package:scam_risk_engine/src/url/url_parser.dart';

/// Extracts and parses URLs from untrusted message or OCR text.
class UrlExtractor {
  /// Creates a [UrlExtractor].
  const UrlExtractor({UrlParser parser = const UrlParser()}) : _parser = parser;

  final UrlParser _parser;

  static final RegExp _zeroWidthRegex = RegExp(
    r'[\u00AD\u200B-\u200F\u202A-\u202E\u2060-\u206F\uFEFF]',
  );

  // Joins obfuscated spaced dots like "bit . ly" -> "bit.ly".
  static final RegExp _spacedDotRegex = RegExp(
    r'([A-Za-z0-9-])\s+\.\s+([A-Za-z0-9-])',
  );

  // Matches scheme-prefixed URLs (http/https/hxxp/hxxps) OR scheme-less
  // domain/IP paths not preceded by '@'.
  static final RegExp _urlRegex = RegExp(
    r'(?:(?:https?|hxxps?)://[^\s<>()\[\]{}"]+)|'
    r'(?<![@\w.])(?:(?:[A-Za-z0-9\u0370-\u04FF-]+\.)+[A-Za-z]{2,12}|'
    r'(?:\d{1,3}\.){3}\d{1,3})(?::\d{2,5})?(?:/[^\s<>()\[\]{}"]*)?',
    caseSensitive: false,
  );

  static final RegExp _trailingPunctuation = RegExp(r'''[.,!?;:)"'\]}>]+$''');

  /// Extracts all [ParsedUrl] instances found in [text].
  List<ParsedUrl> extract(String text) {
    if (text.isEmpty) return const <ParsedUrl>[];

    final cleaned = text
        .replaceAll(_zeroWidthRegex, '')
        .replaceAllMapped(
          _spacedDotRegex,
          (m) => '${m.group(1)}.${m.group(2)}',
        );

    final results = <ParsedUrl>[];
    final seen = <String>{};

    for (final match in _urlRegex.allMatches(cleaned)) {
      var candidate = match.group(0)!;
      candidate = candidate.replaceAll(_trailingPunctuation, '');

      // Skip email-like or UPI-like matches without a scheme (e.g. a@b.com).
      final start = match.start;
      if (start > 0 && cleaned[start - 1] == '@') {
        continue;
      }

      final parsed = _parser.parse(candidate);
      if (parsed != null && seen.add(parsed.normalized)) {
        results.add(parsed);
      }
    }

    return results;
  }
}
