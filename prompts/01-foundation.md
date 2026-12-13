# 01 — Foundation (Phase 1)
Mode: Planning first, then Fast for mechanical steps. Use /new-feature style discipline.

Goal: a clean, running Flutter skeleton that matches docs/architecture.md.
Tasks:
1. `flutter create` with org/package I give you: <APP_ID>. Android only (remove ios/web/desktop unless I ask). Min SDK per Flutter default.
2. Monorepo: create packages/scam_risk_engine as a pure Dart package (empty `RiskEngine` interface + 1 smoke test). Add as path dependency.
3. Flavors dev/prod (Gradle productFlavors, applicationIdSuffix .dev, separate app names), entry points lib/main_dev.dart, lib/main_prod.dart, shared bootstrap.dart.
4. Dependencies per docs/tech-stack.md via `flutter pub add` (only those needed for Phase 1: riverpod stack, go_router, freezed, json_serializable, build_runner, flutter_localizations/intl, logger, very_good_analysis, mocktail, alchemist).
5. core/: Result + Failure (sealed), logger (with redaction hook), config from --dart-define (create env.example.json, git-ignore env.json), theme (Material 3, ColorScheme.fromSeed, light/dark, VerdictColors ThemeExtension with 5 verdict tokens + icons), routing (go_router with Home placeholder), l10n (ARB en + hi with a few keys, l10n.yaml).
6. Home screen placeholder using theme tokens + localized strings; language switcher stub in Settings placeholder is NOT needed yet.
7. Tests: Result/Failure unit tests, theme extension test, Home widget test, golden test of Home (light/dark).
8. CI: .github/workflows/ci.yml already exists — make it pass. Add analysis_options.yaml with very_good_analysis.
9. README.md skeleton (problem, stack, how to run, architecture diagram placeholder).
Constraints: no feature code beyond this; no empty placeholder folders; no hard-coded colors/strings.
Acceptance: `flutter pub get`, build_runner, analyze, format, test all green; `flutter run --flavor dev -t lib/main_dev.dart` shows Home (light+dark).
Finish with: summary, real command outputs, ADR 0001 (monorepo + engine package), interview notes, commit message.
