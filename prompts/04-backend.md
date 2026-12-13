# 04 — Supabase backend (Phase 4)
Mode: Planning. Ask me for any secrets via docs/human-tasks.md — never invent them.

Goal: deploy the three Edge Functions to spec (docs/api-contracts.md, gemini-spec.md, threat-model.md).
Tasks:
1. Review supabase/migrations/0001_init.sql; propose improvements (indexes, pruning job). Apply with Supabase CLI; give me the exact commands.
2. Shared Edge Function utilities (supabase/functions/_shared): auth (verify JWT + get user), validation (zod or hand-rolled), rate limit via `bump_usage`, JSON error helper, structured logging w/o PII.
3. `reputation-lookup`: normalize URLs (strip query/fragment), lookup `threat_indicators` by host/url_hash, RDAP domain-age lookup (timeout, cache), SSRF-hardened redirect follower (resolve DNS, block private/loopback/link-local/metadata IPs, max 5 hops, 3 s/hop, 256 KB cap, HEAD then GET, no cookies/JS). Optional Safe Browsing/VirusTotal behind env flags (`SAFE_BROWSING_ENABLED` etc.), off by default; note Safe Browsing non-commercial restriction in code comments.
4. `explain`: validate payload, re-scan excerpt for PII (reject 422), canonical cache key, cache lookup, call Gemini (model from env, structured JSON schema), validate output per gemini-spec, kill-switch env, daily caps, graceful template hint on any failure.
5. `ingest-feeds`: fetch OpenPhish community feed + URLhaus (needs auth key) + others I enable; normalize; upsert; prune; write feed_runs; require a bearer INGEST_TOKEN.
6. Tests: Deno tests for validation, redaction re-scan, SSRF guard (table of blocked IPs/hosts), output validator (including injection attempts), rate limiter. A `scripts/smoke.sh` that curls each function (placeholders for tokens).
7. docs/runbook.md: deploy, rotate keys, kill switch, quota exhaustion, feed failure.
Acceptance: all Deno tests pass; I can deploy and run smoke.sh; SSRF test list passes; no secrets in repo.
Report: what is verified vs only reasoned about; ADR 0004 (server-side redirect + SSRF); interview notes; commit messages.
