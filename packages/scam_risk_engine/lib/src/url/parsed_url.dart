import 'package:meta/meta.dart';

/// Structured representation of a URL extracted from scanned content.
@immutable
class ParsedUrl {
  /// Creates a [ParsedUrl].
  const ParsedUrl({
    required this.original,
    required this.normalized,
    required this.scheme,
    required this.host,
    required this.registrableDomain,
    required this.tld,
    required this.subdomainLabels,
    required this.path,
    required this.hasQuery,
    required this.hasUserinfo,
    required this.isIpHost,
    required this.isPunycode,
    required this.hasMixedScriptHost,
  });

  /// Raw matched URL text.
  final String original;

  /// Normalized URL without query or fragment.
  final String normalized;

  /// URL scheme (e.g. `https`, `http`, or `''` if omitted).
  final String scheme;

  /// Lowercased, confusable-folded host (without port).
  final String host;

  /// Registrable domain (eTLD+1) computed using public-suffix rules.
  final String registrableDomain;

  /// Top-level domain label (last segment of [host], or `''` for IP hosts).
  final String tld;

  /// Subdomain labels preceding [registrableDomain].
  final List<String> subdomainLabels;

  /// URL path without query or fragment.
  final String path;

  /// Whether the original URL contained a query string or fragment.
  final bool hasQuery;

  /// Whether the authority contained `@` userinfo.
  final bool hasUserinfo;

  /// Whether [host] is an IPv4 or IPv6 literal.
  final bool isIpHost;

  /// Whether [host] contains an `xn--` punycode label.
  final bool isPunycode;

  /// Whether the raw host mixed Latin with Cyrillic/Greek characters.
  final bool hasMixedScriptHost;
}
