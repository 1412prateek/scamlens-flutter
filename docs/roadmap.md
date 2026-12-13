# Roadmap (14 weeks, part-time friendly). One phase = one prompt in /prompts.
Each phase ends with: green checks, a demo you can screen-record, a git tag, and interview notes.

| Phase | Weeks | Goal | Acceptance criteria (all must be true) |
|---|---|---|---|
| 0 Setup | 1 | Accounts, repo, kit in place | Repo on GitHub, kit committed, Supabase+Firebase projects exist (human-tasks.md), Antigravity opens workspace and reads AGENTS.md |
| 1 Foundation | 1–2 | App skeleton | Flavors dev/prod, M3 theme light/dark, go_router, Riverpod, l10n en/hi, logger, Result/Failure, CI green, empty Home screen, golden test baseline |
| 2 Engine | 3–5 | Pure-Dart risk engine | `packages/scam_risk_engine` with parser, normalizer, all U/C/P rules, brands.json, >=60 corpus samples, `dart test` green, README with precision/recall table, engine usable from CLI sample |
| 3 Inputs | 5–6 | Get content into the app | Kotlin share intake (text+image), paste, gallery OCR (Latin+Devanagari), QR scan, each producing ScanInput; permission flows; widget tests; manual device test notes |
| 4 Backend | 6–7 | Supabase live | Migration applied, `reputation-lookup`, `explain`, `ingest-feeds` deployed, rate limits proven by test script, secrets set, SSRF protections tested |
| 5 Integration | 7–8 | End-to-end scan | AnalyzeInput orchestrator, progressive result states, reputation merge, redaction + AI consent, template fallback, Drift history; kill-switch via Remote Config; integration_test happy path + offline path |
| 6 UI/UX | 8–10 | Polished Material 3 UI | Onboarding, Home, Scanning, Result (5 verdict states), History, Settings, share warning text, helpline actions, empty/error/offline states, TalkBack pass, 200% font scale pass |
| 7 Closed test | 8 (start!) → 10 | Play gate | Internal build uploaded, **12+ testers opted in for 14 continuous days** started by week 8–9 (human-tasks.md) |
| 8 Quality | 10–12 | Production hardening | >=80% coverage on engine, >=60% on app logic, Crashlytics, perf profile (scan P95 < 1.5 s offline), obfuscated release AAB, /release-check passes, README complete |
| 9 Launch | 12–14 | Public release | Production access granted, store listing en+hi, privacy policy URL, data safety form, launch posts, feedback triage |
| 10 Growth (post-launch) | 14+ | Retention & differentiation | Shareable result card, scam-of-the-week FCM, TFLite on-device classifier, more languages, pub.dev package, v1.2 community reports |

## Weekly rhythm
Mon plan (agent plan artifact) → Tue–Thu build slices → Fri tests/refactor/docs → Sat device testing & screen recording → Sun rest or content (build-in-public post).

## Definition of done (every task)
Code + tests + analyze/format clean + docs/ADR updated + interview notes + suggested commit message.
