import 'package:scam_risk_engine/src/models/signal.dart';
import 'package:scam_risk_engine/src/risk_engine.dart';
import 'package:scam_risk_engine/src/rules/risk_rule.dart';

/// P01: `upi://pay` / UPI collect link or UPI ID in an unsolicited message.
///
/// False-positive risk: Legitimate peer-to-peer payment requests from known
/// contacts.
class UpiLinkOrIdRule implements RiskRule {
  /// Creates a [UpiLinkOrIdRule].
  const UpiLinkOrIdRule();

  @override
  String get id => 'P01';

  @override
  SignalCategory get category => SignalCategory.payment;

  static final RegExp _upiScheme = RegExp('upi://(?:pay|collect)');
  static final RegExp _upiId = RegExp(
    r'\b[a-z0-9._-]+@(?:okaxis|okicici|okhdfcbank|oksbi|ybl|ibl|axl|paytm|upi|apl|fbl)\b',
  );

  @override
  List<Signal> evaluate(ScanContext ctx) {
    final text = ctx.normalizedText;
    if (_upiScheme.hasMatch(text) || _upiId.hasMatch(text)) {
      return <Signal>[
        Signal(
          id: id,
          category: category,
          weight: 25,
          evidence: 'upi_payment_target',
          explanationKey: 'signal_P01_explain',
        ),
      ];
    }
    return const <Signal>[];
  }
}

/// P02: "Scan this QR to RECEIVE money" social-engineering pattern.
///
/// False-positive risk: Very low; receiving money via UPI never requires
/// scanning a QR code and entering a PIN.
class QrReceiveMoneyRule implements RiskRule {
  /// Creates a [QrReceiveMoneyRule].
  const QrReceiveMoneyRule();

  @override
  String get id => 'P02';

  @override
  SignalCategory get category => SignalCategory.payment;

  static final RegExp _pattern = RegExp(
    '(?:scan|स्कैन).{0,35}(?:qr|क्यूआर).{0,35}'
    '(?:receive|get|claim|refund|cashback|प्राप्त|रिफंड|मिलेंगे)|'
    '(?:qr|क्यूआर).{0,30}(?:receive|प्राप्त).{0,20}'
    '(?:money|amount|refund|रुपये|पैसे)|'
    '(?:receive|प्राप्त|रिफंड).{0,35}(?:qr|क्यूआर).{0,25}(?:scan|स्कैन)',
  );

  @override
  List<Signal> evaluate(ScanContext ctx) {
    if (!_pattern.hasMatch(ctx.normalizedText)) return const <Signal>[];
    return <Signal>[
      Signal(
        id: id,
        category: category,
        weight: 30,
        evidence: 'qr_to_receive_money',
        explanationKey: 'signal_P02_explain',
      ),
    ];
  }
}

/// P03: Tiny token fee (₹1–₹20) to release a parcel, refund, or prize.
///
/// False-positive risk: Legitimate ₹1–₹2 card-verification micro-charges from
/// verified merchants.
class TokenFeeRule implements RiskRule {
  /// Creates a [TokenFeeRule].
  const TokenFeeRule();

  @override
  String get id => 'P03';

  @override
  SignalCategory get category => SignalCategory.payment;

  static final RegExp _pattern = RegExp(
    r'(?:pay|send|transfer|₹|rs\.?)\s*(?:₹|rs\.?)?\s*(?:[1-9]|1\d|20)\b'
    '.{0,35}(?:release|delivery|parcel|refund|prize|verify|redelivery|'
    'पार्सल|रिफंड)',
  );

  @override
  List<Signal> evaluate(ScanContext ctx) {
    if (!_pattern.hasMatch(ctx.normalizedText)) return const <Signal>[];
    return <Signal>[
      Signal(
        id: id,
        category: category,
        weight: 20,
        evidence: 'tiny_token_fee',
        explanationKey: 'signal_P03_explain',
      ),
    ];
  }
}

/// All payment rules (`P01`–`P03`).
const List<RiskRule> allPaymentRules = <RiskRule>[
  UpiLinkOrIdRule(),
  QrReceiveMoneyRule(),
  TokenFeeRule(),
];
