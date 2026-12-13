const INDIAN_MOBILE_RE = /(?:\+?91[\s-]?)?[6-9]\d{4}[\s-]?\d{5}\b/;
const AADHAAR_RE = /\b\d{4}[\s-]\d{4}[\s-]\d{4}\b/;
const PAN_RE = /\b[A-Z]{5}\d{4}[A-Z]\b/;
const IFSC_RE = /\b[A-Z]{4}0[A-Z0-9]{6}\b/;
const EMAIL_RE = /\b[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}\b/;
const UPI_ID_RE =
  /\b[a-z0-9._-]+@(?:okaxis|okicici|okhdfcbank|oksbi|ybl|ibl|axl|paytm|upi|apl|fbl)\b/i;
const URL_QUERY_RE = /https?:\/\/[^\s]*[?#][^\s]*/i;
const OTP_DIGITS_RE =
  /\b(?:otp|code|pin|cvv)\b[\s:=-]{0,12}\d{4,8}\b|\b\d{4,8}\b[\s:=-]{0,12}\b(?:otp|code|pin|cvv)\b/i;
const CARD_CANDIDATE_RE = /\b(?:\d[\s-]?){13,19}\b/g;
const ACCOUNT_DIGITS_RE = /\b\d{9,18}\b/;

export function passesLuhn(digits: string): boolean {
  let sum = 0;
  let alt = false;
  for (let i = digits.length - 1; i >= 0; i--) {
    let n = Number(digits[i]);
    if (alt) {
      n *= 2;
      if (n > 9) n -= 9;
    }
    sum += n;
    alt = !alt;
  }
  return digits.length >= 13 && digits.length <= 19 && sum % 10 === 0;
}

/**
 * Server-side PII re-scan matching `docs/gemini-spec.md`.
 * Returns the first matched PII category, or `null` if clean.
 */
export function detectUnredactedPii(text: string): string | null {
  if (!text) return null;
  if (INDIAN_MOBILE_RE.test(text)) return "phone";
  if (AADHAAR_RE.test(text)) return "id_number";
  if (PAN_RE.test(text)) return "pan";
  if (IFSC_RE.test(text)) return "ifsc";
  if (EMAIL_RE.test(text)) return "email";
  if (UPI_ID_RE.test(text)) return "upi_id";
  if (URL_QUERY_RE.test(text)) return "url_query";
  if (OTP_DIGITS_RE.test(text)) return "otp";

  for (const match of text.matchAll(CARD_CANDIDATE_RE)) {
    const digits = match[0].replace(/[\s-]/g, "");
    if (passesLuhn(digits)) return "card";
  }

  if (ACCOUNT_DIGITS_RE.test(text)) return "account";
  return null;
}

/**
 * Normalizes a URL and strips query/fragment before any outbound lookup.
 */
export function stripUrlQueryAndFragment(rawUrl: string): URL | null {
  try {
    const withScheme = /^https?:\/\//i.test(rawUrl)
      ? rawUrl.trim()
      : `https://${rawUrl.trim()}`;
    const parsed = new URL(withScheme);
    if (parsed.protocol !== "http:" && parsed.protocol !== "https:") {
      return null;
    }
    if (parsed.username || parsed.password) {
      return null;
    }
    parsed.search = "";
    parsed.hash = "";
    return parsed;
  } catch {
    return null;
  }
}

export async function sha256Hex(input: string): Promise<string> {
  const bytes = new TextEncoder().encode(input);
  const digest = await crypto.subtle.digest("SHA-256", bytes);
  return Array.from(new Uint8Array(digest))
    .map((b) => b.toString(16).padStart(2, "0"))
    .join("");
}
