import 'package:scam_risk_engine/src/data/default_engine_data.dart';
import 'package:scam_risk_engine/src/models/engine_config.dart';
import 'package:scam_risk_engine/src/risk_engine.dart';
import 'package:scam_risk_engine/src/rules/risk_rule.dart';
import 'package:scam_risk_engine/src/rules/url_rules.dart';
import 'package:test/test.dart';

const _testConfig = EngineConfig(
  brands: <BrandEntry>[
    BrandEntry(
      brand: 'Amazon',
      keywords: <String>['amazon'],
      officialDomains: <String>['amazon.in', 'amazon.com'],
    ),
    BrandEntry(
      brand: 'SBI',
      keywords: <String>['sbi', 'onlinesbi'],
      officialDomains: <String>['onlinesbi.sbi', 'sbi.co.in'],
    ),
    BrandEntry(
      brand: 'Paytm',
      keywords: <String>['paytm'],
      officialDomains: <String>['paytm.com'],
    ),
  ],
);

void _expectRule({
  required RiskRule rule,
  required List<(String name, String text, bool shouldFire)> cases,
}) {
  for (final (name, text, shouldFire) in cases) {
    test('${rule.id}: $name', () {
      final ctx = ScanContext.fromText(text, config: _testConfig);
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
  group('URL rules U01-U13', () {
    _expectRule(
      rule: const UrlShortenerRule(),
      cases: const [
        ('bit.ly', 'Check https://bit.ly/3abc', true),
        ('tinyurl', 'See tinyurl.com/xyz', true),
        ('official domain', 'Track at https://www.amazon.in/orders', false),
        ('plain text', 'Hello world', false),
      ],
    );

    _expectRule(
      rule: const RawIpHostRule(),
      cases: const [
        ('ipv4', 'Open http://192.168.1.10/login', true),
        ('ipv4 with port', 'http://45.33.12.9:8080/pay', true),
        ('domain host', 'https://amazon.in', false),
        ('plain number', 'Order 12345', false),
      ],
    );

    _expectRule(
      rule: const HomographHostRule(),
      cases: const [
        ('punycode', 'https://xn--80ak6aa92e.com', true),
        ('mixed cyrillic', 'https://\u0430mazon.top', true),
        ('ascii domain', 'https://amazon.in', false),
        ('plain hindi', 'नमस्ते दोस्त', false),
      ],
    );

    _expectRule(
      rule: const UserinfoInUrlRule(),
      cases: const [
        ('bank@evil', 'http://bank.com@evil.tld/login', true),
        ('user@evil', 'https://user@phish.xyz', true),
        ('upi id only', 'Pay to ramesh@okaxis', false),
        ('normal https', 'https://amazon.in/dp/123', false),
      ],
    );

    _expectRule(
      rule: const DeepSubdomainRule(),
      cases: const [
        ('4 labels', 'https://a.b.c.d.evil.com/login', true),
        ('5 labels', 'https://s1.s2.s3.s4.s5.example.org', true),
        ('1 label', 'https://www.amazon.in', false),
        ('2 labels', 'https://pay.secure.example.com', false),
      ],
    );

    _expectRule(
      rule: const HighAbuseTldRule(),
      cases: const [
        ('.top', 'https://india-post.top/pay', true),
        ('.xyz', 'http://sbi-kyc.xyz', true),
        ('.in', 'https://amazon.in', false),
        ('.com', 'https://www.thehindu.com', false),
      ],
    );

    _expectRule(
      rule: const NonHttpsRule(),
      cases: const [
        ('http', 'http://example.com/pay', true),
        ('hxxp', 'hxxp://example.com/login', true),
        ('https', 'https://example.com/login', false),
        ('schemeless', 'amazon.in/orders', false),
      ],
    );

    _expectRule(
      rule: const BrandImpersonationDomainRule(),
      cases: const [
        ('sbi-kyc', 'http://sbi-kyc-update.xyz', true),
        ('amazon-offer', 'https://amazon-offer.top', true),
        ('official amazon', 'https://www.amazon.in/gp/cart', false),
        ('news article', 'https://www.thehindu.com/news/sbi-kyc-fraud', false),
      ],
    );

    _expectRule(
      rule: const SuspiciousUrlStructureRule(),
      cases: [
        ('3+ hyphens', 'https://sbi-kyc-update-now.com', true),
        ('length > 60', 'https://example.com/${'a' * 55}', true),
        ('short clean', 'https://amazon.in/orders', false),
        ('2 hyphens', 'https://my-bank-portal.com', false),
      ],
    );

    _expectRule(
      rule: const CredentialPathRule(),
      cases: const [
        ('/kyc', 'https://evil.com/kyc', true),
        ('/login', 'https://phish.example/login', true),
        ('official /login', 'https://www.amazon.in/login', false),
        ('normal path', 'https://www.thehindu.com/news', false),
      ],
    );

    _expectRule(
      rule: const LookalikeDomainRule(),
      cases: const [
        ('arnazon', 'https://arnazon-deals.com', false), // SLD is arnazon-deals
        ('arnazon sld', 'https://arnazon.com', true),
        ('amaz0n', 'https://amaz0n.co.in', true),
        ('official amazon', 'https://www.amazon.in', false),
        ('unrelated', 'https://www.thehindu.com', false),
      ],
    );

    _expectRule(
      rule: const ApkDownloadUrlRule(),
      cases: const [
        ('.apk', 'http://parivahan-challan.example/rto.apk', true),
        ('/apk path', 'https://evil.com/apk/install', true),
        ('normal path', 'https://amazon.in/app', false),
        ('plain text', 'Do not install unknown apps', false),
      ],
    );

    _expectRule(
      rule: const MessagingInviteUrlRule(),
      cases: const [
        ('t.me', 'Join t.me/xyzjobs', true),
        ('wa.me', 'Message https://wa.me/919876543210', true),
        ('official site', 'https://amazon.in', false),
        ('plain text', 'Call me on WhatsApp later', false),
      ],
    );
  });
}
