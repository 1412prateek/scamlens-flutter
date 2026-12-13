# scam_risk_engine

Pure-Dart deterministic scam risk-scoring engine for ScamLens (zero Flutter imports, zero network I/O).

## Usage

```dart
import 'package:scam_risk_engine/scam_risk_engine.dart';

const engine = ScamRiskEngine();
final ctx = ScanContext.fromText(
  'SBI: Your account will be blocked today. Update KYC http://sbi-kyc.xyz',
);
final assessment = engine.assess(ctx);
print('${assessment.verdict.name} (${assessment.score}/100)');
```

CLI demo:
```bash
dart run bin/scan.dart "Pay ₹5 to release parcel http://india-post.top/pay"
```

## Implemented Rules

| ID | Category | Weight | Summary |
|---|---|---:|---|
| U01 | URL | 15 | Known URL shortener host |
| U02 | URL | 25 | Raw IP address host |
| U03 | URL | 25 | Punycode (`xn--`) or mixed-script homograph host |
| U04 | URL | 30 | Userinfo (`@`) in URL authority |
| U05 | URL | 10 | Deep subdomain chain (`>= 4` labels) |
| U06 | URL | 12 | High-abuse TLD (`.top`, `.xyz`, `.click`, `.icu`, …) |
| U07 | URL | 8 | Explicit `http://` (non-HTTPS) scheme |
| U08 | URL | 30 | Brand keyword in non-official domain |
| U09 | URL | 8 | Excessive hyphens/digits/length |
| U10 | URL | 10 | Credential/verification words in host/path |
| U11 | URL | 30 | Lookalike domain (edit distance + confusable folding) |
| U12 | URL | 35 | Direct `.apk` download or APK path hint |
| U13 | URL | 10 | Telegram/WhatsApp invite link |
| U14 | URL | 10 | Server-side redirect chain `> 2` hops / cross-domain |
| D01–D03 | Domain | +25 / +10 / threat | Domain age `<30d`, `30–180d`, or threat-feed match (`confirmedThreat`) |
| C01 | Content | 10 | Urgency pressure (en/hi/hinglish) |
| C02 | Content | 12 | Threat or penalty (block/arrest/disconnection) |
| C03 | Content | 15 | Authority impersonation (RBI/CBI/Police/TRAI/Income Tax) |
| C04 | Content | 30 | Requests OTP/PIN/CVV/password (excludes "do not share" warnings) |
| C05 | Content | 20 | Advance/processing/delivery fee demand |
| C06 | Content | 15 | Prize/lottery/cashback lure |
| C07 | Content | 20 | Work-from-home daily-task job lure |
| C08 | Content | 18 | KYC/PAN/Aadhaar update or expiry demand |
| C09 | Content | 30 | Remote-access app (AnyDesk/TeamViewer) or APK install |
| C10 | Content | 18 | Utility/FASTag/e-challan disconnection pattern |
| P01 | Payment | 25 | `upi://pay` / UPI collect or unsolicited UPI ID |
| P02 | Payment | 30 | "Scan QR to receive money" lure |
| P03 | Payment | 20 | Tiny token fee (₹1–₹20) to release parcel/refund/prize |
| X01 | Combination | +10 | Signals span `>= 3` distinct categories |
| I01–I03 | Info | 0 | Online checks unavailable, official domain match, detected language |

## Corpus Evaluation (`dart run tool/eval_corpus.dart`)

Evaluated on 64 labelled samples (40 malicious, 24 benign) with default `brands.json` (`TODO_HUMAN_VERIFY` placeholders active):

| Metric | Value |
|---|---:|
| Samples | 64 (40 malicious, 24 benign) |
| TP / FP / TN / FN | 40 / 1 / 23 / 0 |
| Precision | 97.6% |
| Recall | 100.0% |

*(Note: The single FP is `B03` (`amazon.in`), which resolves to `lowSignals` once human-verified `officialDomains` are populated in `brands.json`.)*

