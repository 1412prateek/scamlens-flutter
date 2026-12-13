-- Phase 4 improvements: cache TTL index, null-safe host uniqueness, and retention pruning.

create index if not exists explanation_cache_created_at_idx
  on public.explanation_cache (created_at);

-- Ensure host-only threat indicators (where url_hash is null) do not duplicate per source.
create unique index if not exists threat_indicators_host_source_nullhash_uidx
  on public.threat_indicators (host, source)
  where url_hash is null;

-- Retention pruning called by ingest-feeds (service role only).
create or replace function public.prune_old_records()
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  deleted_indicators int := 0;
  deleted_cache int := 0;
  deleted_usage int := 0;
begin
  delete from public.threat_indicators
  where last_seen < now() - interval '90 days';
  get diagnostics deleted_indicators = row_count;

  delete from public.explanation_cache
  where created_at < now() - interval '7 days';
  get diagnostics deleted_cache = row_count;

  delete from public.api_usage
  where day < current_date - 30;
  get diagnostics deleted_usage = row_count;

  return jsonb_build_object(
    'deleted_indicators', deleted_indicators,
    'deleted_cache', deleted_cache,
    'deleted_usage', deleted_usage
  );
end $$;

revoke all on function public.prune_old_records() from public, anon, authenticated;
