# Product brief — ScamLens

## One-liner
Share a suspicious message, link, screenshot or QR code. ScamLens tells you how risky it looks, why, and what to do — in simple English or Hindi.

## Target users
1. Non-technical Indian smartphone users (family members, small shopkeepers, students, elders) who get fake KYC, parcel-fee, job, lottery, electricity-bill and "digital arrest" messages.
2. Younger users who forward warnings to their family (distribution channel).

## Scope — v1.0 (MVP, shippable)
- Input: share sheet (text/URL/image), paste, gallery screenshot (OCR), live QR scan.
- Analysis: on-device URL parsing + rules engine (docs/risk-engine-spec.md).
- Reputation: server lookup against mirrored threat feeds (+ optional live APIs). Graceful when offline.
- Explanation: Gemini (via Edge Function, redacted) with offline localized fallback templates.
- Result screen: verdict, score band, reasons, "what to do now", copy/share warning, report links (cybercrime.gov.in, 1930 helpline — verify details before release).
- History: encrypted, local only, clear-all.
- Languages: English + Hindi (ARB). Structure ready for more.
- Onboarding with privacy explanation and explicit AI-explanation consent toggle.

## v1.1 / v1.2 (after launch)
Shareable result card image, scam-of-the-week push (FCM), on-device text classifier (TFLite), more Indian languages, community reports with moderation, family alerts.

## Non-goals
- No SMS/call/contacts/notification access. No background scanning. No auto-blocking.
- No claims of antivirus or guaranteed safety. No "safe" verdict.
- No accounts/login for users (Supabase anonymous auth only, for rate limiting).
- No storing raw messages on any server.

## UX principles
1. First action in <=2 taps from the share sheet to a result.
2. Lead with ONE clear instruction ("Don't click. Don't pay. Delete.") then reasons.
3. Calm, specific language. Explain signals, don't scare.
4. Everything works offline except live reputation + AI; say so plainly.
5. Verdicts use icon + text + color. Accessible at 200% font scale.

## Screens
1. Onboarding (3 pages + privacy/AI consent)
2. Home: big "Paste or share" card, "Scan screenshot", "Scan QR", recent scans, scam tip of the day
3. Scanning (progress steps: reading → checking → explaining)
4. Result: verdict header, top action, reasons list (signal cards), details expander (domain, redirects, sources), actions (share warning, report, copy, scan another)
5. History (list, search, delete, filter by verdict)
6. Settings (language, AI explanations on/off, clear data, privacy policy, about/limitations, licenses)

## Success metrics (for resume)
Installs, D7 retention, scans per user, crash-free sessions %, % scans with AI explanation, rule precision/recall on labelled corpus, P95 scan latency.
