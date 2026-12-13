# ADR 0002: Deterministic Rules Engine vs. On-Device ML Classifier (v1.0)

## Context
ScamLens must classify suspicious messages, URLs, and payment requests offline, explain every warning sign in plain English/Hindi, and guarantee that Gemini or any stochastic model never alters or invents a verdict.

## Decision
Use a deterministic, rule-based pure-Dart engine (`scam_risk_engine`) with explicit integer weights, curated multilingual patterns (English, Devanagari Hindi, Hinglish), and a labelled JSON corpus for v1.0. Defer any on-device TFLite text classifier to v1.1+ as an additive signal rather than a replacement.

## Consequences
- **Pros:**
  - 100% explainable: every score maps directly to named signals (`U01`–`U14`, `C01`–`C10`, `P01`–`P03`, `X01`).
  - Fast (< 5 ms/message), deterministic, zero model binary bloat in the APK.
  - Easy to audit and tune against regression corpus samples.
- **Cons:**
  - Novel scam phrasing outside curated patterns can miss until new rules/keywords are added.
  - Requires human verification of `brands.json` `officialDomains` to minimize lookalike/brand false positives.

