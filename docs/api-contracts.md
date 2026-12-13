# API contracts (Supabase Edge Functions)

All calls: `Authorization: Bearer <supabase anon-session JWT>` (anonymous sign-in). JSON only. Max body 8 KB. Generic error bodies.

## POST /functions/v1/reputation-lookup
Request:
```json
{ "urls": ["https://example-sbi-kyc.xyz/login"], "followRedirects": true }
```
- <= 5 URLs. Server normalizes, strips query/fragment before any third-party call.
Response 200:
```json
{
  "engineHint": "v1",
  "results": [{
    "host": "example-sbi-kyc.xyz",
    "status": "threatFound | noneFound | unavailable",
    "matches": [{ "source": "openphish", "category": "phishing", "firstSeen": "2026-11-02" }],
    "domainAgeDays": 4,
    "redirectChain": [{"host":"bit.ly","status":301},{"host":"example-sbi-kyc.xyz","status":200}],
    "checkedAt": "2026-12-13T10:00:00Z"
  }]
}
```
Notes: `noneFound` is NOT "safe". Missing sources => `unavailable` for that source. Redirect following is SSRF-hardened (see threat-model T5).
Errors: 400 invalid payload · 401 no session · 429 rate limited (`Retry-After`) · 503 backend/source unavailable.

## POST /functions/v1/explain
Request:
```json
{ "lang":"en", "verdict":"highRisk", "score":72,
  "signals":[{"signalId":"C03","category":"content","evidence":"mentions police/CBI"}],
  "domains":[{"host":"example-sbi-kyc.xyz","ageDays":4,"feedMatch":false}],
  "messageExcerpt":"[redacted excerpt or empty string]" }
```
Response 200:
```json
{ "source":"ai | cache | template",
  "explanation": { "summary":"…", "reasons":[{"signalId":"C03","text":"…"}], "doNow":["…"], "dontDo":["…"] } }
```
If `source` = "template" the `explanation` is null and the app renders local templates.
Server checks: payload schema, excerpt <=400 chars, redaction re-scan (reject if PII patterns remain), signalId allowlist, rate limit, kill switch env `AI_ENABLED`.
Rate limits (initial): 20 explain calls/user/day, 60/IP/day, global daily cap env `GLOBAL_DAILY_CAP`.
Errors: 400 · 401 · 413 · 422 (PII detected) · 429 · 503.

## Scheduled: ingest-feeds (service role / GitHub Action)
Pulls feeds, normalizes to `{host, urlHash, source, category, firstSeen}`, upserts into `threat_indicators`, trims old entries (> 90 days unseen), writes `feed_runs`. Never exposed to the app.

## Client conventions
Timeouts: reputation 4 s, explain 8 s. Retries: 1 with jitter for 503 only. Never retry 429 before `Retry-After`. All failures map to `Failure` types; UI shows localized fallback.
