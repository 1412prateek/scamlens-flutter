import 'package:meta/meta.dart';

/// Brand entry for impersonation and lookalike checks (U08, U11, I02).
@immutable
class BrandEntry {
  /// Creates a [BrandEntry].
  const BrandEntry({
    required this.brand,
    required this.keywords,
    required this.officialDomains,
  });

  /// Display name of the brand.
  final String brand;

  /// Keywords associated with this brand in domain names.
  final List<String> keywords;

  /// Verified official registrable domains (never guessed; `TODO_HUMAN_VERIFY`
  /// until verified by the human owner).
  final List<String> officialDomains;

  /// Returns `true` if [registrableDomain] is a verified official domain.
  bool matchesOfficialDomain(String registrableDomain) {
    final lower = registrableDomain.toLowerCase();
    return officialDomains.any(
      (d) => d != 'TODO_HUMAN_VERIFY' && d.toLowerCase() == lower,
    );
  }
}

/// Default pure-Dart data tables for risk engine rules.
abstract final class DefaultEngineData {
  /// Known URL shortener hosts (U01).
  static const Set<String> urlShorteners = <String>{
    'bit.ly',
    'tinyurl.com',
    'cutt.ly',
    'rb.gy',
    'is.gd',
    'tiny.cc',
    'shorturl.at',
    'rebrand.ly',
    't.co',
    'ow.ly',
    'goo.gl',
    'v.gd',
    'cli.re',
  };

  /// High-abuse TLDs (U06).
  static const Set<String> highAbuseTlds = <String>{
    'top',
    'xyz',
    'click',
    'icu',
    'vip',
    'buzz',
    'cfd',
    'sbs',
    'cyou',
    'rest',
    'tk',
    'ml',
    'ga',
    'cf',
    'gq',
    'work',
    'loan',
  };

  /// Credential/verification keywords in host or path (U10).
  static const List<String> credentialPathWords = <String>[
    'login',
    'signin',
    'verify',
    'kyc',
    'update',
    'secure',
    'claim',
    'refund',
    'reward',
    'auth',
    'password',
    'unlock',
  ];

  /// Messaging / invite hosts (U13).
  static const Set<String> messagingInviteHosts = <String>{
    't.me',
    'telegram.me',
    'wa.me',
    'chat.whatsapp.com',
    'api.whatsapp.com',
  };

  /// Default brand entries (officialDomains kept as `TODO_HUMAN_VERIFY`).
  static const List<BrandEntry> brands = <BrandEntry>[
    BrandEntry(
      brand: 'SBI',
      keywords: <String>['sbi', 'onlinesbi', 'yono'],
      officialDomains: <String>['TODO_HUMAN_VERIFY'],
    ),
    BrandEntry(
      brand: 'HDFC',
      keywords: <String>['hdfc', 'hdfcbank'],
      officialDomains: <String>['TODO_HUMAN_VERIFY'],
    ),
    BrandEntry(
      brand: 'ICICI',
      keywords: <String>['icici', 'icicibank', 'imobile'],
      officialDomains: <String>['TODO_HUMAN_VERIFY'],
    ),
    BrandEntry(
      brand: 'Axis',
      keywords: <String>['axisbank'],
      officialDomains: <String>['TODO_HUMAN_VERIFY'],
    ),
    BrandEntry(
      brand: 'Kotak',
      keywords: <String>['kotak', 'kotakbank'],
      officialDomains: <String>['TODO_HUMAN_VERIFY'],
    ),
    BrandEntry(
      brand: 'PNB',
      keywords: <String>['pnb', 'punjabnationalbank'],
      officialDomains: <String>['TODO_HUMAN_VERIFY'],
    ),
    BrandEntry(
      brand: 'Paytm',
      keywords: <String>['paytm'],
      officialDomains: <String>['TODO_HUMAN_VERIFY'],
    ),
    BrandEntry(
      brand: 'PhonePe',
      keywords: <String>['phonepe'],
      officialDomains: <String>['TODO_HUMAN_VERIFY'],
    ),
    BrandEntry(
      brand: 'Google Pay',
      keywords: <String>['gpay', 'googlepay'],
      officialDomains: <String>['TODO_HUMAN_VERIFY'],
    ),
    BrandEntry(
      brand: 'NPCI / UPI',
      keywords: <String>['npci', 'bhim'],
      officialDomains: <String>['TODO_HUMAN_VERIFY'],
    ),
    BrandEntry(
      brand: 'Amazon',
      keywords: <String>['amazon', 'amzn'],
      officialDomains: <String>['TODO_HUMAN_VERIFY'],
    ),
    BrandEntry(
      brand: 'Flipkart',
      keywords: <String>['flipkart'],
      officialDomains: <String>['TODO_HUMAN_VERIFY'],
    ),
    BrandEntry(
      brand: 'India Post',
      keywords: <String>['indiapost', 'india-post'],
      officialDomains: <String>['TODO_HUMAN_VERIFY'],
    ),
    BrandEntry(
      brand: 'Delhivery',
      keywords: <String>['delhivery'],
      officialDomains: <String>['TODO_HUMAN_VERIFY'],
    ),
    BrandEntry(
      brand: 'Blue Dart',
      keywords: <String>['bluedart', 'blue-dart'],
      officialDomains: <String>['TODO_HUMAN_VERIFY'],
    ),
    BrandEntry(
      brand: 'DTDC',
      keywords: <String>['dtdc'],
      officialDomains: <String>['TODO_HUMAN_VERIFY'],
    ),
    BrandEntry(
      brand: 'IRCTC',
      keywords: <String>['irctc'],
      officialDomains: <String>['TODO_HUMAN_VERIFY'],
    ),
    BrandEntry(
      brand: 'EPFO',
      keywords: <String>['epfo', 'epfindia'],
      officialDomains: <String>['TODO_HUMAN_VERIFY'],
    ),
    BrandEntry(
      brand: 'Income Tax',
      keywords: <String>['incometax'],
      officialDomains: <String>['TODO_HUMAN_VERIFY'],
    ),
    BrandEntry(
      brand: 'UIDAI / Aadhaar',
      keywords: <String>['uidai', 'aadhaar', 'aadhar'],
      officialDomains: <String>['TODO_HUMAN_VERIFY'],
    ),
    BrandEntry(
      brand: 'Jio',
      keywords: <String>['jio', 'myjio'],
      officialDomains: <String>['TODO_HUMAN_VERIFY'],
    ),
    BrandEntry(
      brand: 'Airtel',
      keywords: <String>['airtel'],
      officialDomains: <String>['TODO_HUMAN_VERIFY'],
    ),
    BrandEntry(
      brand: 'Vi',
      keywords: <String>['myvi', 'vodafoneidea'],
      officialDomains: <String>['TODO_HUMAN_VERIFY'],
    ),
    BrandEntry(
      brand: 'Meesho',
      keywords: <String>['meesho'],
      officialDomains: <String>['TODO_HUMAN_VERIFY'],
    ),
    BrandEntry(
      brand: 'Myntra',
      keywords: <String>['myntra'],
      officialDomains: <String>['TODO_HUMAN_VERIFY'],
    ),
  ];
}
