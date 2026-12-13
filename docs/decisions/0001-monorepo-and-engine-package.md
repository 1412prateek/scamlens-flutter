# ADR 0001: Monorepo with Pure-Dart `scam_risk_engine` Package

## Context
ScamLens needs a deterministic risk-scoring engine that evaluates URLs, text patterns, and payment signals. The engine must run fast in unit/corpus tests, run off the UI isolate, and remain independent of Flutter, Drift, Dio, or Supabase.

## Decision
Place the risk engine in a local pure-Dart package (`packages/scam_risk_engine`) inside the same repository (monorepo) and depend on it via a `path` dependency in the Flutter app's `pubspec.yaml`.

## Consequences
- **Pros:**
  - `dart test` runs in milliseconds without a Flutter/Android test harness.
  - Enforces zero Flutter/network/DB imports inside the rules engine.
  - Keeps the option open to publish `scam_risk_engine` to `pub.dev` later.
- **Cons:**
  - CI must run `dart pub get && dart analyze && dart test` inside `packages/scam_risk_engine` separately from the root Flutter app.
  - Local path dependencies must be kept in sync when interfaces evolve.

