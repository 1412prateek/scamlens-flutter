import 'dart:convert';
import 'dart:io';

import 'package:scam_risk_engine/scam_risk_engine.dart';
import 'package:test/test.dart';

const _corpusTestConfig = EngineConfig(
  brands: <BrandEntry>[
    BrandEntry(
      brand: 'Amazon',
      keywords: <String>['amazon', 'amzn'],
      officialDomains: <String>['amazon.in', 'amazon.com'],
    ),
    BrandEntry(
      brand: 'SBI',
      keywords: <String>['sbi', 'onlinesbi'],
      officialDomains: <String>['onlinesbi.sbi', 'sbi.co.in'],
    ),
    BrandEntry(
      brand: 'HDFC',
      keywords: <String>['hdfc', 'hdfcbank'],
      officialDomains: <String>['hdfcbank.com'],
    ),
    BrandEntry(
      brand: 'Paytm',
      keywords: <String>['paytm'],
      officialDomains: <String>['paytm.com'],
    ),
    BrandEntry(
      brand: 'India Post',
      keywords: <String>['indiapost', 'india-post'],
      officialDomains: <String>['indiapost.gov.in'],
    ),
    BrandEntry(
      brand: 'Blue Dart',
      keywords: <String>['bluedart', 'blue-dart'],
      officialDomains: <String>['bluedart.com'],
    ),
    BrandEntry(
      brand: 'Jio',
      keywords: <String>['jio', 'myjio'],
      officialDomains: <String>['jio.com'],
    ),
    BrandEntry(
      brand: 'EPFO',
      keywords: <String>['epfo', 'epfindia'],
      officialDomains: <String>['epfindia.gov.in'],
    ),
    BrandEntry(
      brand: 'Income Tax',
      keywords: <String>['incometax'],
      officialDomains: <String>['incometax.gov.in'],
    ),
    BrandEntry(
      brand: 'Meesho',
      keywords: <String>['meesho'],
      officialDomains: <String>['meesho.com'],
    ),
  ],
);

int _verdictRank(RiskVerdict verdict) => switch (verdict) {
  RiskVerdict.unknown => 0,
  RiskVerdict.lowSignals => 1,
  RiskVerdict.suspicious => 2,
  RiskVerdict.highRisk => 3,
  RiskVerdict.confirmedThreat => 4,
};

RiskVerdict _parseVerdict(String raw) => RiskVerdict.values.byName(raw);

void main() {
  final file = File('test/corpus/samples.json');
  final rawList = jsonDecode(file.readAsStringSync()) as List<dynamic>;
  const engine = ScamRiskEngine();

  test('corpus has at least 60 samples', () {
    expect(rawList.length, greaterThanOrEqualTo(60));
  });

  group('Corpus expectations', () {
    for (final item in rawList) {
      final map = item as Map<String, dynamic>;
      final id = map['id'] as String;
      final label = map['label'] as String;
      final text = map['text'] as String;
      final expectedMin = _parseVerdict(
        map['expectedVerdictAtLeast'] as String,
      );
      final mustHave = (map['mustHave'] as List<dynamic>).cast<String>();
      final mustNotHave = (map['mustNotHave'] as List<dynamic>).cast<String>();

      test('$id ($label)', () {
        final ctx = ScanContext.fromText(text, config: _corpusTestConfig);
        final assessment = engine.assess(ctx);
        final signalIds = assessment.signals.map((s) => s.id).toSet();

        expect(
          _verdictRank(assessment.verdict),
          greaterThanOrEqualTo(_verdictRank(expectedMin)),
          reason:
              'Expected >= $expectedMin, got ${assessment.verdict} '
              '(score=${assessment.score}, signals=$signalIds)',
        );

        for (final req in mustHave) {
          expect(signalIds, contains(req), reason: 'Missing $req in $id');
        }
        for (final forbidden in mustNotHave) {
          expect(
            signalIds,
            isNot(contains(forbidden)),
            reason: 'Unexpected $forbidden in $id',
          );
        }

        if (label == 'benign') {
          expect(
            _verdictRank(assessment.verdict),
            lessThan(_verdictRank(RiskVerdict.highRisk)),
            reason: 'Benign sample $id must never be highRisk',
          );
        }
      });
    }
  });
}
