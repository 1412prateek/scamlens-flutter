import 'package:scam_risk_engine/src/models/signal.dart';
import 'package:scam_risk_engine/src/risk_engine.dart';
import 'package:scam_risk_engine/src/rules/risk_rule.dart';

/// C01: Urgency pressure language (English, Hindi, Hinglish).
///
/// False-positive risk: Legitimate bank alerts, flight reminders, or sale
/// deadlines also use "today" or "immediately".
class UrgencyRule implements RiskRule {
  /// Creates an [UrgencyRule].
  const UrgencyRule();

  @override
  String get id => 'C01';

  @override
  SignalCategory get category => SignalCategory.content;

  static final RegExp _pattern = RegExp(
    r'\b(immediately|urgent|urgently|within 24 hours?|act now|today|right now|'
    r'turant|abhi|aaj hi|aaj raat)\b|(तुरंत|अभी|आज ही|आज रात|24 घंटे)',
  );

  @override
  List<Signal> evaluate(ScanContext ctx) {
    final match = _pattern.firstMatch(ctx.normalizedText);
    if (match == null) return const <Signal>[];
    return <Signal>[
      Signal(
        id: id,
        category: category,
        weight: 10,
        evidence: 'urgency:${match.group(0)}',
        explanationKey: 'signal_C01_explain',
      ),
    ];
  }
}

/// C02: Threat or penalty (account block, legal action, arrest, disconnection).
///
/// False-positive risk: News articles or awareness advisories quoting scam
/// threats.
class ThreatPenaltyRule implements RiskRule {
  /// Creates a [ThreatPenaltyRule].
  const ThreatPenaltyRule();

  @override
  String get id => 'C02';

  @override
  SignalCategory get category => SignalCategory.content;

  static final RegExp _pattern = RegExp(
    r'(account\s+(?:will\s+be\s+)?(?:blocked|suspended|closed|deactivated|frozen)|'
    r'sim\s+(?:will\s+be\s+)?(?:blocked|disconnected)|'
    r'legal\s+action|warrant|under\s+(?:digital\s+)?arrest|'
    r'band\s+ho\s+jayega|block\s+ho\s+jayega|kat\s+jayega|'
    r'बंद\s+हो\s+जाएगा|ब्लॉक\s+हो\s+जाएगा|कानूनी\s+कार्रवाई|गिरफ्तार|डिजिटल\s+अरेस्ट)',
  );

  @override
  List<Signal> evaluate(ScanContext ctx) {
    final match = _pattern.firstMatch(ctx.normalizedText);
    if (match == null) return const <Signal>[];
    return <Signal>[
      Signal(
        id: id,
        category: category,
        weight: 12,
        evidence: 'threat_penalty',
        explanationKey: 'signal_C02_explain',
      ),
    ];
  }
}

/// C03: Authority impersonation (RBI, Police, CBI, TRAI, Customs, Income Tax).
///
/// False-positive risk: Legitimate tax/utility notices or news articles
/// mentioning government agencies.
class AuthorityImpersonationRule implements RiskRule {
  /// Creates an [AuthorityImpersonationRule].
  const AuthorityImpersonationRule();

  @override
  String get id => 'C03';

  @override
  SignalCategory get category => SignalCategory.content;

  static final RegExp _pattern = RegExp(
    r'\b(rbi|reserve bank|cbi|police|trai|customs|income tax|cyber cell|'
    r'cyber crime|digital arrest|ncb|enforcement directorate)\b|'
    '(पुलिस|सीबीआई|साइबर सेल|डिजिटल अरेस्ट|आयकर|रिजर्व बैंक)',
  );

  @override
  List<Signal> evaluate(ScanContext ctx) {
    final match = _pattern.firstMatch(ctx.normalizedText);
    if (match == null) return const <Signal>[];
    return <Signal>[
      Signal(
        id: id,
        category: category,
        weight: 15,
        evidence: 'authority:${match.group(0)}',
        explanationKey: 'signal_C03_explain',
      ),
    ];
  }
}

/// C04: Asks user to share/enter OTP, PIN, CVV, or password.
///
/// False-positive risk: Legitimate bank OTP SMS messages that *give* an OTP
/// and warn "do not share"; explicitly excluded via negation guard.
class CredentialRequestRule implements RiskRule {
  /// Creates a [CredentialRequestRule].
  const CredentialRequestRule();

  @override
  String get id => 'C04';

  @override
  SignalCategory get category => SignalCategory.content;

  static final RegExp _antiShareWarning = RegExp(
    r'(do not share|don\s*t share|never share|mat batayein|'
    'साझा न करें|किसी को न बताएं)',
  );

  static final RegExp _askPattern = RegExp(
    '(?:share|send|enter|provide|tell|give|submit|verify|batao|batayein|'
    r'bhejo|बताएं|भेजें|साझा करें).{0,30}\b(otp|pin|cvv|password|mpin|'
    r'passcode)\b|'
    r'\b(otp|pin|cvv|password|mpin)\b.{0,20}(?:bhejo|batao|batayein|'
    'required|needed|darj|भेजें|बताएं|साझा करें)',
  );

  @override
  List<Signal> evaluate(ScanContext ctx) {
    final text = ctx.normalizedText;
    if (_antiShareWarning.hasMatch(text)) {
      return const <Signal>[];
    }
    if (!_askPattern.hasMatch(text)) {
      return const <Signal>[];
    }
    return <Signal>[
      Signal(
        id: id,
        category: category,
        weight: 30,
        evidence: 'requests_otp_pin_cvv',
        explanationKey: 'signal_C04_explain',
      ),
    ];
  }
}

/// C05: Asks for advance fee, processing fee, or deposit to release
/// delivery/prize/loan/job/refund.
///
/// False-positive risk: Legitimate courier COD or application fee notices.
class AdvanceFeeRule implements RiskRule {
  /// Creates an [AdvanceFeeRule].
  const AdvanceFeeRule();

  @override
  String get id => 'C05';

  @override
  SignalCategory get category => SignalCategory.content;

  static final RegExp _pattern = RegExp(
    '(processing fee|registration fee|delivery fee|customs fee|'
    'clearance fee|security deposit|advance fee|pay .{0,20}to release|'
    'send .{0,20}fee|transfer money for verification|शुल्क|फीस भेजें|'
    'पैसे भेजें)',
  );

  @override
  List<Signal> evaluate(ScanContext ctx) {
    if (!_pattern.hasMatch(ctx.normalizedText)) return const <Signal>[];
    return <Signal>[
      Signal(
        id: id,
        category: category,
        weight: 20,
        evidence: 'advance_fee_demand',
        explanationKey: 'signal_C05_explain',
      ),
    ];
  }
}

/// C06: Prize, lottery, cashback, or reward lure.
///
/// False-positive risk: Legitimate promotional cashback or loyalty campaigns.
class PrizeLotteryRule implements RiskRule {
  /// Creates a [PrizeLotteryRule].
  const PrizeLotteryRule();

  @override
  String get id => 'C06';

  @override
  SignalCategory get category => SignalCategory.content;

  static final RegExp _pattern = RegExp(
    '(congratulations.{0,40}(?:won|winner|prize|lottery|cashback|reward)|'
    r'\b(?:kbc lottery|lucky draw|jackpot|claim your prize|won ₹|won rs)\b|'
    '(लॉटरी|इनाम जीता|कैशबैक जीत))',
  );

  @override
  List<Signal> evaluate(ScanContext ctx) {
    if (!_pattern.hasMatch(ctx.normalizedText)) return const <Signal>[];
    return <Signal>[
      Signal(
        id: id,
        category: category,
        weight: 15,
        evidence: 'prize_lottery_lure',
        explanationKey: 'signal_C06_explain',
      ),
    ];
  }
}

/// C07: Work-from-home / daily-task job lure with pay + Telegram/WhatsApp.
///
/// False-positive risk: Legitimate freelance/part-time job postings.
class JobTaskScamRule implements RiskRule {
  /// Creates a [JobTaskScamRule].
  const JobTaskScamRule();

  @override
  String get id => 'C07';

  @override
  SignalCategory get category => SignalCategory.content;

  static final RegExp _jobWords = RegExp(
    r'\b(work from home|wfh|part[\s-]?time job|online task|ghar baithe)\b|(घर बैठे)',
  );

  static final RegExp _payOrChat = RegExp(
    r'(\d+\s*/\s*day|per day|daily income|per task|telegram|whatsapp|t\.me|wa\.me|कमाएं)',
  );

  @override
  List<Signal> evaluate(ScanContext ctx) {
    final text = ctx.normalizedText;
    if (_jobWords.hasMatch(text) && _payOrChat.hasMatch(text)) {
      return <Signal>[
        Signal(
          id: id,
          category: category,
          weight: 20,
          evidence: 'wfh_task_job_lure',
          explanationKey: 'signal_C07_explain',
        ),
      ];
    }
    return const <Signal>[];
  }
}

/// C08: KYC, PAN, Aadhaar, or bank-account update/expiry demand.
///
/// False-positive risk: Legitimate bank KYC reminder SMS directing to a
/// branch or official app.
class KycUpdateRule implements RiskRule {
  /// Creates a [KycUpdateRule].
  const KycUpdateRule();

  @override
  String get id => 'C08';

  @override
  SignalCategory get category => SignalCategory.content;

  static final RegExp _subject = RegExp(
    r'\b(kyc|pan card|aadhaar|aadhar|bank account|khata)\b|(केवाईसी|खाता|आधार|पैन)',
  );

  static final RegExp _action = RegExp(
    r'\b(update|verify|expire|expired|expiry|suspend|suspended|block|blocked|'
    r'karein|karo)\b|(अपडेट|सत्यापित|बंद|समाप्त)',
  );

  @override
  List<Signal> evaluate(ScanContext ctx) {
    final text = ctx.normalizedText;
    if (_subject.hasMatch(text) && _action.hasMatch(text)) {
      return <Signal>[
        Signal(
          id: id,
          category: category,
          weight: 18,
          evidence: 'kyc_update_demand',
          explanationKey: 'signal_C08_explain',
        ),
      ];
    }
    return const <Signal>[];
  }
}

/// C09: Asks user to install an APK or remote-access tool (AnyDesk,
/// TeamViewer, QuickSupport).
///
/// False-positive risk: Legitimate IT helpdesk instructions.
class RemoteAccessOrApkInstallRule implements RiskRule {
  /// Creates a [RemoteAccessOrApkInstallRule].
  const RemoteAccessOrApkInstallRule();

  @override
  String get id => 'C09';

  @override
  SignalCategory get category => SignalCategory.content;

  static final RegExp _pattern = RegExp(
    r'\b(anydesk|teamviewer|quicksupport|rustdesk)\b|'
    r'(?:download|install|डाउनलोड|इंस्टॉल).{0,25}\b(apk|app|एप्प)\b',
  );

  @override
  List<Signal> evaluate(ScanContext ctx) {
    final match = _pattern.firstMatch(ctx.normalizedText);
    if (match == null) return const <Signal>[];
    return <Signal>[
      Signal(
        id: id,
        category: category,
        weight: 30,
        evidence: 'remote_or_apk_install',
        explanationKey: 'signal_C09_explain',
      ),
    ];
  }
}

/// C10: Utility / FASTag / e-challan "pending dues / disconnected tonight"
/// pattern.
///
/// False-positive risk: Legitimate utility bill due-date reminders.
class UtilityDisconnectionRule implements RiskRule {
  /// Creates a [UtilityDisconnectionRule].
  const UtilityDisconnectionRule();

  @override
  String get id => 'C10';

  @override
  SignalCategory get category => SignalCategory.content;

  static final RegExp _utility = RegExp(
    r'\b(electricity|bijli|power|gas|water|fastag|challan|e-challan)\b|(बिजली|चालान)',
  );

  static final RegExp _disconnection = RegExp(
    r'\b(disconnect|disconnected|pending bill|pending dues|kat jayega|'
    r'update)\b|(कट जाएगा|कनेक्शन|बकाया|डिस्कनेक्ट)',
  );

  @override
  List<Signal> evaluate(ScanContext ctx) {
    final text = ctx.normalizedText;
    if (_utility.hasMatch(text) && _disconnection.hasMatch(text)) {
      return <Signal>[
        Signal(
          id: id,
          category: category,
          weight: 18,
          evidence: 'utility_disconnection_pattern',
          explanationKey: 'signal_C10_explain',
        ),
      ];
    }
    return const <Signal>[];
  }
}

/// All content rules (`C01`–`C10`).
const List<RiskRule> allContentRules = <RiskRule>[
  UrgencyRule(),
  ThreatPenaltyRule(),
  AuthorityImpersonationRule(),
  CredentialRequestRule(),
  AdvanceFeeRule(),
  PrizeLotteryRule(),
  JobTaskScamRule(),
  KycUpdateRule(),
  RemoteAccessOrApkInstallRule(),
  UtilityDisconnectionRule(),
];
