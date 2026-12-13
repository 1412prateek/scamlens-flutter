#!/usr/bin/env bash
set -euo pipefail

: "${SUPABASE_URL:?Set SUPABASE_URL (e.g. https://paxqzzmcvkulvijnkxcw.supabase.co)}"
: "${ANON_JWT:?Set ANON_JWT (Supabase anonymous-session JWT)}"
: "${INGEST_TOKEN:?Set INGEST_TOKEN (bearer token for ingest-feeds)}"

echo "=== 1. reputation-lookup ==="
curl -sS -w "\nHTTP %{http_code}\n" \
  -X POST "${SUPABASE_URL}/functions/v1/reputation-lookup" \
  -H "Authorization: Bearer ${ANON_JWT}" \
  -H "Content-Type: application/json" \
  -d '{"urls":["https://example.com/login"],"followRedirects":true}'

echo "=== 2. explain (valid redacted payload) ==="
curl -sS -w "\nHTTP %{http_code}\n" \
  -X POST "${SUPABASE_URL}/functions/v1/explain" \
  -H "Authorization: Bearer ${ANON_JWT}" \
  -H "Content-Type: application/json" \
  -d '{
    "lang":"en",
    "verdict":"highRisk",
    "score":72,
    "signals":[{"signalId":"C03","category":"content","evidence":"authority:cbi"}],
    "domains":[{"host":"example-sbi-kyc.xyz","ageDays":4,"feedMatch":false}],
    "messageExcerpt":"[NAME] call [PHONE] from CBI"
  }'

echo "=== 3. explain (unredacted PII -> expect HTTP 422) ==="
curl -sS -w "\nHTTP %{http_code}\n" \
  -X POST "${SUPABASE_URL}/functions/v1/explain" \
  -H "Authorization: Bearer ${ANON_JWT}" \
  -H "Content-Type: application/json" \
  -d '{
    "lang":"en",
    "verdict":"highRisk",
    "score":72,
    "signals":[{"signalId":"C03","category":"content","evidence":"authority:cbi"}],
    "domains":[],
    "messageExcerpt":"Call 9876543210 now"
  }'

echo "=== 4. ingest-feeds ==="
curl -sS -w "\nHTTP %{http_code}\n" \
  -X POST "${SUPABASE_URL}/functions/v1/ingest-feeds" \
  -H "Authorization: Bearer ${INGEST_TOKEN}"
