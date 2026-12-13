# Architecture

## Repo layout
```
scamlens/
├── AGENTS.md  .antigravityignore  .agents/{rules,workflows,skills}
├── docs/  prompts/
├── packages/scam_risk_engine/        # pure Dart: parser, normalizer, rules, scorer, corpus tests
├── lib/
│   ├── main_dev.dart  main_prod.dart  bootstrap.dart
│   ├── core/{config,errors,result,logging,network,security(redaction),database,routing,theme,l10n,utils}
│   ├── features/
│   │   ├── input/        # share intake, paste, OCR, QR -> ScanInput
│   │   ├── analysis/     # orchestrates scan: engine + reputation + explanation -> ScanReport
│   │   ├── explanation/  # AI explain repo + offline templates
│   │   ├── history/      # encrypted Drift store
│   │   ├── settings/  onboarding/  growth/(later)
│   └── shared/{widgets,extensions}
├── android/app/src/main/kotlin/.../ShareIntakePlugin.kt
├── supabase/{migrations,functions/{reputation-lookup,explain,ingest-feeds}}
├── test/  integration_test/
└── .github/workflows/
```
Create folders only when needed.

## Layers
presentation (Riverpod viewmodels, screens) → domain (entities, usecases, repository interfaces) ← data (Drift, Supabase, dio, ML Kit adapters).
`scam_risk_engine` is consumed by domain via an interface (`RiskEngine`) so tests can fake it.

## Core domain types
- `ScanInput` { type: text|url|image|qr, rawText, source, receivedAt }
- `ExtractedEvidence` { urls[], normalizedUrls[], domains[], phoneLikeCount, paymentIds[], text(normalized), language }
- `Signal` { id, category, weight, evidence, explanationKey }
- `RiskAssessment` { verdict, score, signals[], computedAt, engineVersion }
- `Reputation` { status: threatFound|noneFound|unavailable, matches[{source, category, firstSeen}] , redirectChain? }
- `Explanation` { source: ai|template, language, summary, reasons[{signalId,text}], doNow[], dontDo[], disclaimer }
- `ScanReport` = input digest + assessment + reputation + explanation + id/timestamps (persisted w/o raw text unless user keeps it)

## Scan pipeline (single orchestrator use case: AnalyzeInput)
```
ScanInput
  1. Evidence extraction (isolate): normalize text, extract URLs/domains, UPI/phone-like patterns
  2. Local rules (engine) -> RiskAssessment (instant, offline)     ──► show result immediately (state: partial)
  3. Reputation lookup (async, 4s timeout) -> merge: threat hit => confirmedThreat
  4. Redact -> Explanation request (async, 8s timeout, only if AI consent + online + quota ok)
        fail/timeout/disabled => TemplateExplainer (localized, offline)
  5. Persist ScanReport (encrypted)
```
UI is progressive: rules result appears first; reputation and AI sections fill in. Never block the verdict on AI.

## Integration map
| From | To | How | Failure behavior |
|---|---|---|---|
| Android share sheet | Flutter | Kotlin EventChannel `scamlens/share` | Fallback: paste screen |
| Image | OCR | ML Kit on-device | Error card + "type or paste text" |
| Camera | QR | mobile_scanner | Permission rationale; manual entry |
| App | Supabase | anonymous auth + `functions.invoke` | Status `unavailable`, rules result stands |
| `reputation-lookup` | feeds table | SQL lookup by domain/url hash | If DB down => 503 => `unavailable` |
| `explain` | Gemini | server-side, JSON schema output | 429/5xx => template fallback |
| App | Firebase | Crashlytics/RemoteConfig/FCM | App runs if unavailable; Remote Config flag `ai_enabled` kill switch |

## Cross-cutting
- Config: `--dart-define` for SUPABASE_URL, SUPABASE_ANON_KEY, ENV (public values only).
- Flavors: dev, prod (applicationId suffix .dev).
- Logging: logger with redaction; release builds log warnings+ only.
- Versioning: `engineVersion` stored with each report so old results can be labelled.
