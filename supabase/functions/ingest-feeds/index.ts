import { createServiceClient } from "../_shared/auth.ts";
import { errorResponse, jsonResponse } from "../_shared/http.ts";
import { logEvent } from "../_shared/logger.ts";
import { sha256Hex, stripUrlQueryAndFragment } from "../_shared/redaction.ts";

interface IndicatorRow {
  host: string;
  url_hash: string;
  source: string;
  category: string;
  last_seen: string;
}

function constantTimeEquals(a: string, b: string): boolean {
  if (a.length !== b.length) return false;
  let diff = 0;
  for (let i = 0; i < a.length; i++) {
    diff |= a.charCodeAt(i) ^ b.charCodeAt(i);
  }
  return diff === 0;
}

async function fetchOpenPhish(): Promise<IndicatorRow[]> {
  const res = await fetch("https://openphish.com/feed.txt");
  if (!res.ok) {
    await res.body?.cancel();
    throw new Error(`OpenPhish HTTP ${res.status}`);
  }
  const text = await res.text();
  const now = new Date().toISOString();
  const rows: IndicatorRow[] = [];

  for (const line of text.split(/\r?\n/)) {
    const parsed = stripUrlQueryAndFragment(line);
    if (!parsed) continue;
    rows.push({
      host: parsed.hostname.toLowerCase(),
      url_hash: await sha256Hex(parsed.toString()),
      source: "openphish",
      category: "phishing",
      last_seen: now,
    });
    if (rows.length >= 2000) break;
  }
  return rows;
}

async function fetchUrlhaus(authKey: string): Promise<IndicatorRow[]> {
  const res = await fetch("https://urlhaus-api.abuse.ch/v1/urls/recent/limit/1000/", {
    headers: { "Auth-Key": authKey },
  });
  if (!res.ok) {
    await res.body?.cancel();
    throw new Error(`URLhaus HTTP ${res.status}`);
  }
  const data = (await res.json()) as {
    urls?: Array<{ url?: string; threat?: string }>;
  };
  const now = new Date().toISOString();
  const rows: IndicatorRow[] = [];

  for (const item of data.urls ?? []) {
    if (!item.url) continue;
    const parsed = stripUrlQueryAndFragment(item.url);
    if (!parsed) continue;
    rows.push({
      host: parsed.hostname.toLowerCase(),
      url_hash: await sha256Hex(parsed.toString()),
      source: "urlhaus",
      category: item.threat ?? "malware",
      last_seen: now,
    });
  }
  return rows;
}

Deno.serve(async (req: Request): Promise<Response> => {
  if (req.method !== "POST") return errorResponse(405, "method_not_allowed");

  const expectedToken = Deno.env.get("INGEST_TOKEN") ?? "";
  const authHeader = req.headers.get("authorization") ?? "";
  const providedToken = authHeader.toLowerCase().startsWith("bearer ")
    ? authHeader.slice(7).trim()
    : "";

  if (!expectedToken || !constantTimeEquals(providedToken, expectedToken)) {
    return errorResponse(401, "unauthorized");
  }

  const service = createServiceClient();
  const summary: Record<string, number | string> = {};

  const ingestSource = async (
    source: string,
    loader: () => Promise<IndicatorRow[]>,
  ) => {
    const { data: runRow } = await service
      .from("feed_runs")
      .insert({ source, status: "running" })
      .select("id")
      .single();

    try {
      const rows = await loader();
      for (let i = 0; i < rows.length; i += 500) {
        const batch = rows.slice(i, i + 500);
        const { error } = await service
          .from("threat_indicators")
          .upsert(batch, { onConflict: "host,source,url_hash" });
        if (error) throw error;
      }

      if (runRow?.id) {
        await service
          .from("feed_runs")
          .update({
            status: "success",
            rows_upserted: rows.length,
            finished_at: new Date().toISOString(),
          })
          .eq("id", runRow.id);
      }
      summary[source] = rows.length;
    } catch (err) {
      if (runRow?.id) {
        await service
          .from("feed_runs")
          .update({
            status: "error",
            error: String(err).slice(0, 500),
            finished_at: new Date().toISOString(),
          })
          .eq("id", runRow.id);
      }
      summary[source] = "error";
      logEvent("error", "ingest-feeds", "feed_failed", {
        source,
        msg: String(err).slice(0, 200),
      });
    }
  };

  await ingestSource("openphish", fetchOpenPhish);

  const urlhausKey = Deno.env.get("URLHAUS_AUTH_KEY") ?? "";
  if (urlhausKey) {
    await ingestSource("urlhaus", () => fetchUrlhaus(urlhausKey));
  }

  await service.rpc("prune_old_records");
  logEvent("info", "ingest-feeds", "ingest_complete", {});

  return jsonResponse({ ok: true, summary }, 200);
});
