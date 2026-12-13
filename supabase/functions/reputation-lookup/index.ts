import { createServiceClient, requireAnonOrUserAuth } from "../_shared/auth.ts";
import {
  errorResponse,
  handleCorsPreflight,
  jsonResponse,
  readJsonBodyLimited,
} from "../_shared/http.ts";
import { logEvent } from "../_shared/logger.ts";
import { checkRateLimit } from "../_shared/rate_limit.ts";
import { sha256Hex, stripUrlQueryAndFragment } from "../_shared/redaction.ts";
import {
  assertSafePublicTarget,
  followRedirectsSafely,
  type RedirectHop,
} from "../_shared/ssrf.ts";

interface MatchItem {
  source: string;
  category: string;
  firstSeen: string;
}

async function lookupRdapAgeDays(host: string): Promise<number | null> {
  const controller = new AbortController();
  const timer = setTimeout(() => controller.abort(), 2500);
  try {
    const res = await fetch(`https://rdap.org/domain/${encodeURIComponent(host)}`, {
      signal: controller.signal,
    });
    if (!res.ok) {
      await res.body?.cancel();
      return null;
    }
    const data = (await res.json()) as {
      events?: Array<{ eventAction?: string; eventDate?: string }>;
    };
    const reg = data.events?.find((e) => e.eventAction === "registration");
    if (!reg?.eventDate) return null;
    const createdMs = Date.parse(reg.eventDate);
    if (Number.isNaN(createdMs)) return null;
    return Math.max(0, Math.floor((Date.now() - createdMs) / 86_400_000));
  } catch {
    return null;
  } finally {
    clearTimeout(timer);
  }
}

/**
 * Optional Google Safe Browsing v4 check.
 * NON-COMMERCIAL USE ONLY under Google Safe Browsing API terms.
 * Disabled by default; requires SAFE_BROWSING_ENABLED="true" and SAFE_BROWSING_API_KEY.
 */
async function checkSafeBrowsingIfEnabled(
  normalizedUrl: string,
): Promise<MatchItem | null> {
  if (Deno.env.get("SAFE_BROWSING_ENABLED") !== "true") return null;
  const apiKey = Deno.env.get("SAFE_BROWSING_API_KEY") ?? "";
  if (!apiKey) return null;

  const controller = new AbortController();
  const timer = setTimeout(() => controller.abort(), 2500);
  try {
    const res = await fetch(
      `https://safebrowsing.googleapis.com/v4/threatMatches:find?key=${encodeURIComponent(apiKey)}`,
      {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        signal: controller.signal,
        body: JSON.stringify({
          client: { clientId: "scamlens", clientVersion: "1.0" },
          threatInfo: {
            threatTypes: ["MALWARE", "SOCIAL_ENGINEERING", "UNWANTED_SOFTWARE"],
            platformTypes: ["ANY_PLATFORM"],
            threatEntryTypes: ["URL"],
            threatEntries: [{ url: normalizedUrl }],
          },
        }),
      },
    );
    if (!res.ok) {
      await res.body?.cancel();
      return null;
    }
    const data = (await res.json()) as {
      matches?: Array<{ threatType?: string }>;
    };
    const first = data.matches?.[0];
    if (!first) return null;
    return {
      source: "safe_browsing",
      category: (first.threatType ?? "phishing").toLowerCase(),
      firstSeen: new Date().toISOString().slice(0, 10),
    };
  } catch {
    return null;
  } finally {
    clearTimeout(timer);
  }
}

Deno.serve(async (req: Request): Promise<Response> => {
  const preflight = handleCorsPreflight(req);
  if (preflight) return preflight;
  if (req.method !== "POST") return errorResponse(405, "method_not_allowed");

  const authRes = await requireAnonOrUserAuth(req);
  if (!authRes.ok) return errorResponse(401, "unauthorized");

  const bodyRes = await readJsonBodyLimited(req, 8192);
  if (!bodyRes.ok) return errorResponse(bodyRes.status, bodyRes.code);

  const payload = bodyRes.data as {
    urls?: unknown;
    followRedirects?: unknown;
  };
  if (
    !payload ||
    !Array.isArray(payload.urls) ||
    payload.urls.length === 0 ||
    payload.urls.length > 5 ||
    !payload.urls.every((u) => typeof u === "string")
  ) {
    return errorResponse(400, "invalid_urls");
  }

  const followRedirects = payload.followRedirects !== false;
  const service = createServiceClient();

  const limitRes = await checkRateLimit(
    {
      bumpUsage: async (userId, fn, limit) => {
        const { data, error } = await service.rpc("bump_usage", {
          p_user: userId,
          p_fn: fn,
          p_limit: limit,
        });
        if (error) throw error;
        return Boolean(data);
      },
    },
    {
      userId: authRes.auth.userId,
      functionName: "reputation-lookup",
      userDailyLimit: 30,
      globalDailyCap: Number(Deno.env.get("GLOBAL_DAILY_CAP") ?? "1000"),
    },
  ).catch((err) => {
    logEvent("error", "reputation-lookup", "rate_limit_error", {
      msg: String(err),
    });
    return null;
  });

  if (!limitRes) return errorResponse(503, "backend_unavailable");
  if (!limitRes.allowed) {
    return errorResponse(429, "rate_limited", { "Retry-After": "86400" });
  }

  const results = [];
  const checkedAt = new Date().toISOString();

  for (const rawUrl of payload.urls as string[]) {
    const normalized = stripUrlQueryAndFragment(rawUrl);
    if (!normalized) {
      results.push({
        host: "",
        status: "unavailable",
        matches: [],
        domainAgeDays: null,
        redirectChain: [],
        checkedAt,
      });
      continue;
    }

    const host = normalized.hostname.toLowerCase();
    const urlHash = await sha256Hex(normalized.toString());

    let redirectChain: RedirectHop[] = [];
    if (followRedirects) {
      const safe = await assertSafePublicTarget(normalized);
      if (safe.ok) {
        redirectChain = await followRedirectsSafely(normalized);
      }
    }

    const hostsToCheck = Array.from(
      new Set([host, ...redirectChain.map((h) => h.host.toLowerCase())]),
    );

    const { data: rows, error: dbErr } = await service
      .from("threat_indicators")
      .select("source, category, first_seen")
      .or(
        `host.in.(${hostsToCheck.join(",")}),url_hash.eq.${urlHash}`,
      )
      .limit(10);

    if (dbErr) {
      logEvent("error", "reputation-lookup", "db_query_failed", {
        code: dbErr.code ?? "unknown",
      });
      return errorResponse(503, "backend_unavailable");
    }

    const matches: MatchItem[] = (rows ?? []).map((r) => ({
      source: String(r.source),
      category: String(r.category),
      firstSeen: String(r.first_seen).slice(0, 10),
    }));

    const sbMatch = await checkSafeBrowsingIfEnabled(normalized.toString());
    if (sbMatch) matches.push(sbMatch);

    const finalHost = redirectChain.at(-1)?.host ?? host;
    const domainAgeDays = await lookupRdapAgeDays(finalHost);

    results.push({
      host,
      status: matches.length > 0 ? "threatFound" : "noneFound",
      matches,
      domainAgeDays,
      redirectChain,
      checkedAt,
    });
  }

  logEvent("info", "reputation-lookup", "lookup_complete", {
    urlCount: results.length,
    threatCount: results.filter((r) => r.status === "threatFound").length,
  });

  return jsonResponse({ engineHint: "v1", results }, 200);
});
