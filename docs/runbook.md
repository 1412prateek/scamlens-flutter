# ScamLens Operations Runbook

## 1. Deploy Database & Edge Functions
```powershell
supabase link --project-ref paxqzzmcvkulvijnkxcw
supabase db push
supabase functions deploy reputation-lookup
supabase functions deploy explain
supabase functions deploy ingest-feeds --no-verify-jwt
```

## 2. Emergency AI Kill Switch
If Gemini quota spikes, abuse occurs, or a prompt regression is discovered:
1. **Immediate server-side disable:**
   ```powershell
   supabase secrets set AI_ENABLED="false"
   ```
   `explain` immediately returns `200 { "source": "template", "explanation": null }`, and the app renders localized offline templates.
2. **Client-side disable (Phase 5+):** Toggle `ai_enabled = false` in Firebase Remote Config so the app skips network calls entirely.

## 3. Rotating Compromised Keys
- **`GEMINI_API_KEY`:** Revoke in Google AI Studio → generate new key → `supabase secrets set GEMINI_API_KEY="..."`. (App never holds this key; no APK update needed.)
- **`URLHAUS_AUTH_KEY`:** Regenerate at `https://auth.abuse.ch/` → `supabase secrets set URLHAUS_AUTH_KEY="..."`.
- **`INGEST_TOKEN`:** Generate a new 32-byte random token → `supabase secrets set INGEST_TOKEN="..."` → update GitHub Actions secret `INGEST_TOKEN`.
- **Supabase `service_role` key:** Rotate in Supabase Dashboard → Settings → API (Edge Functions automatically pick up the updated `SUPABASE_SERVICE_ROLE_KEY`).

## 4. Handling Gemini 429 / Quota Exhaustion
- `explain` checks the 7-day `explanation_cache` first, tries `GEMINI_MODEL`, falls back to `GEMINI_MODEL_FALLBACK`, and on any 429/5xx returns `{ "source": "template", "explanation": null }`.
- Lower `GLOBAL_DAILY_CAP` (e.g. `supabase secrets set GLOBAL_DAILY_CAP="200"`) to preserve quota for high-risk scans.

## 5. Handling Feed Ingestion Failures
- Inspect `public.feed_runs` in Supabase SQL Editor (`select * from public.feed_runs order by started_at desc limit 20;`).
- If one feed (e.g. URLhaus) fails, `ingest-feeds` logs the error in `feed_runs` and still completes OpenPhish + `prune_old_records()`.
- Re-run manually via `scripts/smoke.sh` step 4 or GitHub Actions `workflow_dispatch`.
