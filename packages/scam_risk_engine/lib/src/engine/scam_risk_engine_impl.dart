import 'dart:math' as math;

import 'package:scam_risk_engine/src/models/reputation.dart';
import 'package:scam_risk_engine/src/models/signal.dart';
import 'package:scam_risk_engine/src/risk_engine.dart';
import 'package:scam_risk_engine/src/rules/content_rules.dart';
import 'package:scam_risk_engine/src/rules/payment_rules.dart';
import 'package:scam_risk_engine/src/rules/risk_rule.dart';
import 'package:scam_risk_engine/src/rules/url_rules.dart';

/// Deterministic pure-Dart implementation of [RiskEngine].
class ScamRiskEngine implements RiskEngine {
  /// Creates a [ScamRiskEngine].
  const ScamRiskEngine({List<RiskRule>? rules})
    : _rules = rules ?? _defaultRules;

  /// Current ruleset version.
  static const String currentVersion = '0.1.0';

  static const List<RiskRule> _defaultRules = <RiskRule>[
    ...allUrlRules,
    ...allContentRules,
    ...allPaymentRules,
  ];

  static final RegExp _devanagariRegex = RegExp(r'[\u0900-\u097F]');
  static final RegExp _latinRegex = RegExp('[a-zA-Z]');

  final List<RiskRule> _rules;

  @override
  RiskAssessment assess(ScanContext context, {Reputation? reputation}) {
    if (context.normalizedText.isEmpty &&
        context.urls.isEmpty &&
        reputation?.status != ReputationStatus.threatFound) {
      return const RiskAssessment(
        verdict: RiskVerdict.unknown,
        score: 0,
        engineVersion: currentVersion,
      );
    }

    final signals = <Signal>[];
    for (final rule in _rules) {
      signals.addAll(rule.evaluate(context));
    }

    _mergeReputation(signals, reputation);
    _addInfoSignals(signals, context, reputation);
    _applyCombinationBonus(signals);

    final totalWeight = signals.fold<int>(0, (sum, s) => sum + s.weight);
    final score = math.min(100, totalWeight);

    final verdict = _mapVerdict(score: score, reputation: reputation);

    return RiskAssessment(
      verdict: verdict,
      score: score,
      engineVersion: currentVersion,
      signals: List<Signal>.unmodifiable(signals),
    );
  }

  void _mergeReputation(List<Signal> signals, Reputation? reputation) {
    if (reputation == null) return;

    if (reputation.status == ReputationStatus.threatFound) {
      signals.add(
        Signal(
          id: 'D03',
          category: SignalCategory.domain,
          weight: 0,
          evidence: 'feed_match:${reputation.matchedSources.join(',')}',
          explanationKey: 'signal_D03_explain',
        ),
      );
    }

    final age = reputation.domainAgeDays;
    if (age != null) {
      if (age < 30) {
        signals.add(
          Signal(
            id: 'D01',
            category: SignalCategory.domain,
            weight: 25,
            evidence: 'domain_age_days:$age',
            explanationKey: 'signal_D01_explain',
          ),
        );
      } else if (age <= 180) {
        signals.add(
          Signal(
            id: 'D02',
            category: SignalCategory.domain,
            weight: 10,
            evidence: 'domain_age_days:$age',
            explanationKey: 'signal_D02_explain',
          ),
        );
      }
    }

    if (reputation.redirectHops > 2 || reputation.crossesRegistrableDomains) {
      signals.add(
        Signal(
          id: 'U14',
          category: SignalCategory.url,
          weight: 10,
          evidence: 'redirects:${reputation.redirectHops}',
          explanationKey: 'signal_U14_explain',
        ),
      );
    }
  }

  void _addInfoSignals(
    List<Signal> signals,
    ScanContext context,
    Reputation? reputation,
  ) {
    if (reputation == null ||
        reputation.status == ReputationStatus.unavailable) {
      signals.add(
        const Signal(
          id: 'I01',
          category: SignalCategory.info,
          weight: 0,
          evidence: 'online_checks_unavailable',
          explanationKey: 'signal_I01_explain',
        ),
      );
    }

    for (final url in context.urls) {
      for (final brand in context.config.brands) {
        if (brand.matchesOfficialDomain(url.registrableDomain)) {
          signals.add(
            Signal(
              id: 'I02',
              category: SignalCategory.info,
              weight: 0,
              evidence: 'official_domain:${brand.brand}',
              explanationKey: 'signal_I02_explain',
            ),
          );
          break;
        }
      }
    }

    final lang = _detectLanguage(context.normalizedText);
    if (lang != null) {
      signals.add(
        Signal(
          id: 'I03',
          category: SignalCategory.info,
          weight: 0,
          evidence: 'lang:$lang',
          explanationKey: 'signal_I03_explain',
        ),
      );
    }
  }

  void _applyCombinationBonus(List<Signal> signals) {
    final categories = <SignalCategory>{};
    for (final signal in signals) {
      if (signal.category != SignalCategory.info &&
          signal.category != SignalCategory.combination) {
        categories.add(signal.category);
      }
    }
    if (categories.length >= 3) {
      signals.add(
        Signal(
          id: 'X01',
          category: SignalCategory.combination,
          weight: 10,
          evidence: 'categories:${categories.length}',
          explanationKey: 'signal_X01_explain',
        ),
      );
    }
  }

  String? _detectLanguage(String text) {
    if (text.isEmpty) return null;
    final hasHi = _devanagariRegex.hasMatch(text);
    final hasEn = _latinRegex.hasMatch(text);
    if (hasHi && hasEn) return 'mixed';
    if (hasHi) return 'hi';
    if (hasEn) return 'en';
    return null;
  }

  RiskVerdict _mapVerdict({
    required int score,
    required Reputation? reputation,
  }) {
    if (reputation?.status == ReputationStatus.threatFound) {
      return RiskVerdict.confirmedThreat;
    }
    if (score >= 45) return RiskVerdict.highRisk;
    if (score >= 20) return RiskVerdict.suspicious;
    return RiskVerdict.lowSignals;
  }
}
