# 08 — Quality & hardening (Phase 8)
1. Coverage report; add tests for gaps in engine (target >=80%) and app logic (>=60%). Show lcov summary.
2. Static security pass: grep for secrets, check manifest permissions, android:allowBackup / dataExtractionRules, network security config (cleartext disabled), R8/obfuscation (`--obfuscate --split-debug-info`), ProGuard rules for ML Kit/Drift.
3. Performance: profile scan on a mid-range device or emulator; add benchmark results to docs/performance.md; fix jank/regressions (isolates, const, caching). Provide DevTools findings you can verify; flag what you could not measure.
4. Crashlytics + Analytics wired per docs/threat-model.md allowed telemetry only; add a test that analytics event payload builders never accept free-text.
5. Firebase Remote Config kill switches: `ai_enabled`, `reputation_enabled`, `min_supported_version`.
6. Dependabot config, CONTRIBUTING.md, issue/PR templates, SECURITY.md (how to report vulnerabilities), LICENSE (propose MIT or Apache-2.0 with reasoning).
7. Signed release workflow (tag v* -> build AAB -> upload artifact) using GitHub Secrets (document secret names; never include values).
8. Run /release-check and fix everything it finds.
Report: before/after metrics, ADR for any trade-offs, remaining risks.
