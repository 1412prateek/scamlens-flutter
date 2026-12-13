# 02 — Risk engine (Phase 2) — pure Dart, test-first
Mode: Planning. Then implement rule-by-rule using /add-risk-rule. Use the risk-rule-authoring skill.

Goal: implement docs/risk-engine-spec.md in packages/scam_risk_engine with ZERO Flutter dependencies.
Tasks (in this order, test-first):
1. TextNormalizer (NFKC, lowercase, zero-width strip, confusable folding, whitespace) + tests incl. Devanagari and evasion cases.
2. UrlExtractor + UrlParser/ParsedUrl (scheme, host, registrable domain, tld, subdomain labels, path, hasQuery). Handle URLs without scheme, trailing punctuation, "hxxp", spaced dots, IDN/punycode, IP hosts, userinfo. Bundle a small public-suffix subset OR evaluate a maintained lib (propose first).
3. Data files: keywords (en, hi, hinglish) per content rule, shorteners, risky TLDs, brands.json (leave officialDomains as `TODO_HUMAN_VERIFY` placeholders where unsure — do NOT guess).
4. Rules U01–U13, C01–C10, P01–P03, X01 combination bonus, I-info signals. One class per rule, each with doc comment stating false-positive risk.
5. Scorer + verdict mapping exactly as spec (including reputation merge for confirmedThreat and lookup-unavailable note).
6. Corpus: create >=60 JSON samples (cover the 18 listed in the spec, add Hindi/Hinglish/evasion/benign lookalikes). Corpus runner test asserting expectations.
7. A CLI `bin/scan.dart` that prints verdict + signals for a text arg (for demos/GIFs).
8. package README with rule table and a precision/recall table generated from the corpus (script).
Constraints: deterministic, no I/O, no network, no randomness. Each rule <5 ms typical; add a benchmark test over 1,000 messages.
Acceptance: `dart analyze` + `dart test` green; coverage >= 85% for the package; false-positive check on all benign samples.
Report: table of rule -> tests count; corpus results; known weaknesses; ADR 0002 (rules vs ML); interview notes; commit messages (one per logical step).
