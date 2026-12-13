---
name: risk-rule-authoring
description: Use when creating or modifying a ScamLens risk-engine rule or signal. Defines the rule interface, weighting, naming, and test conventions.
---
# Authoring a risk rule

## Interface (packages/scam_risk_engine)
```dart
abstract interface class RiskRule {
  String get id;            // e.g. 'U08'
  SignalCategory get category;
  List<Signal> evaluate(ScanContext ctx); // pure, deterministic, no I/O
}
```
`Signal` = id, category, weight (int), evidence (short, PII-free string), explanationKey (ARB key).

## Conventions
- IDs: U=URL, D=Domain/reputation, C=Content, P=Payment, X=Combination. Never reuse or renumber IDs.
- Weights are integers 1-40. Reputation hits are not weighted; they set `confirmedThreat` directly.
- Evidence must never contain full message text, numbers, or query strings.
- Text rules must handle: English, Devanagari Hindi, Hinglish (romanized Hindi), mixed case, extra spaces, zero-width characters.
  Normalize with the shared TextNormalizer before matching.
- Prefer allow-listing official brand domains over weakening a rule.
- A rule must state its main false-positive risk in a doc comment.

## Tests
Table-driven: `(name, input, expectedSignalIds, expectedAbsentIds)`. Add corpus samples for regressions.
