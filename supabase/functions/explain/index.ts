import { createServiceClient, requireAnonOrUserAuth } from "../_shared/auth.ts";
import {
  computeExplanationCacheKey,
  type ExplainRequestPayload,
  GEMINI_RESPONSE_SCHEMA,
  GEMINI_SYSTEM_INSTRUCTION,
  validateExplainOutput,
} from "../_shared/explain_validator.ts";
import {
  errorResponse,
  handleCorsPreflight,
  jsonResponse,
  readJsonBodyLimited,
} from "../_shared/http.ts";
import { logEvent } from "../_shared/logger.ts";
import { checkRateLimit } from "../_shared/rate_limit.ts";
import { detectUnredactedPii } from "../_shared/redaction.ts";

const ALLOWED_VERDICTS = new Set([
  "confirmedThreat",
  "highRisk",
  "suspicious",
  "lowSignals",
  "unknown",
]);

function isValidExplainRequest(data: unknown): data is ExplainRequestPayload {
  if (!data || typeof data !== "object") return false;
  const obj = data as Record<string, unknown>;
  if (obj.lang !== "en" && obj.lang !== "hi") return false;
  if (typeof obj.verdict !== "string" || !ALLOWED_VERDICTS.has(obj.verdict)) {
    return false;
  }
  if (typeof obj.score !== "number" || obj.score < 0 || obj.score > 100) {
    return false;
  }
  if (!Array.isArray(obj.signals) || obj.signals.length > 20) return false;
  if (!Array.isArray(obj.domains) || obj.domains.length > 10) return false;
  if (typeof obj.messageExcerpt !== "string" || obj.messageExcerpt.length > 400) {
    return false;
  }
  return true;
}

async function callGemini(
  model: string,
  apiKey: string,
  payload: ExplainRequestPayload,
): Promise<unknown | null> {
  const controller = new AbortController();
  const timer = setTimeout(() => controller.abort(), 6500);
  try {
    const res = await fetch(
      `https://generativelanguage.googleapis.com/v1beta/models/${encodeURIComponent(model)}:generateContent?key=${encodeURIComponent(apiKey)}`,
      {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        signal: controller.signal,
        body: JSON.stringify({
          systemInstruction: {
            parts: [{ text: GEMINI_SYSTEM_INSTRUCTION }],
          },
          contents: [
            {
              role: "user",
              parts: [{ text: JSON.stringify(payload) }],
            },
          ],
          generationConfig: {
            responseMimeType: "application/json",
            responseSchema: GEMINI_RESPONSE_SCHEMA,
            temperature: 0.2,
          },
        }),
      },
    );

    if (!res.ok) {
      await res.body?.cancel();
      return null;
    }

    const body = (await res.json()) as {
      candidates?: Array<{
        content?: { parts?: Array<{ text?: string }> };
      }>;
    };
    const text = body.candidates?.[0]?.content?.parts?.[0]?.text;
    if (!text) return null;
    return JSON.parse(text);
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

  if (!isValidExplainRequest(bodyRes.data)) {
    return errorResponse(400, "invalid_payload");
  }
  const payload = bodyRes.data;

  // Server-side PII re-scan (reject 422 if unredacted PII remains).
  const piiMatch = detectUnredactedPii(payload.messageExcerpt);
  if (piiMatch) {
    logEvent("warn", "explain", "pii_rejected", { category: piiMatch });
    return errorResponse(422, "pii_detected");
  }

  if (Deno.env.get("AI_ENABLED") === "false") {
    return jsonResponse({ source: "template", explanation: null }, 200);
  }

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
      functionName: "explain",
      userDailyLimit: 20,
      globalDailyCap: Number(Deno.env.get("GLOBAL_DAILY_CAP") ?? "500"),
    },
  ).catch((err) => {
    logEvent("error", "explain", "rate_limit_error", { msg: String(err) });
    return null;
  });

  if (!limitRes) return errorResponse(503, "backend_unavailable");
  if (!limitRes.allowed) {
    return errorResponse(429, "rate_limited", { "Retry-After": "86400" });
  }

  // 7-day cache lookup by canonical evidence hash (excludes excerpt).
  const cacheKey = await computeExplanationCacheKey(payload);
  const sevenDaysAgo = new Date(Date.now() - 7 * 86_400_000).toISOString();
  const { data: cached } = await service
    .from("explanation_cache")
    .select("payload")
    .eq("cache_key", cacheKey)
    .gte("created_at", sevenDaysAgo)
    .maybeSingle();

  if (cached?.payload) {
    const validatedCached = validateExplainOutput(cached.payload, payload);
    if (validatedCached) {
      logEvent("info", "explain", "cache_hit", { lang: payload.lang });
      return jsonResponse({ source: "cache", explanation: validatedCached }, 200);
    }
  }

  const apiKey = Deno.env.get("GEMINI_API_KEY") ?? "";
  const primaryModel = Deno.env.get("GEMINI_MODEL") ?? "";
  const fallbackModel = Deno.env.get("GEMINI_MODEL_FALLBACK") ?? "";

  if (!apiKey || !primaryModel) {
    return jsonResponse({ source: "template", explanation: null }, 200);
  }

  let rawModelOut = await callGemini(primaryModel, apiKey, payload);
  if (!rawModelOut && fallbackModel) {
    rawModelOut = await callGemini(fallbackModel, apiKey, payload);
  }

  const validated = validateExplainOutput(rawModelOut, payload);
  if (!validated) {
    logEvent("warn", "explain", "fallback_to_template", { lang: payload.lang });
    return jsonResponse({ source: "template", explanation: null }, 200);
  }

  await service.from("explanation_cache").upsert({
    cache_key: cacheKey,
    lang: payload.lang,
    payload: validated,
    created_at: new Date().toISOString(),
  });

  logEvent("info", "explain", "ai_success", { lang: payload.lang });
  return jsonResponse({ source: "ai", explanation: validated }, 200);
});
