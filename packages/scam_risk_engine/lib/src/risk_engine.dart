import 'package:meta/meta.dart';
import 'package:scam_risk_engine/src/models/engine_config.dart';
import 'package:scam_risk_engine/src/models/reputation.dart';
import 'package:scam_risk_engine/src/models/signal.dart';
import 'package:scam_risk_engine/src/normalizer/text_normalizer.dart';
import 'package:scam_risk_engine/src/url/parsed_url.dart';
import 'package:scam_risk_engine/src/url/url_extractor.dart';

/// Allowed risk verdicts produced by [RiskEngine].
///
/// Never includes a "safe" verdict.
enum RiskVerdict {
  /// Matched a reputable threat feed or Safe Browsing.
  confirmedThreat,

  /// High risk score (>= 45).
  highRisk,

  /// Suspicious score (20..44).
  suspicious,

  /// Low signals (< 20) and analyzable content; not a guarantee of safety.
  lowSignals,

  /// Nothing analyzable (empty/unreadable).
  unknown,
}

/// Input context passed to [RiskEngine.assess] and individual rules.
@immutable
class ScanContext {
  /// Creates a [ScanContext].
  const ScanContext({
    required this.text,
    this.normalizedText = '',
    this.urls = const <ParsedUrl>[],
    this.config = const EngineConfig(),
    this.hadZeroWidth = false,
    this.hadConfusables = false,
  });

  /// Convenience factory that normalizes [rawText] and extracts URLs.
  factory ScanContext.fromText(
    String rawText, {
    EngineConfig config = const EngineConfig(),
  }) {
    const normalizer = TextNormalizer();
    const extractor = UrlExtractor();
    final meta = normalizer.normalizeWithMeta(rawText);
    final urls = extractor.extract(rawText);
    return ScanContext(
      text: rawText,
      normalizedText: meta.normalized,
      urls: urls,
      config: config,
      hadZeroWidth: meta.hadZeroWidth,
      hadConfusables: meta.hadConfusables,
    );
  }

  /// Original raw text.
  final String text;

  /// Normalized text produced by [TextNormalizer].
  final String normalizedText;

  /// Parsed URLs extracted from [text].
  final List<ParsedUrl> urls;

  /// Rule configuration and allowlists.
  final EngineConfig config;

  /// Whether zero-width evasion characters were stripped during normalization.
  final bool hadZeroWidth;

  /// Whether Cyrillic/Greek confusable characters were folded.
  final bool hadConfusables;
}

/// Result of a deterministic [RiskEngine.assess] evaluation.
@immutable
class RiskAssessment {
  /// Creates a [RiskAssessment].
  const RiskAssessment({
    required this.verdict,
    required this.score,
    required this.engineVersion,
    this.signals = const <Signal>[],
  });

  /// Assigned risk verdict.
  final RiskVerdict verdict;

  /// Numeric risk score in the range 0..100.
  final int score;

  /// Version identifier of the engine ruleset.
  final String engineVersion;

  /// Emitted risk and info signals.
  final List<Signal> signals;
}

/// Pure-Dart deterministic risk assessment interface.
// Interface kept for dependency injection and test faking.
// ignore: one_member_abstracts
abstract interface class RiskEngine {
  /// Evaluates [context] (and optional [reputation]) and returns a
  /// [RiskAssessment].
  RiskAssessment assess(ScanContext context, {Reputation? reputation});
}
