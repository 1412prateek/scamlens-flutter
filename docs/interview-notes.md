# ScamLens — Interview Notes

## Phase 1: Foundation (`core/` + `packages/scam_risk_engine`)

### `packages/scam_risk_engine`
- **What it does:** Holds the deterministic risk-scoring interface (`RiskEngine`), `ScanContext`, `RiskAssessment`, and the 5 allowed `RiskVerdict` values.
- **Why this design:** Isolating rules in a pure-Dart package prevents accidental coupling to Flutter UI, network clients, or local DB, and lets corpus tests run via `dart test` in milliseconds.
- **Trade-off:** Requires separate `dart analyze` / `dart test` steps in CI alongside Flutter checks.
- **How it's tested:** `packages/scam_risk_engine/test/risk_engine_smoke_test.dart` verifies interface implementation and verdict types.

### `core/result/result.dart` & `core/errors/failure.dart`
- **What it does:** Provides a sealed `Result<T>` (`Success` / `FailureResult`) and a sealed `Failure` hierarchy (`NetworkFailure`, `ServerFailure`, `StorageFailure`, `ValidationFailure`, `UnexpectedFailure`).
- **Why this design:** Dart 3 `sealed` classes give exhaustive `switch` checking at compile time and prevent raw exceptions from leaking across Clean Architecture layers.
- **Trade-off:** Slightly more boilerplate than throwing exceptions, but forces every caller to handle failure paths explicitly.
- **How it's tested:** `test/core/result/result_test.dart` tests `when`, `map`, and `Failure` value equality.

### `core/theme/verdict_colors.dart` & `core/theme/app_theme.dart`
- **What it does:** Configures Material 3 light/dark `ThemeData` via `ColorScheme.fromSeed` and registers a `VerdictColors` `ThemeExtension` mapping all 5 `RiskVerdict`s to fixed semantic colors + `IconData`.
- **Why this design:** Ensures verdict colors never shift if dynamic wallpaper colors are enabled, and enforces pairing every verdict with an icon and text label for accessibility.
- **Trade-off:** Requires accessing `Theme.of(context).extension<VerdictColors>()!` instead of static color constants.
- **How it's tested:** `test/core/theme/verdict_colors_test.dart` checks light/dark registration, all 5 verdict mappings, and `lerp`.


## Phase 2: Pure-Dart Risk Engine (`packages/scam_risk_engine`)

### `TextNormalizer` & `UrlExtractor` / `UrlParser`
- **What it does:** Strips zero-width/directional characters, folds fullwidth ASCII and Cyrillic/Greek homoglyphs while preserving Devanagari, and extracts/parses URLs (including defanged `hxxp`, spaced dots, raw IPs, `@` userinfo, `xn--` punycode, and multi-label public suffixes like `.co.in`).
- **Why this design:** Scammers evade naive keyword/URL filters with zero-width characters and homoglyphs; normalizing before matching defeats evasion without external dependencies.
- **Trade-off:** Bundling a compact PSL subset (`co.in`, `gov.in`, `co.uk`, etc.) avoids third-party supply-chain risk but requires manual additions for uncommon multi-label ccTLDs.
- **How it's tested:** `test/normalizer/text_normalizer_test.dart` and `test/url/url_extractor_test.dart`.

### Modular `RiskRule`s & `ScamRiskEngine` Scorer
- **What it does:** Implements 26 offline rules (`U01–U13`, `C01–C10`, `P01–P03`), combination bonus `X01`, info signals `I01–I03`, and reputation merge (`D01–D03`, `U14`), capping scores at 100 and mapping to 5 verdicts (never "safe").
- **Why this design:** One class per rule with explicit false-positive doc comments keeps rules testable, auditable, and easy to explain in interviews.
- **Trade-off:** Regex/keyword rules need periodic corpus tuning (e.g. excluding "do not share" OTP warnings in `C04`) compared to ML, but provide 100% deterministic explainability.
- **How it's tested:** Table-driven unit tests per rule (`test/rules/*_test.dart`), 64-sample corpus (`test/corpus/corpus_test.dart`), and a 1,000-message latency benchmark (`test/benchmark_test.dart`).

## Phase 3: Input Channels (`features/input`)

### `ShareIntakePlugin.kt` & `ShareIntakeChannel`
- **What it does:** Captures Android `ACTION_SEND` / `ACTION_SEND_MULTIPLE` intents (cold-start via `MethodChannel` and warm-start via `EventChannel`), copies `content://` image URIs into `cacheDir/share_intake`, and maps payloads to `ScanInput`.
- **Why this design:** Avoids unmaintained share-intent plugins and broad storage permissions; `ContentResolver` grants temporary read access to the shared URI, which we copy and delete right after OCR.
- **Trade-off:** Platform-specific Kotlin code that must be manually tested on a real Android device, though the Dart wrapper is unit-tested with mock channels.
- **How it's tested:** `test/features/input/data/share_intake_channel_test.dart` (mock `BinaryMessenger`) + `docs/manual-test-inputs.md` on device.

### `OcrDatasource`, `ClipboardDatasource` & `QrScannerScreen`
- **What it does:** Runs on-device ML Kit OCR (Latin + Devanagari) with `Isolate.run` line deduplication, reads clipboard only on explicit tap (5,000-char cap), and scans live/gallery QR codes via `mobile_scanner`.
- **Why this design:** Keeps heavy OCR text post-processing off the UI isolate, avoids background/SMS permissions, and handles camera permission denial gracefully with gallery fallback.
- **Trade-off:** Bundling ML Kit text recognition and `mobile_scanner` increases APK size compared to a pure-text app.
- **How it's tested:** `test/features/input/domain/input_usecases_test.dart` (mocktail) and `test/features/input/presentation/input_flow_widget_test.dart`.

## Phase 4: Supabase Backend (`supabase/`)

### `supabase/functions/_shared/ssrf.ts` & `reputation-lookup`
- **What it does:** Normalizes URLs (stripping query/fragment), checks mirrored `threat_indicators` + optional RDAP age/Safe Browsing, and follows redirects server-side with DNS-validated SSRF blocking.
- **Why this design:** Keeps suspicious network traffic off the user's phone while defending the Edge Function against SSRF into private networks or cloud metadata (`169.254.169.254`).
- **Trade-off:** HTTP-only redirect following cannot follow JS-based redirects (`meta refresh` / `window.location`), which is an intentional security boundary.
- **How it's tested:** `supabase/functions/_shared/ssrf_test.ts` (table of blocked IPv4/IPv6/hostnames, DNS rebinding simulation, redirect-hop cap).

### `supabase/functions/explain` & `explain_validator.ts`
- **What it does:** Re-scans `messageExcerpt` for unredacted PII (`422`), checks per-user/global `bump_usage` limits, checks 7-day `explanation_cache` by canonical evidence hash, calls Gemini with strict JSON schema, and validates output against `signalId` allowlist and `"safe"`/`"सुरक्षित"` claims.
- **Why this design:** Enforces defense-in-depth so prompt injection in a scanned message can never hijack the verdict, leak PII, or trick the UI into displaying "safe".
- **Trade-off:** Any validation failure falls back to `{ source: "template", explanation: null }` so the user always sees a deterministic localized explanation.
- **How it's tested:** `redaction_test.ts`, `explain_validator_test.ts`, and `rate_limit_test.ts`.
