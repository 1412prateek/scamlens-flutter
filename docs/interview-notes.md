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
