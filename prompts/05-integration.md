# 05 — End-to-end integration (Phase 5)
Mode: Planning. This is the most important phase: it wires everything per docs/architecture.md "Scan pipeline".

Tasks:
1. Domain: ScanReport, RiskAssessment, Reputation, Explanation entities; repositories: ReputationRepository, ExplanationRepository, HistoryRepository, ConsentRepository, RiskEngine adapter (wraps packages/scam_risk_engine).
2. core/security/redaction.dart exactly per gemini-spec (100% tested, include Luhn, OTP proximity, URL query stripping). Add a "preview what is sent" use case.
3. Data: Supabase anonymous auth bootstrap; ReputationRemoteDataSource and ExplainRemoteDataSource via functions.invoke with timeouts, retry rules and Failure mapping; TemplateExplainer using ARB keys (create en+hi strings for EVERY signal ID, verdict, doNow/dontDo); Remote Config flag `ai_enabled` + `ai_daily_cap_hint`.
4. Drift encrypted history: tables for reports (NO raw text by default; store digest, verdict, score, signal IDs, domains, timestamps, engineVersion, explanation JSON); DAO; migrations; "delete all" use case; key in secure storage.
5. AnalyzeInput use case with progressive states (Stream<ScanProgress>): evidence extraction in an isolate -> rules result (emit partial) -> reputation merge -> AI/template explanation -> persist. Cancellation supported. Timeouts per spec.
6. Riverpod viewmodel `ScanViewModel` exposing immutable state; replace debug screen with a minimal real Result screen (polish comes in Phase 6).
7. Tests: unit (each use case/repo, failures), viewmodel tests for: happy path, offline, reputation unavailable, AI disabled, AI 429, AI invalid output, user without consent. integration_test: (a) happy path with fake backend, (b) airplane-mode path still yields verdict + template explanation.
Acceptance: results appear in <1.5 s offline for typical input; no code path can produce a "safe" label; kill switch tested; analyze/format/tests green.
Report: sequence diagram (mermaid) in docs/architecture.md updated; ADR 0005 (progressive results + fallback); interview notes; commit messages.
