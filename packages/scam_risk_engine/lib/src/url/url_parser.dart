import 'package:scam_risk_engine/src/normalizer/text_normalizer.dart';
import 'package:scam_risk_engine/src/url/parsed_url.dart';
import 'package:scam_risk_engine/src/url/public_suffix.dart';

/// Parses raw URL strings into [ParsedUrl] without performing network I/O.
class UrlParser {
  /// Creates a [UrlParser].
  const UrlParser({TextNormalizer normalizer = const TextNormalizer()})
    : _normalizer = normalizer;

  final TextNormalizer _normalizer;

  static final RegExp _ipv4Regex = RegExp(
    r'^(?:25[0-5]|2[0-4]\d|1?\d?\d)(?:\.(?:25[0-5]|2[0-4]\d|1?\d?\d)){3}$',
  );

  /// Parses [raw] into a [ParsedUrl], or returns `null` if not a valid URL.
  ParsedUrl? parse(String raw) {
    final cleaned = raw.trim();
    if (cleaned.isEmpty) return null;

    // Extract raw host candidate before confusable folding to detect mixed
    // script homographs.
    var working = cleaned;
    var scheme = '';

    final schemeMatch = RegExp(
      '^(https?|hxxps?|ftp)://',
      caseSensitive: false,
    ).firstMatch(working);

    if (schemeMatch != null) {
      final matchedScheme = schemeMatch.group(1)!.toLowerCase();
      scheme = switch (matchedScheme) {
        'hxxp' => 'http',
        'hxxps' => 'https',
        _ => matchedScheme,
      };
      working = working.substring(schemeMatch.end);
    }

    final hasQuery = working.contains('?') || working.contains('#');
    final withoutQuery = working.split(RegExp('[?#]')).first;

    final slashIndex = withoutQuery.indexOf('/');
    final authority =
        slashIndex == -1 ? withoutQuery : withoutQuery.substring(0, slashIndex);
    final rawPath = slashIndex == -1 ? '' : withoutQuery.substring(slashIndex);

    final atIndex = authority.lastIndexOf('@');
    final hasUserinfo = atIndex != -1;
    final hostAndPort =
        hasUserinfo ? authority.substring(atIndex + 1) : authority;

    // Strip port if present (not IPv6 bracketed).
    final rawHost =
        hostAndPort.startsWith('[')
            ? hostAndPort
            : hostAndPort.split(':').first;

    if (rawHost.isEmpty || !rawHost.contains('.')) {
      return null;
    }

    final hasMixedScriptHost = _normalizer.hasMixedScript(rawHost);
    final normalizedHost = _normalizer.normalize(rawHost).replaceAll(' ', '');
    final normalizedPath = _normalizer.normalize(rawPath);

    final isIpHost =
        _ipv4Regex.hasMatch(normalizedHost) ||
        (normalizedHost.startsWith('[') && normalizedHost.endsWith(']'));
    final isPunycode = normalizedHost
        .split('.')
        .any((label) => label.startsWith('xn--'));

    final split =
        isIpHost
            ? (
              registrableDomain: normalizedHost,
              subdomainLabels: const <String>[],
              tld: '',
            )
            : PublicSuffix.splitHost(normalizedHost);

    final effectiveScheme = scheme.isEmpty ? '' : '$scheme://';
    final normalized = '$effectiveScheme$normalizedHost$normalizedPath';

    return ParsedUrl(
      original: raw,
      normalized: normalized,
      scheme: scheme,
      host: normalizedHost,
      registrableDomain: split.registrableDomain,
      tld: split.tld,
      subdomainLabels: split.subdomainLabels,
      path: normalizedPath,
      hasQuery: hasQuery,
      hasUserinfo: hasUserinfo,
      isIpHost: isIpHost,
      isPunycode: isPunycode,
      hasMixedScriptHost: hasMixedScriptHost,
    );
  }
}
