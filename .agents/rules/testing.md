# Rule: Testing
- Write tests WITH the feature, not after. No new rule/usecase without tests.
- Risk engine: table-driven tests; each rule has >=2 positive and >=2 negative cases; add corpus samples for regressions.
- Use mocktail; no real network in unit tests. Use fakes for repositories in viewmodel tests.
- Golden tests for ResultScreen in all 5 verdicts, light/dark, font scale 1.0 and 2.0, en and hi.
- Run analyze + format + tests before declaring done; paste the summary of results.
- Fix flaky tests immediately; never delete a failing test to get green.
