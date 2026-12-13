import 'package:scam_risk_engine/scam_risk_engine.dart';
import 'package:test/test.dart';

void main() {
  const engine = ScamRiskEngine();

  group('ScamRiskEngine scorer & verdicts', () {
    test('empty input returns unknown', () {
      final result = engine.assess(ScanContext.fromText('   '));
      expect(result.verdict, RiskVerdict.unknown);
      expect(result.score, 0);
    });

    test(
      'reputation threatFound forces confirmedThreat regardless of score',
      () {
        final result = engine.assess(
          ScanContext.fromText('https://example.com'),
          reputation: const Reputation(
            status: ReputationStatus.threatFound,
            matchedSources: <String>['openphish'],
          ),
        );
        expect(result.verdict, RiskVerdict.confirmedThreat);
        expect(result.signals.map((s) => s.id), contains('D03'));
      },
    );

    test('noneFound never lowers score and unavailable adds I01', () {
      final offline = engine.assess(ScanContext.fromText('Hi, dinner at 8?'));
      expect(offline.verdict, RiskVerdict.lowSignals);
      expect(offline.signals.map((s) => s.id), contains('I01'));

      final online = engine.assess(
        ScanContext.fromText('Hi, dinner at 8?'),
        reputation: const Reputation(status: ReputationStatus.noneFound),
      );
      expect(online.verdict, RiskVerdict.lowSignals);
      expect(online.signals.map((s) => s.id), isNot(contains('I01')));
    });

    test('combination bonus X01 triggers when >= 3 categories fire', () {
      final result = engine.assess(
        ScanContext.fromText(
          'Your parcel is on hold. Pay ₹5 to release delivery. '
          'http://india-post-redelivery.top/pay',
        ),
      );
      expect(result.verdict, RiskVerdict.highRisk);
      expect(result.signals.map((s) => s.id), contains('X01'));
    });

    test('caps score at 100', () {
      final result = engine.assess(
        ScanContext.fromText(
          'CBI digital arrest! Share OTP immediately! '
          'Pay ₹5 to release parcel via upi://pay?pa=a@ybl '
          'http://bank.com@sbi-kyc.top/rto.apk',
        ),
        reputation: const Reputation(
          status: ReputationStatus.noneFound,
          domainAgeDays: 2,
          redirectHops: 4,
        ),
      );
      expect(result.score, 100);
      expect(result.verdict, RiskVerdict.highRisk);
    });
  });
}
