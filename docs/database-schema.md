# Database schema (Supabase Postgres)
SQL is in `supabase/migrations/0001_init.sql`. RLS enabled everywhere; app role has NO direct table access except where stated.

| Table | Purpose | Who can access |
|---|---|---|
| threat_indicators | Mirrored feed entries (host, url_hash, source, category, first_seen, last_seen) | service role only (read via Edge Function) |
| feed_runs | Ingestion audit log | service role only |
| api_usage | Per-user/day counters for rate limiting | service role only |
| explanation_cache | evidence-hash -> explanation JSON (no raw messages) | service role only |
| (v1.2) reports | Community reports with moderation state | authenticated insert own; moderators read |

Design notes: index on `threat_indicators(host)` and `(url_hash)`. Keep raw user content out of every table. Storage growth: prune by `last_seen`.
