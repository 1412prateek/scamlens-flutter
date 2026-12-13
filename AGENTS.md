# ScamLens — Agent Operating Manual

Read this file fully before every task. Then read the docs listed under "Source of truth".

## Mission
ScamLens is an Android-first Flutter app (Material 3). The user deliberately shares a suspicious
message, link, screenshot or QR code. ScamLens extracts evidence, scores risk with deterministic
rules plus threat-intelligence lookups, and explains the warning signs in plain English/Hindi.
Audience: ordinary Indian smartphone users. Owner: a fresher building this as a portfolio piece, so
the code must be readable, tested and explainable in an interview.

## Source of truth (read before coding)
- docs/product-brief.md      — users, scope, non-goals, UX principles
- docs/tech-stack.md         — locked dependencies and why
- docs/architecture.md       — layers, folders, data flow, integration map
- docs/risk-engine-spec.md   — verdicts, signals, weights, test corpus
- docs/gemini-spec.md        — redaction, prompt, JSON schema, fallbacks
- docs/api-contracts.md      — Supabase Edge Function contracts
- docs/database-schema.md    — tables, RLS (SQL in supabase/migrations)
- docs/threat-model.md       — what we defend against
- docs/roadmap.md            — phases, acceptance criteria
- docs/human-tasks.md        — things only the human can do (never fake these)
If code and docs disagree, STOP and ask; do not silently pick one.

## Non-negotiable product rules
1. NEVER output "safe" / "100% safe" / "verified safe". Allowed verdicts are exactly:
   confirmedThreat, highRisk, suspicious, lowSignals ("No known threats found — not a guarantee"), unknown.
2. Absence of a feed hit never lowers risk. Missing data => `unknown` or unchanged score, never "safe".
3. The deterministic engine decides the verdict. Gemini only EXPLAINS the evidence it is given and can
   never change, soften or invent a verdict, signal or domain.
4. All wording about third parties is hedged ("matches known indicators"), never "this site is a scam".
5. The app works fully OFFLINE for rules + history. AI explanation and live reputation are enhancements;
   every failure path shows a useful localized fallback.

## Non-negotiable security/privacy rules
1. No API keys, service-role keys, google-services secrets, keystores or .env values in git. Ever.
2. Gemini API key lives ONLY in Supabase Edge Function secrets. The app never calls Gemini directly.
3. Redact PII on-device BEFORE any network call (docs/gemini-spec.md). Edge Function re-validates.
4. Never fetch or open a suspicious URL from the device. Redirect-following happens server-side only,
   with SSRF protection (block private/loopback/link-local IPs, limit hops/size/time, no cookies).
5. No SMS, contacts, call-log or notification-listener permissions. Content arrives only via user action
   (share sheet, paste, gallery pick, camera QR).
6. Local scan history is encrypted and user-clearable. Raw messages are not uploaded or stored remotely.
7. Treat all message/OCR text as untrusted input (prompt injection, HTML/URL tricks).

## Tech stack (locked — see docs/tech-stack.md)
Flutter stable + Dart 3, Material 3, Riverpod (codegen), go_router, freezed/json_serializable, Drift
(encrypted), dio, supabase_flutter, Firebase (Crashlytics, FCM, Remote Config, Analytics),
google_mlkit_text_recognition, mobile_scanner, ARB localization (en, hi first).
Backend: Supabase (Postgres + RLS + Edge Functions/Deno). Gemini via Edge Function only.
Pure-Dart package `packages/scam_risk_engine` holds the rules engine (NO Flutter imports).
Do not add dependencies that are not in docs/tech-stack.md without proposing it first
(name, purpose, maintenance status, license, alternatives).
When adding packages, use `flutter pub add <pkg>` so the latest compatible version is resolved; never
invent version numbers from memory.

## Architecture rules
- Feature-first Clean Architecture: lib/features/<feature>/{data,domain,presentation}.
- domain/ = entities, repository interfaces, use cases. Pure Dart. No Flutter, Drift, dio or Supabase imports.
- data/ implements domain interfaces. presentation/ uses Riverpod providers + view models (Notifier/AsyncNotifier).
- Widgets never call repositories/data sources directly. UI -> viewmodel -> usecase -> repository.
- Errors: sealed `Failure` classes + `Result<T>`; no raw exceptions crossing layers.
- No business logic in widgets. No `print`; use the logger. No `dynamic` unless justified.
- Do not create empty folders/files "for later".

## Code & UI standards
- Dart: very_good_analysis lints, `dart format`, trailing commas, prefer `final`, sealed classes, records/patterns where clear.
- Material 3 only: `useMaterial3: true`, ColorScheme.fromSeed, theme tokens (no hard-coded colors/text styles in widgets).
- Verdict colors are fixed semantic tokens (not dynamic color) and ALWAYS paired with an icon and text label.
- All user-facing strings in ARB files (en, hi). No hard-coded strings in widgets.
- Accessibility: 48dp touch targets, semantic labels, supports 200% font scale, TalkBack tested.
- Performance: heavy parsing/OCR post-processing off the UI isolate (Isolate.run/compute); const widgets; no work in build().

## Testing standards
- Every rule in the risk engine has a positive and negative unit test. Corpus tests live in
  packages/scam_risk_engine/test/corpus/.
- Use cases and repositories: unit tests with mocktail. Viewmodels: ProviderContainer tests with overrides.
- Key screens: widget tests (+ golden tests for ResultScreen verdict states). One integration_test happy path.
- A task is NOT done until `flutter analyze`, `dart format --set-exit-if-changed .` and `flutter test` pass.

## Commands
- Bootstrap: `flutter pub get && dart run build_runner build --delete-conflicting-outputs`
- Checks: `flutter analyze && dart format --output=none --set-exit-if-changed . && flutter test --coverage`
- Engine only: `cd packages/scam_risk_engine && dart test`
- Run: `flutter run --flavor dev -t lib/main_dev.dart`

## How to work (important)
1. Start every task by posting a short plan (artifact): files to touch, tests to write, risks.
2. Work in small vertical slices. One phase/prompt at a time. Do not jump ahead.
3. Commit-sized changes with Conventional Commit messages (feat:, fix:, test:, docs:, chore:, refactor:).
   Suggest the commit message at the end of each task; the human commits.
4. After each task output: what changed, how to verify, what was NOT done, open questions.
5. Record significant decisions as ADRs in docs/decisions/NNNN-title.md (context, decision, consequences).
6. The owner must be able to explain every module. For each new module, append 3-5 "interview notes"
   (what it does, why this design, trade-off, how it's tested) to docs/interview-notes.md.
7. If a requirement is ambiguous or needs a human action (keys, console setup), STOP and ask. Never mock
   secrets or pretend an external service is configured.
8. Never claim something works unless you ran it. Report actual command output.
