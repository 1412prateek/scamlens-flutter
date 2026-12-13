---
description: Add or tune one risk-engine rule with tests and corpus samples (usage: /add-risk-rule <rule id or idea>)
---
1. Read docs/risk-engine-spec.md. Check the rule does not duplicate an existing signal ID.
2. Define: ID, category, weight, evidence string, localized explanation key, false-positive risks.
3. Write failing tests first: >=2 positive and >=2 negative cases, including a Hindi/Hinglish case if text-based.
4. Implement the rule in packages/scam_risk_engine (pure Dart). Keep it deterministic and fast (<5 ms typical).
5. Add the explanation key to the en and hi ARB files and to the offline fallback templates.
6. Add 2 corpus samples (one malicious, one benign lookalike) and run the whole corpus; report any verdict changes.
7. Update docs/risk-engine-spec.md rule table. Run `cd packages/scam_risk_engine && dart test`.
