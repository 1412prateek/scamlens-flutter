import { assertEquals } from "jsr:@std/assert@1";
import { detectUnredactedPii, stripUrlQueryAndFragment } from "./redaction.ts";

Deno.test("detectUnredactedPii catches unredacted Indian PII and query strings", () => {
  assertEquals(detectUnredactedPii("Call 9876543210 now"), "phone");
  assertEquals(detectUnredactedPii("Aadhaar 1234 5678 9012"), "id_number");
  assertEquals(detectUnredactedPii("PAN ABCDE1234F"), "pan");
  assertEquals(detectUnredactedPii("IFSC SBIN0001234"), "ifsc");
  assertEquals(detectUnredactedPii("Mail user@example.com"), "email");
  assertEquals(detectUnredactedPii("Pay ram@okaxis"), "upi_id");
  assertEquals(detectUnredactedPii("Visit https://evil.com/a?token=1"), "url_query");
  assertEquals(detectUnredactedPii("Your OTP is 482910"), "otp");
  assertEquals(detectUnredactedPii("Card 4532 0151 1283 0366"), "card");
});

Deno.test("detectUnredactedPii accepts properly redacted excerpts", () => {
  const clean =
    "Dear [NAME], call [PHONE] or pay [UPI_ID] at https://evil.com/a?[REDACTED]";
  assertEquals(detectUnredactedPii(clean), null);
});

Deno.test("stripUrlQueryAndFragment removes query/fragment and rejects userinfo", () => {
  const stripped = stripUrlQueryAndFragment("https://evil.com/kyc?id=1#frag");
  assertEquals(stripped?.toString(), "https://evil.com/kyc");
  assertEquals(stripUrlQueryAndFragment("http://bank.com@evil.com/login"), null);
  assertEquals(stripUrlQueryAndFragment("javascript:alert(1)"), null);
});
