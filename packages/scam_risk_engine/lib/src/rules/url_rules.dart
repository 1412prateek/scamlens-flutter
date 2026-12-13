import 'dart:math' as math;

import 'package:scam_risk_engine/src/data/default_engine_data.dart';
import 'package:scam_risk_engine/src/models/signal.dart';
import 'package:scam_risk_engine/src/normalizer/text_normalizer.dart';
import 'package:scam_risk_engine/src/risk_engine.dart';
import 'package:scam_risk_engine/src/rules/risk_rule.dart';
import 'package:scam_risk_engine/src/url/parsed_url.dart';

bool _isOfficialDomain(ScanContext ctx, ParsedUrl url) {
  return ctx.config.brands.any(
    (b) => b.matchesOfficialDomain(url.registrableDomain),
  );
}

/// U01: Known URL shortener host.
///
/// False-positive risk: Legitimate marketing, SMS alerts, and social shares
/// often use link shorteners.
class UrlShortenerRule implements RiskRule {
  /// Creates a [UrlShortenerRule].
  const UrlShortenerRule();

  @override
  String get id => 'U01';

  @override
  SignalCategory get category => SignalCategory.url;

  @override
  List<Signal> evaluate(ScanContext ctx) {
    for (final url in ctx.urls) {
      if (ctx.config.urlShorteners.contains(url.registrableDomain) ||
          ctx.config.urlShorteners.contains(url.host)) {
        return <Signal>[
          Signal(
            id: id,
            category: category,
            weight: 15,
            evidence: 'shortener:${url.registrableDomain}',
            explanationKey: 'signal_U01_explain',
          ),
        ];
      }
    }
    return const <Signal>[];
  }
}

/// U02: Host is a raw IP address.
///
/// False-positive risk: Rare in consumer messages; occasional local router or
/// developer test links.
class RawIpHostRule implements RiskRule {
  /// Creates a [RawIpHostRule].
  const RawIpHostRule();

  @override
  String get id => 'U02';

  @override
  SignalCategory get category => SignalCategory.url;

  @override
  List<Signal> evaluate(ScanContext ctx) {
    for (final url in ctx.urls) {
      if (url.isIpHost) {
        return <Signal>[
          Signal(
            id: id,
            category: category,
            weight: 25,
            evidence: 'ip_host:${url.host}',
            explanationKey: 'signal_U02_explain',
          ),
        ];
      }
    }
    return const <Signal>[];
  }
}

/// U03: Punycode (`xn--`) or mixed-script IDN homograph host.
///
/// False-positive risk: Legitimate internationalized domain names (IDNs) using
/// non-ASCII scripts.
class HomographHostRule implements RiskRule {
  /// Creates a [HomographHostRule].
  const HomographHostRule();

  @override
  String get id => 'U03';

  @override
  SignalCategory get category => SignalCategory.url;

  @override
  List<Signal> evaluate(ScanContext ctx) {
    for (final url in ctx.urls) {
      if (url.isPunycode || url.hasMixedScriptHost) {
        return <Signal>[
          Signal(
            id: id,
            category: category,
            weight: 25,
            evidence: 'homograph:${url.host}',
            explanationKey: 'signal_U03_explain',
          ),
        ];
      }
    }
    return const <Signal>[];
  }
}

/// U04: Userinfo (`@`) in URL authority (e.g. `bank.com@evil.tld`).
///
/// False-positive risk: Legacy basic-auth URLs.
class UserinfoInUrlRule implements RiskRule {
  /// Creates a [UserinfoInUrlRule].
  const UserinfoInUrlRule();

  @override
  String get id => 'U04';

  @override
  SignalCategory get category => SignalCategory.url;

  @override
  List<Signal> evaluate(ScanContext ctx) {
    for (final url in ctx.urls) {
      if (url.hasUserinfo) {
        return <Signal>[
          Signal(
            id: id,
            category: category,
            weight: 30,
            evidence: 'userinfo_at:${url.host}',
            explanationKey: 'signal_U04_explain',
          ),
        ];
      }
    }
    return const <Signal>[];
  }
}

/// U05: Excessive subdomain depth (`>= 4` subdomain labels).
///
/// False-positive risk: Legitimate multi-region CDNs or enterprise services.
class DeepSubdomainRule implements RiskRule {
  /// Creates a [DeepSubdomainRule].
  const DeepSubdomainRule();

  @override
  String get id => 'U05';

  @override
  SignalCategory get category => SignalCategory.url;

  @override
  List<Signal> evaluate(ScanContext ctx) {
    for (final url in ctx.urls) {
      if (url.subdomainLabels.length >= 4) {
        return <Signal>[
          Signal(
            id: id,
            category: category,
            weight: 10,
            evidence: 'subdomains:${url.subdomainLabels.length}',
            explanationKey: 'signal_U05_explain',
          ),
        ];
      }
    }
    return const <Signal>[];
  }
}

/// U06: High-abuse TLD (e.g. `.top`, `.xyz`, `.click`, `.icu`).
///
/// False-positive risk: Some legitimate small businesses and personal sites use
/// inexpensive TLDs like `.xyz`.
class HighAbuseTldRule implements RiskRule {
  /// Creates a [HighAbuseTldRule].
  const HighAbuseTldRule();

  @override
  String get id => 'U06';

  @override
  SignalCategory get category => SignalCategory.url;

  @override
  List<Signal> evaluate(ScanContext ctx) {
    for (final url in ctx.urls) {
      if (url.tld.isNotEmpty && ctx.config.highAbuseTlds.contains(url.tld)) {
        return <Signal>[
          Signal(
            id: id,
            category: category,
            weight: 12,
            evidence: 'tld:.${url.tld}',
            explanationKey: 'signal_U06_explain',
          ),
        ];
      }
    }
    return const <Signal>[];
  }
}

/// U07: Explicit non-HTTPS (`http://`) URL.
///
/// False-positive risk: Older informational or legacy government portals still
/// served over HTTP.
class NonHttpsRule implements RiskRule {
  /// Creates a [NonHttpsRule].
  const NonHttpsRule();

  @override
  String get id => 'U07';

  @override
  SignalCategory get category => SignalCategory.url;

  @override
  List<Signal> evaluate(ScanContext ctx) {
    for (final url in ctx.urls) {
      if (url.scheme == 'http') {
        return <Signal>[
          Signal(
            id: id,
            category: category,
            weight: 8,
            evidence: 'scheme:http:${url.host}',
            explanationKey: 'signal_U07_explain',
          ),
        ];
      }
    }
    return const <Signal>[];
  }
}

/// U08: Brand keyword in domain, but domain is NOT the brand's official domain.
///
/// False-positive risk: Fan sites, news blogs, or unverified official domains
/// when `brands.json` has `TODO_HUMAN_VERIFY`.
class BrandImpersonationDomainRule implements RiskRule {
  /// Creates a [BrandImpersonationDomainRule].
  const BrandImpersonationDomainRule();

  @override
  String get id => 'U08';

  @override
  SignalCategory get category => SignalCategory.url;

  @override
  List<Signal> evaluate(ScanContext ctx) {
    for (final url in ctx.urls) {
      if (url.isIpHost) continue;
      final host = url.host;

      for (final brand in ctx.config.brands) {
        if (brand.matchesOfficialDomain(url.registrableDomain)) {
          continue;
        }
        for (final kw in brand.keywords) {
          if (_domainContainsKeyword(host, kw)) {
            return <Signal>[
              Signal(
                id: id,
                category: category,
                weight: 30,
                evidence:
                    'brand_domain:${brand.brand}:${url.registrableDomain}',
                explanationKey: 'signal_U08_explain',
              ),
            ];
          }
        }
      }
    }
    return const <Signal>[];
  }

  static bool _domainContainsKeyword(String host, String keyword) {
    if (keyword.length <= 3) {
      // Short keywords like "sbi", "pnb", "jio" must appear as a label or
      // hyphen-separated token to avoid matching inside unrelated words.
      final tokenPattern = RegExp('(^|[.-])${RegExp.escape(keyword)}([.-]|\$)');
      return tokenPattern.hasMatch(host);
    }
    return host.contains(keyword);
  }
}

/// U09: Excessive hyphens (`>= 3`), digits (`>= 5`), or URL length (`> 60`).
///
/// False-positive risk: Legitimate e-commerce product slugs or tracking URLs.
class SuspiciousUrlStructureRule implements RiskRule {
  /// Creates a [SuspiciousUrlStructureRule].
  const SuspiciousUrlStructureRule();

  @override
  String get id => 'U09';

  @override
  SignalCategory get category => SignalCategory.url;

  @override
  List<Signal> evaluate(ScanContext ctx) {
    for (final url in ctx.urls) {
      final hyphens = '-'.allMatches(url.host).length;
      final digits = RegExp(r'\d').allMatches(url.host).length;
      final len = url.host.length + url.path.length;

      if (hyphens >= 3 || digits >= 5 || len > 60) {
        return <Signal>[
          Signal(
            id: id,
            category: category,
            weight: 8,
            evidence: 'url_shape:h=$hyphens,d=$digits,len=$len',
            explanationKey: 'signal_U09_explain',
          ),
        ];
      }
    }
    return const <Signal>[];
  }
}

/// U10: Credential or verification words in host/path on non-allowlisted domain.
///
/// False-positive risk: Legitimate third-party websites with `/login` or
/// `/verify` paths.
class CredentialPathRule implements RiskRule {
  /// Creates a [CredentialPathRule].
  const CredentialPathRule();

  @override
  String get id => 'U10';

  @override
  SignalCategory get category => SignalCategory.url;

  @override
  List<Signal> evaluate(ScanContext ctx) {
    for (final url in ctx.urls) {
      if (_isOfficialDomain(ctx, url)) continue;
      final target = '${url.host}${url.path}';

      for (final word in ctx.config.credentialPathWords) {
        if (target.contains(word)) {
          return <Signal>[
            Signal(
              id: id,
              category: category,
              weight: 10,
              evidence: 'cred_word:$word:${url.host}',
              explanationKey: 'signal_U10_explain',
            ),
          ];
        }
      }
    }
    return const <Signal>[];
  }
}

/// U11: Lookalike domain within edit distance `<= 2` of a brand's official
/// domain or primary keyword after confusable-char folding (`0/o`, `1/l/i`,
/// `rn/m`, `vv/w`).
///
/// False-positive risk: Short legitimate domains that happen to be 1–2 edits
/// away from a brand name.
class LookalikeDomainRule implements RiskRule {
  /// Creates a [LookalikeDomainRule].
  const LookalikeDomainRule({
    TextNormalizer normalizer = const TextNormalizer(),
  }) : _normalizer = normalizer;

  final TextNormalizer _normalizer;

  @override
  String get id => 'U11';

  @override
  SignalCategory get category => SignalCategory.url;

  @override
  List<Signal> evaluate(ScanContext ctx) {
    for (final url in ctx.urls) {
      if (url.isIpHost || _isOfficialDomain(ctx, url)) continue;

      final sld = url.registrableDomain.split('.').first;
      final foldedSld = _normalizer.foldHostConfusables(sld);

      for (final brand in ctx.config.brands) {
        if (_matchesLookalike(foldedSld, brand)) {
          return <Signal>[
            Signal(
              id: id,
              category: category,
              weight: 30,
              evidence: 'lookalike:${brand.brand}:${url.registrableDomain}',
              explanationKey: 'signal_U11_explain',
            ),
          ];
        }
      }
    }
    return const <Signal>[];
  }

  bool _matchesLookalike(String foldedSld, BrandEntry brand) {
    final targets = <String>[
      for (final d in brand.officialDomains)
        if (d != 'TODO_HUMAN_VERIFY')
          _normalizer.foldHostConfusables(d.split('.').first),
      for (final kw in brand.keywords) _normalizer.foldHostConfusables(kw),
    ];

    for (final target in targets) {
      if (target.length < 4) continue;
      if (foldedSld == target) {
        // Exact match after confusable folding (e.g. "arnazon" -> "amazon",
        // "paytrn" -> "paytm") when it wasn't an official domain.
        return true;
      }
      final maxDist = target.length >= 6 ? 2 : 1;
      if ((foldedSld.length - target.length).abs() <= maxDist) {
        final dist = _levenshtein(foldedSld, target);
        if (dist > 0 && dist <= maxDist) {
          return true;
        }
      }
    }
    return false;
  }

  static int _levenshtein(String a, String b) {
    if (a == b) return 0;
    if (a.isEmpty) return b.length;
    if (b.isEmpty) return a.length;

    var prev = List<int>.generate(b.length + 1, (i) => i);
    var curr = List<int>.filled(b.length + 1, 0);

    for (var i = 1; i <= a.length; i++) {
      curr[0] = i;
      for (var j = 1; j <= b.length; j++) {
        final cost = a.codeUnitAt(i - 1) == b.codeUnitAt(j - 1) ? 0 : 1;
        curr[j] = math.min(
          math.min(curr[j - 1] + 1, prev[j] + 1),
          prev[j - 1] + cost,
        );
      }
      final tmp = prev;
      prev = curr;
      curr = tmp;
    }
    return prev[b.length];
  }
}

/// U12: Direct `.apk` download or path hinting at APK sideloading.
///
/// False-positive risk: Legitimate open-source Android app release pages.
class ApkDownloadUrlRule implements RiskRule {
  /// Creates an [ApkDownloadUrlRule].
  const ApkDownloadUrlRule();

  @override
  String get id => 'U12';

  @override
  SignalCategory get category => SignalCategory.url;

  static final RegExp _apkRegex = RegExp(r'(?:\.apk\b|/apk\b|-apk\b)');

  @override
  List<Signal> evaluate(ScanContext ctx) {
    for (final url in ctx.urls) {
      if (_apkRegex.hasMatch(url.path)) {
        return <Signal>[
          Signal(
            id: id,
            category: category,
            weight: 35,
            evidence: 'apk_path:${url.host}',
            explanationKey: 'signal_U12_explain',
          ),
        ];
      }
    }
    return const <Signal>[];
  }
}

/// U13: Telegram or WhatsApp invite/contact link (`t.me`, `wa.me`, etc.).
///
/// False-positive risk: Legitimate community groups and customer support links.
class MessagingInviteUrlRule implements RiskRule {
  /// Creates a [MessagingInviteUrlRule].
  const MessagingInviteUrlRule();

  @override
  String get id => 'U13';

  @override
  SignalCategory get category => SignalCategory.url;

  @override
  List<Signal> evaluate(ScanContext ctx) {
    for (final url in ctx.urls) {
      if (ctx.config.messagingInviteHosts.contains(url.host) ||
          ctx.config.messagingInviteHosts.contains(url.registrableDomain)) {
        return <Signal>[
          Signal(
            id: id,
            category: category,
            weight: 10,
            evidence: 'invite:${url.host}',
            explanationKey: 'signal_U13_explain',
          ),
        ];
      }
    }
    return const <Signal>[];
  }
}

/// All offline URL rules (`U01`–`U13`).
const List<RiskRule> allUrlRules = <RiskRule>[
  UrlShortenerRule(),
  RawIpHostRule(),
  HomographHostRule(),
  UserinfoInUrlRule(),
  DeepSubdomainRule(),
  HighAbuseTldRule(),
  NonHttpsRule(),
  BrandImpersonationDomainRule(),
  SuspiciousUrlStructureRule(),
  CredentialPathRule(),
  LookalikeDomainRule(),
  ApkDownloadUrlRule(),
  MessagingInviteUrlRule(),
];
