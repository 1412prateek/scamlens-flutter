import 'package:scam_risk_engine/scam_risk_engine.dart';
import 'package:test/test.dart';

class _StubRiskEngine implements RiskEngine {
  @override
  RiskAssessment assess(ScanContext context, {Reputation? reputation}) {
    return const RiskAssessment(
      verdict: RiskVerdict.unknown,
      score: 0,
      engineVersion: '0.1.0',
    );
  }
}

void main() {
  test('RiskEngine interface can be implemented and assessed', () {
    final RiskEngine engine = _StubRiskEngine();
    final assessment = engine.assess(const ScanContext(text: ''));

    expect(assessment.verdict, RiskVerdict.unknown);
    expect(assessment.score, 0);
    expect(assessment.engineVersion, '0.1.0');
  });
}
