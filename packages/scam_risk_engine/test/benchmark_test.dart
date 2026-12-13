import 'package:scam_risk_engine/scam_risk_engine.dart';
import 'package:test/test.dart';

void main() {
  const engine = ScamRiskEngine();

  test('evaluates 1,000 messages under 5 ms per message', () {
    const sample =
        'SBI: Your account will be blocked today. '
        'Update KYC now http://sbi-kyc-update.xyz/login?id=123';

    final sw = Stopwatch()..start();
    for (var i = 0; i < 1000; i++) {
      final ctx = ScanContext.fromText(sample);
      final result = engine.assess(ctx);
      expect(result.verdict, RiskVerdict.highRisk);
    }
    sw.stop();

    final avgMs = sw.elapsedMicroseconds / 1000 / 1000;
    expect(avgMs, lessThan(5.0));
  });
}
