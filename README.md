# ScamLens

Share a suspicious message, link, screenshot, or QR code. ScamLens extracts evidence on-device, scores risk with a deterministic pure-Dart engine plus threat-intelligence lookups, and explains warning signs in simple English or Hindi.

> **Safety principle:** ScamLens never declares anything "safe". Absence of a threat-feed match never lowers a risk score.

## Architecture (Monorepo)

```
scamlens/
├── packages/scam_risk_engine/   # Pure-Dart deterministic rules engine (no Flutter imports)
├── lib/
│   ├── core/                    # Config, sealed Result/Failure, logger, theme, l10n, router
│   └── features/                # Feature-first Clean Architecture (presentation/domain/data)
├── android/                     # Flavors: dev (com.rcc.scamlens.dev) & prod (com.rcc.scamlens)
└── supabase/                    # Postgres migrations & Edge Functions
```

*(Full architecture diagram to be added after Phase 5 integration.)*

## Tech Stack

- **App:** Flutter (Material 3), Riverpod, `go_router`, `freezed`, `intl` (ARB en/hi), `very_good_analysis`, `alchemist`
- **Engine:** Pure Dart (`packages/scam_risk_engine`)
- **Backend:** Supabase (Postgres + RLS + Edge Functions)

## Running Locally

```bash
# 1. Copy env.example.json -> env.json (optional for dev offline skeleton)
# 2. Bootstrap & codegen
flutter pub get
dart run build_runner build --delete-conflicting-outputs

# 3. Run dev flavor
flutter run --flavor dev -t lib/main_dev.dart

# 4. Run checks
cd packages/scam_risk_engine && dart analyze && dart test
flutter analyze
dart format --output=none --set-exit-if-changed .
flutter test
```
