# Supabase Setup & Deploy Guide (ScamLens)

Project Ref: `paxqzzmcvkulvijnkxcw`  
Project URL: `https://paxqzzmcvkulvijnkxcw.supabase.co`

> **Security rule:** Never commit `service_role`, `GEMINI_API_KEY`, `URLHAUS_AUTH_KEY`, or `INGEST_TOKEN` to git or paste them into chat.

---

## 1. Dashboard Settings (One-Time)
1. Open your Supabase project (`paxqzzmcvkulvijnkxcw`).
2. Go to **Authentication → Sign In / Providers** (or **Auth Settings**).
3. Enable **Allow anonymous sign-ins** and save.
   - Required so the Flutter app can obtain an anonymous session JWT for per-user rate limiting without creating user accounts.

---

## 2. Install CLI Tools (Recommended)
Run in PowerShell (or use the Supabase Dashboard SQL Editor / Edge Functions UI as an alternative):
- **Deno** (for running Edge Function unit tests locally):
  ```powershell
  irm https://deno.land/install.ps1 | iex
  ```
- **Supabase CLI** (via Scoop or npm):
  ```powershell
  scoop bucket add supabase https://github.com/supabase/scoop-bucket.git
  scoop install supabase
  ```
  *(Or `npm install -g supabase` if Node.js is installed.)*

---

## 3. Link Project & Apply Database Migrations
From `d:\ScamLens`:
```powershell
supabase login
supabase link --project-ref paxqzzmcvkulvijnkxcw
supabase db push
```
This applies:
- `supabase/migrations/0001_init.sql` (tables: `threat_indicators`, `feed_runs`, `api_usage`, `explanation_cache`, RLS enabled, `bump_usage` RPC)
- `supabase/migrations/0002_cache_and_prune.sql` (added in Phase 4: cache TTL index + `prune_old_records()` cleanup function)

*(Dashboard alternative: open **SQL Editor** and run `0001_init.sql`, then `0002_cache_and_prune.sql`.)*

---

## 4. Gather & Set Edge Function Secrets
Obtain these keys yourself:
- **`GEMINI_API_KEY`**: from Google AI Studio.
- **`GEMINI_MODEL`**: check Google AI Studio for the currently available free-tier Flash model ID.
- **`GEMINI_MODEL_FALLBACK`**: secondary free-tier Flash model ID (optional).
- **`URLHAUS_AUTH_KEY`**: free Auth-Key from abuse.ch (`https://auth.abuse.ch/`).
- **`INGEST_TOKEN`**: generate a random secret string locally (e.g. `[Convert]::ToBase64String((1..32 | ForEach-Object { Get-Random -Maximum 256 }))`).

Set them in Supabase (never in `.env` committed to git):
```powershell
supabase secrets set `
  GEMINI_API_KEY="<your-gemini-key>" `
  GEMINI_MODEL="<current-free-flash-model>" `
  GEMINI_MODEL_FALLBACK="<fallback-flash-model>" `
  URLHAUS_AUTH_KEY="<your-urlhaus-auth-key>" `
  INGEST_TOKEN="<your-random-ingest-token>" `
  AI_ENABLED="true" `
  GLOBAL_DAILY_CAP="500" `
  SAFE_BROWSING_ENABLED="false"
```

---

## 5. Deploy the 3 Edge Functions (After Phase 4 Code Is Written)
- `reputation-lookup` and `explain` verify the Supabase anonymous-session JWT:
  ```powershell
  supabase functions deploy reputation-lookup
  supabase functions deploy explain
  ```
- `ingest-feeds` is called by GitHub Actions / cron using `Authorization: Bearer <INGEST_TOKEN>` (not a Supabase user JWT), so deploy it with `--no-verify-jwt`:
  ```powershell
  supabase functions deploy ingest-feeds --no-verify-jwt
  ```

---

## 6. Verify Locally & Live (After Phase 4 Code Is Written)
1. **Run Deno unit tests** (validation, PII re-scan, SSRF IP/host blocklist, output validator, rate limiter):
   ```powershell
   deno test --allow-env supabase/functions
   ```
2. **Run smoke tests** against your deployed functions using `scripts/smoke.sh` (pass an anon JWT and `INGEST_TOKEN` via environment variables).
3. **Feed ingestion (GitHub Actions):** Add `SUPABASE_URL`, `SUPABASE_SERVICE_ROLE_KEY` (or function URL + `INGEST_TOKEN`) to **GitHub Repo → Settings → Secrets and variables → Actions** if you want `.github/workflows/feeds.yml` to run on schedule.

