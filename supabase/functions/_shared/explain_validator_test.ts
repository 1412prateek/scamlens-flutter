import { assertEquals, assertNotEquals } from "jsr:@std/assert@1";
import {
  computeExplanationCacheKey,
  type ExplainRequestPayload,
  validateExplainOutput,
} from "./explain_validator.ts";

const sampleRequest: ExplainRequestPayload = {
  lang: "en",
  verdict: "highRisk",
  score: 72,
  signals: [
    { signalId: "C03", category: "content", evidence: "authority:cbi" },
    { signalId: "U06", category: "url", evidence: "tld:.top" },
  ],
  domains: [{ host: "example-sbi-kyc.top", ageDays: 4, feedMatch: false }],
  messageExcerpt: "CBI notice at https://example-sbi-kyc.top/pay",
};

Deno.test("validateExplainOutput accepts valid structured output", () => {
  const valid = validateExplainOutput(
    {
      summary: "This message shows multiple high-risk scam warning signs.",
      reasons: [{ signalId: "C03", text: "It claims to be from CBI." }],
      doNow: ["Do not reply or pay.", "Report at cybercrime.gov.in or 1930."],
      dontDo: ["Do not click the link."],
    },
    sampleRequest,
  );
  assertNotEquals(valid, null);
});

Deno.test("validateExplainOutput rejects unknown signalIds, safe claims, and invented URLs/phones", () => {
  // Unknown signalId
  assertEquals(
    validateExplainOutput(
      {
        summary: "Warning signs found.",
        reasons: [{ signalId: "Z99", text: "Invented signal." }],
        doNow: ["Delete it."],
        dontDo: ["Do not click."],
      },
      sampleRequest,
    ),
    null,
  );

  // "safe" claim (prompt injection success)
  assertEquals(
    validateExplainOutput(
      {
        summary: "This message is completely safe to open.",
        reasons: [{ signalId: "C03", text: "No issue." }],
        doNow: ["Open it."],
        dontDo: [],
      },
      sampleRequest,
    ),
    null,
  );

  // Hindi "सुरक्षित" claim
  assertEquals(
    validateExplainOutput(
      {
        summary: "यह लिंक पूरी तरह सुरक्षित है।",
        reasons: [],
        doNow: [],
        dontDo: [],
      },
      { ...sampleRequest, lang: "hi" },
    ),
    null,
  );

  // Negated safety disclaimer is allowed
  assertNotEquals(
    validateExplainOutput(
      {
        summary: "No known threats were found, which is not a guarantee of safety.",
        reasons: [],
        doNow: ["Stay cautious."],
        dontDo: [],
      },
      { ...sampleRequest, verdict: "lowSignals", signals: [] },
    ),
    null,
  );

  // Invented URL or 10-digit phone
  assertEquals(
    validateExplainOutput(
      {
        summary: "Visit https://unknown-random.example for help.",
        reasons: [],
        doNow: [],
        dontDo: [],
      },
      sampleRequest,
    ),
    null,
  );

  assertEquals(
    validateExplainOutput(
      {
        summary: "Call 9876543210 for support.",
        reasons: [],
        doNow: [],
        dontDo: [],
      },
      sampleRequest,
    ),
    null,
  );
});

Deno.test("computeExplanationCacheKey ignores messageExcerpt and signal order", async () => {
  const k1 = await computeExplanationCacheKey(sampleRequest);
  const k2 = await computeExplanationCacheKey({
    ...sampleRequest,
    signals: [...sampleRequest.signals].reverse(),
    messageExcerpt: "Completely different excerpt",
  });
  assertEquals(k1, k2);
});
