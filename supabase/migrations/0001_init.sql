-- ScamLens initial schema. RLS on; only the service role (Edge Functions) touches these tables.
create extension if not exists pgcrypto;

create table if not exists public.threat_indicators (
  id bigint generated always as identity primary key,
  host text not null,
  url_hash text,                       -- sha256 of normalized URL without query/fragment
  source text not null,                -- openphish | phishtank | urlhaus | ...
  category text not null default 'phishing',
  first_seen timestamptz not null default now(),
  last_seen timestamptz not null default now(),
  unique (host, source, url_hash)
);
create index if not exists threat_indicators_host_idx on public.threat_indicators (host);
create index if not exists threat_indicators_urlhash_idx on public.threat_indicators (url_hash);
create index if not exists threat_indicators_lastseen_idx on public.threat_indicators (last_seen);

create table if not exists public.feed_runs (
  id bigint generated always as identity primary key,
  source text not null,
  started_at timestamptz not null default now(),
  finished_at timestamptz,
  rows_upserted int default 0,
  status text not null default 'running',
  error text
);

create table if not exists public.api_usage (
  user_id uuid not null,
  day date not null default current_date,
  function_name text not null,
  count int not null default 0,
  primary key (user_id, day, function_name)
);

create table if not exists public.explanation_cache (
  cache_key text primary key,          -- sha256 of canonical evidence JSON (no excerpt)
  lang text not null,
  payload jsonb not null,
  created_at timestamptz not null default now()
);

alter table public.threat_indicators enable row level security;
alter table public.feed_runs enable row level security;
alter table public.api_usage enable row level security;
alter table public.explanation_cache enable row level security;
-- No policies => no access for anon/authenticated roles. Service role bypasses RLS.

-- Atomic rate-limit counter used by Edge Functions
create or replace function public.bump_usage(p_user uuid, p_fn text, p_limit int)
returns boolean language plpgsql security definer set search_path = public as $$
declare c int;
begin
  insert into public.api_usage (user_id, day, function_name, count)
  values (p_user, current_date, p_fn, 1)
  on conflict (user_id, day, function_name) do update set count = api_usage.count + 1
  returning count into c;
  return c <= p_limit;
end $$;
revoke all on function public.bump_usage(uuid, text, int) from public, anon, authenticated;
