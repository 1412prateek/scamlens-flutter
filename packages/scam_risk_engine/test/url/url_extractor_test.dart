import 'package:scam_risk_engine/src/url/url_extractor.dart';
import 'package:test/test.dart';

void main() {
  const extractor = UrlExtractor();

  group('UrlExtractor & UrlParser', () {
    test('extracts standard https URL and strips query', () {
      final urls = extractor.extract(
        'Track at https://www.amazon.in/orders/123?token=secret#top.',
      );

      expect(urls, hasLength(1));
      final u = urls.first;
      expect(u.scheme, 'https');
      expect(u.host, 'www.amazon.in');
      expect(u.registrableDomain, 'amazon.in');
      expect(u.tld, 'in');
      expect(u.subdomainLabels, ['www']);
      expect(u.path, '/orders/123');
      expect(u.hasQuery, isTrue);
    });

    test('handles hxxp/hxxps defanged URLs and trailing punctuation', () {
      final urls = extractor.extract(
        'Click (hxxp://india-post-redelivery.top/pay)!',
      );

      expect(urls, hasLength(1));
      expect(urls.first.scheme, 'http');
      expect(urls.first.host, 'india-post-redelivery.top');
      expect(urls.first.path, '/pay');
    });

    test('handles scheme-less URLs and zero-width evasion', () {
      final urls = extractor.extract(
        'Join b\u200Bi\u200Ct.ly/3xYz or sbi-kyc-update.xyz/login',
      );

      expect(urls, hasLength(2));
      expect(urls[0].host, 'bit.ly');
      expect(urls[0].path, '/3xyz');
      expect(urls[1].host, 'sbi-kyc-update.xyz');
      expect(urls[1].path, '/login');
    });

    test('handles spaced dots in obfuscated host', () {
      final urls = extractor.extract('Visit bit . ly/offer-now');

      expect(urls, hasLength(1));
      expect(urls.first.host, 'bit.ly');
      expect(urls.first.path, '/offer-now');
    });

    test('detects userinfo @ in URL authority without confusing UPI/email', () {
      final urls = extractor.extract(
        'Login http://bank.com@evil.tld/verify or pay user@okaxis',
      );

      expect(urls, hasLength(1));
      expect(urls.first.hasUserinfo, isTrue);
      expect(urls.first.host, 'evil.tld');
    });

    test('detects raw IP host', () {
      final urls = extractor.extract(
        'Download http://192.168.1.50:8080/rto.apk',
      );

      expect(urls, hasLength(1));
      expect(urls.first.isIpHost, isTrue);
      expect(urls.first.host, '192.168.1.50');
      expect(urls.first.path, '/rto.apk');
    });

    test('detects punycode xn-- and mixed-script homograph hosts', () {
      final puny = extractor.extract('https://xn--80ak6aa92e.com/login');
      expect(puny, hasLength(1));
      expect(puny.first.isPunycode, isTrue);

      final mixed = extractor.extract('https://\u0430mazon-offer.top/claim');
      expect(mixed, hasLength(1));
      expect(mixed.first.hasMixedScriptHost, isTrue);
      expect(mixed.first.host, 'amazon-offer.top');
    });

    test('handles multi-part public suffixes like co.in and gov.in', () {
      final urls = extractor.extract('https://a.b.c.onlinesbi.co.in/login');

      expect(urls, hasLength(1));
      expect(urls.first.registrableDomain, 'onlinesbi.co.in');
      expect(urls.first.subdomainLabels, ['a', 'b', 'c']);
    });
  });
}
