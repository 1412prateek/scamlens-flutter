import 'package:scam_risk_engine/src/risk_engine.dart';
import 'package:scam_risk_engine/src/rules/payment_rules.dart';
import 'package:scam_risk_engine/src/rules/risk_rule.dart';
import 'package:test/test.dart';

void _expectRule({
  required RiskRule rule,
  required List<(String name, String text, bool shouldFire)> cases,
}) {
  for (final (name, text, shouldFire) in cases) {
    test('${rule.id}: $name', () {
      final ctx = ScanContext.fromText(text);
      final signals = rule.evaluate(ctx);
      if (shouldFire) {
        expect(signals.map((s) => s.id), contains(rule.id));
      } else {
        expect(signals, isEmpty);
      }
    });
  }
}

void main() {
  group('Payment rules P01-P03', () {
    _expectRule(
      rule: const UpiLinkOrIdRule(),
      cases: const [
        ('upi link', 'Pay via upi://pay?pa=scam@okaxis&am=500', true),
        ('upi id', 'Send money to verify@ybl immediately', true),
        ('https link', 'Track at https://amazon.in/orders', false),
        ('plain text', 'See you at 8pm', false),
      ],
    );

    _expectRule(
      rule: const QrReceiveMoneyRule(),
      cases: const [
        ('en qr', 'Scan this QR to receive ₹2000 refund', true),
        ('hi qr', 'पैसे प्राप्त करने के लिए यह QR स्कैन करें', true),
        ('merchant qr', 'Scan QR at the shop counter to pay', false),
        ('plain text', 'Refund processed to your bank', false),
      ],
    );

    _expectRule(
      rule: const TokenFeeRule(),
      cases: const [
        ('en token', 'Pay ₹5 to release delivery of your parcel', true),
        ('rs token', 'Send Rs 10 to release your prize', true),
        ('normal price', 'Dinner bill is ₹850 total', false),
        ('free', 'No fee required', false),
      ],
    );
  });
}
