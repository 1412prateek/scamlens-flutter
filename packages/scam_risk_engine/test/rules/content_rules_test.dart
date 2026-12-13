import 'package:scam_risk_engine/src/risk_engine.dart';
import 'package:scam_risk_engine/src/rules/content_rules.dart';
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
  group('Content rules C01-C10', () {
    _expectRule(
      rule: const UrgencyRule(),
      cases: const [
        ('en urgency', 'Act immediately within 24 hours', true),
        ('hi urgency', 'तुरंत अपडेट करें', true),
        ('hinglish urgency', 'Aaj raat bill update karein', true),
        ('calm text', 'Hi, dinner at 8?', false),
        ('hindi greeting', 'नमस्ते, आप कैसे हैं?', false),
      ],
    );

    _expectRule(
      rule: const ThreatPenaltyRule(),
      cases: const [
        ('en block', 'Your account will be blocked today', true),
        ('hi block', 'आपका खाता बंद हो जाएगा', true),
        ('digital arrest', 'You are under digital arrest', true),
        ('benign order', 'Your order has shipped', false),
        ('benign chat', 'Let us meet tomorrow', false),
      ],
    );

    _expectRule(
      rule: const AuthorityImpersonationRule(),
      cases: const [
        ('cbi', 'I am from CBI calling about a case', true),
        ('hi police', 'मैं पुलिस साइबर सेल से बोल रहा हूं', true),
        ('friend', 'Meet me at the coffee shop', false),
        ('delivery', 'Your package arrived at reception', false),
      ],
    );

    _expectRule(
      rule: const CredentialRequestRule(),
      cases: const [
        ('ask otp', 'Please share your OTP to complete KYC', true),
        ('hi ask pin', 'अपना OTP भेजें अभी', true),
        (
          'legit otp warning',
          'Your OTP for login is 482910. Do not share it with anyone.',
          false,
        ),
        ('plain text', 'Have a nice day', false),
      ],
    );

    _expectRule(
      rule: const AdvanceFeeRule(),
      cases: const [
        ('processing fee', 'Send processing fee to claim prize', true),
        ('customs fee', 'Pay customs fee to release parcel', true),
        ('free delivery', 'Free delivery on orders above 499', false),
        ('salary', 'Monthly salary credited', false),
      ],
    );

    _expectRule(
      rule: const PrizeLotteryRule(),
      cases: const [
        ('kbc', 'Congratulations! You won 25 lakh KBC lottery', true),
        ('hi lottery', 'बधाई हो आपने लॉटरी इनाम जीता है', true),
        ('birthday', 'Happy birthday! Have a great year', false),
        ('meeting', 'Team sync at 4pm', false),
      ],
    );

    _expectRule(
      rule: const JobTaskScamRule(),
      cases: const [
        ('wfh daily', 'Work from home, earn ₹3000/day, join Telegram', true),
        ('hi wfh', 'घर बैठे काम करें और 2000/day कमाएं', true),
        ('office job', 'Software engineer interview at 10am', false),
        ('chat', 'Message me on Telegram later', false),
      ],
    );

    _expectRule(
      rule: const KycUpdateRule(),
      cases: const [
        ('en kyc', 'Update KYC now or account will expire', true),
        ('hi kyc', 'अभी केवाईसी अपडेट करें वरना खाता बंद', true),
        ('news', 'Read about banking tips today', false),
        ('greeting', 'Good morning everyone', false),
      ],
    );

    _expectRule(
      rule: const RemoteAccessOrApkInstallRule(),
      cases: const [
        ('anydesk', 'Install AnyDesk for support', true),
        ('apk install', 'Download RTO challan apk now', true),
        ('play store', 'Update from official store', false),
        ('plain', 'Call me back when free', false),
      ],
    );

    _expectRule(
      rule: const UtilityDisconnectionRule(),
      cases: const [
        ('en power', 'Your electricity will be disconnected tonight', true),
        ('hinglish', 'Aapka bijli connection aaj raat kat jayega', true),
        ('hi power', 'आपका बिजली कनेक्शन कट जाएगा', true),
        ('paid bill', 'Thank you for paying your bill', false),
        ('weather', 'Heavy rain expected tonight', false),
      ],
    );
  });
}
