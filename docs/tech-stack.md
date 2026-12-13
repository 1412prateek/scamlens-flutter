# Tech stack (locked) — with reasons

Add packages with `flutter pub add <name>` so the latest compatible version resolves. Do not hard-code versions from memory.
Before adding any package not listed, propose it (purpose, maintenance, license, alternatives).

## App
| Concern | Choice | Why |
|---|---|---|
| Framework | Flutter (stable), Dart 3, Material 3 | Required; M3 theming via ColorScheme.fromSeed |
| State/DI | flutter_riverpod + riverpod_annotation + riverpod_generator | Compile-safe providers, easy test overrides |
| Navigation | go_router | Official, deep links, typed routes |
| Models | freezed + json_serializable + build_runner | Immutable unions, JSON |
| Local DB | drift (+ encryption: check Drift docs for the currently recommended SQLCipher / SQLite3MultipleCiphers setup) | Typed SQL, streams, encrypted history |
| Secure storage | flutter_secure_storage | DB key |
| HTTP | dio | Interceptors, timeouts, cancel |
| Backend SDK | supabase_flutter | Anonymous auth + functions.invoke |
| OCR | google_mlkit_text_recognition (Latin + Devanagari scripts) | On-device, free |
| QR | mobile_scanner | Camera QR decoding |
| Image pick | image_picker | Screenshot from gallery |
| Share intake | OWN Kotlin MethodChannel/EventChannel (ACTION_SEND, ACTION_SEND_MULTIPLE for text+image) | Avoids unmaintained plugin risk; demonstrates native skills |
| i18n | flutter_localizations + intl, ARB files (en, hi) | Standard |
| Firebase | firebase_core, firebase_crashlytics, firebase_messaging, firebase_remote_config, firebase_analytics | Crash, push, flags (e.g., AI kill switch), events |
| Utilities | url_launcher (only for official help links), share_plus, package_info_plus, logger | |
| Dynamic color | dynamic_color (optional; verdict colors stay fixed) | Android 12+ polish |
| Lints | very_good_analysis | Strict |
| Testing | flutter_test, mocktail, integration_test, alchemist (golden) | |

## Engine package (packages/scam_risk_engine) — pure Dart
Dependencies: only `meta`, `collection`, and a small punycode/IDN lib if needed. Dev: `test`. No Flutter. Aim to publish on pub.dev later.

## Backend
- Supabase Postgres + RLS (supabase/migrations)
- Edge Functions (Deno/TypeScript): `reputation-lookup`, `explain` (Gemini proxy), `ingest-feeds` (scheduled/manual)
- Supabase anonymous sign-in for per-user rate limiting
- Feed mirror: OpenPhish community feed, PhishTank (if registration is available), URLhaus (free abuse.ch Auth-Key). Optional live: Google Safe Browsing (NON-COMMERCIAL ONLY), VirusTotal (low quota, fallback only).
- Gemini: model ID from env `GEMINI_MODEL` (check Google AI Studio for the currently available free model; never hard-code in the app).

## CI/CD
GitHub Actions: format, analyze, test+coverage, engine tests, debug APK artifact; tag-triggered signed AAB (secrets in GitHub Secrets).

## Rejected (and why)
- BLoC/GetX: team standard here is Riverpod; fewer concepts.
- Direct Gemini from app: key exposure.
- SMS auto-reading: Play policy risk and privacy.
- Hive/Isar: weaker typed querying and encryption story than Drift.
