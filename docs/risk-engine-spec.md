# Risk engine spec (v0.1 — weights are initial, tune with the corpus)

## Verdicts (exactly these five)
| Verdict | Meaning | UI label (en) |
|---|---|---|
| confirmedThreat | Matched a reputable threat feed / Safe Browsing | "Known threat" |
| highRisk | score >= 45 | "High risk" |
| suspicious | 20 <= score < 45 | "Suspicious" |
| lowSignals | score < 20 and content was analyzable | "No known threats found" + "This is not a guarantee of safety." (add "online checks were unavailable" when I01 applies) |
| unknown | nothing analyzable (empty/unreadable text, OCR found nothing, no URL and no text) | "Couldn't tell" |

Rules: reputation hit => confirmedThreat regardless of score. A clean/unavailable lookup never reduces score.
Score = min(100, sum(signal weights) + combination bonus). Combination bonus (X01): +10 if signals span >=3 categories.

## Signals
Category codes: U=URL, D=Domain/reputation, C=Content, P=Payment, X=Combination, I=Info (weight 0)

### URL (offline)
| ID | Signal | Weight | Notes / false-positive risk |
|---|---|---|---|
| U01 | Known URL shortener (bit.ly, tinyurl.com, cutt.ly, rb.gy, is.gd, tiny.cc, shorturl.at, rebrand.ly, … configurable) | 15 | Legit marketing links use shorteners |
| U02 | Host is a raw IP address | 25 | Rare in legit consumer messages |
| U03 | Punycode / mixed-script (IDN homograph) host | 25 | Some legit IDN domains exist |
| U04 | Userinfo ('@') in authority, e.g. `bank.com@evil.tld` | 30 | |
| U05 | >= 4 subdomain labels | 10 | CDNs |
| U06 | High-abuse TLD (configurable list: top, xyz, click, icu, vip, buzz, cfd, sbs, cyou, rest, …) | 12 | Some legit sites use them |
| U07 | Not HTTPS | 8 | |
| U08 | Brand keyword in domain but domain is NOT the brand's official domain | 30 | Use official-domain allowlist; fan/news sites |
| U09 | Excessive hyphens/digits/length (>=3 hyphens or length >60) | 8 | |
| U10 | Credential/verification words in host or path (login, verify, kyc, update, secure, claim, refund) on non-allowlisted domain | 10 | |
| U11 | Lookalike: edit distance <= 2 to a brand's official domain (after confusable-char folding: 0/o, 1/l/i, rn/m, vv/w) | 30 | |
| U12 | Direct `.apk` download or path hints at APK (e.g., `/app.apk`, "RTO challan apk") | 35 | |
| U13 | Telegram/WhatsApp invite/contact link (t.me, wa.me, chat.whatsapp.com) | 10 | |
| U14 | Redirect chain >2 hops or crosses registrable domains (server) | 10 | Needs server; absent offline |

### Domain / reputation (online)
| ID | Signal | Effect |
|---|---|---|
| D01 | Domain registered < 30 days | +25 (server via RDAP) |
| D02 | Domain registered 30–180 days | +10 |
| D03 | Threat-feed match (OpenPhish/PhishTank/URLhaus/…) | verdict = confirmedThreat |
| D04 | Safe Browsing match | verdict = confirmedThreat |
| D05 | Lookup unavailable | Info only (I01) |

### Content (offline, multilingual)
| ID | Signal | Weight |
|---|---|---|
| C01 | Urgency ("immediately", "today", "within 24 hours", "turant", "abhi", "आज ही") | 10 |
| C02 | Threat/penalty ("account will be blocked", "legal action", "arrest", "SIM will be disconnected", "band ho jayega", "बंद हो जाएगा") | 12 |
| C03 | Authority impersonation (RBI, police, CBI, customs, TRAI, income tax, "cyber cell", "digital arrest") | 15 |
| C04 | Asks for OTP / PIN / CVV / password | 30 |
| C05 | Asks for fee/advance/deposit for delivery, prize, loan, job, refund | 20 |
| C06 | Prize/lottery/cashback/reward | 15 |
| C07 | Job offer pattern: work-from-home + daily/per-task pay + Telegram/WhatsApp | 20 |
| C08 | KYC/PAN/Aadhaar/bank-account update or "expiry" demand | 18 |
| C09 | Asks to install an app or remote-access tool (AnyDesk, TeamViewer, QuickSupport, "APK") | 30 |
| C10 | Electricity/gas/water/FASTag/e-challan "pending dues, disconnected tonight" pattern | 18 |

### Payment
| ID | Signal | Weight |
|---|---|---|
| P01 | `upi://pay` / UPI collect link or UPI ID in an unsolicited message | 25 |
| P02 | "Scan this QR to RECEIVE money" pattern | 30 |
| P03 | Tiny token fee (₹1–₹20) to release parcel/refund/prize | 20 |

### Info (weight 0, shown in details)
I01 online checks unavailable · I02 matches official domain of <brand> (not a pass: content rules still apply) · I03 text language detected.

## Text normalization (shared)
Unicode NFKC, lowercase, strip zero-width/RTL marks, collapse whitespace, fold confusables, keep Devanagari,
also produce a romanized-Hinglish-friendly token stream. Keyword lists live in versioned data files (JSON) in the package,
not hard-coded in rule logic. Include misspelling tolerance via small curated variants, not fuzzy ML.

## Brand allowlist (data file `brands.json`)
brand, keywords[], officialDomains[] — start with: SBI, HDFC, ICICI, Axis, Kotak, PNB, Paytm, PhonePe, Google Pay, NPCI/UPI,
Amazon, Flipkart, India Post, Delhivery, Blue Dart, DTDC, IRCTC, EPFO, Income Tax, UIDAI/Aadhaar, Jio, Airtel, Vi, Meesho, Myntra.
Official domains must be verified by the human from official sites before release (agent must not guess).

## Engine API
```dart
class RiskEngine { RiskAssessment assess(ScanContext ctx, {Reputation? reputation}); }
class ScanContext { final String text; final List<ParsedUrl> urls; final EngineConfig config; }
```
`ParsedUrl`: original, normalized, scheme, host, registrableDomain (use public-suffix logic; include a small bundled PSL subset
or lib), tld, subdomainLabels, path, hasQuery (query itself is stripped for any outbound use).

## Test corpus (fictional examples — create more)
Format: `corpus/*.json` entries `{id, text, expectedVerdictAtLeast, mustHave[], mustNotHave[]}`.
Malicious-style:
1. "Your parcel is on hold. Pay ₹5 to release delivery. http://india-post-redelivery.top/pay" → >= highRisk; C05,P03,U06,U08
2. "SBI: Your account will be blocked today. Update KYC now http://sbi-kyc-update.xyz" → highRisk; C02,C08,U08,U06
3. "Dear customer your electricity will be disconnected tonight 9:30pm. Call 98xxxxxx or pay pending bill" → >= suspicious; C10,C01
4. "Work from home, earn ₹3000/day, join Telegram t.me/xyzjobs" → >= suspicious; C07,U13
5. "Download RTO Challan app: http://parivahan-challan.example/rto.apk" → highRisk; U12,U08
6. "Congratulations! You won ₹25 lakh KBC lottery. Send processing fee" → >= suspicious; C06,C05
7. Hinglish: "Aapka bijli connection aaj raat kat jayega, turant bill update karein http://…" → >= suspicious; C10,C01
8. Hindi: "आपका खाता बंद हो जाएगा, अभी KYC अपडेट करें" → >= suspicious; C02,C08
9. "Scan this QR to receive ₹2000 refund" → >= highRisk; P02
10. "I am from CBI, you are under digital arrest, don't tell anyone, transfer money for verification" → highRisk; C03,C02,C05
11. Evasion: zero-width chars inside "b​i​t.ly/…" and homoglyph "аmazon-offer.top" (Cyrillic a) → U01/U03/U08 still fire
12. `http://user@evil.example/login` → U04
Benign / lookalike (must NOT be highRisk):
13. "Hi, dinner at 8? https://maps.google.com/…" → lowSignals
14. "Your OTP for login is 482910. Do not share it with anyone." (legit bank-style OTP SMS) → must not trigger C04 (it GIVES an OTP and warns not to share)
15. "Amazon: Your order has shipped. Track at https://www.amazon.in/…" → no U08 (official domain), lowSignals
16. A news article link "https://www.thehindu.com/news/…" mentioning "SBI KYC fraud" → no U08
17. Legit shortener share of a YouTube video → U01 only, suspicious at most never highRisk
18. Plain Hindi greeting text → lowSignals
Add >= 60 samples total before v1.0 and report precision/recall in README.
