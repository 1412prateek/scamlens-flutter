# Helper prompts (copy as needed)

## Start of every session
Read AGENTS.md. Check `git status` and docs/roadmap.md. Tell me which phase we are in, what is done, what is next. Do not start work until I confirm.

## Debugging
Bug: <what happened>. Expected: <…>. Steps: <…>. Logs: <paste, redact secrets>.
Reproduce first with a failing test. Explain the root cause in <=5 lines before changing code. Fix minimally. Show the test passing.

## Code review (run before every merge)
Review the current diff like a strict senior reviewer. Check: AGENTS.md rules, layering violations, security/privacy rules, missing tests, a11y, hard-coded strings/colors, naming, dead code, over-engineering. Output a prioritized list (blocker / should-fix / nit) with file:line. Do not change code.

## Teach me
Explain <module/concept> as if preparing me for a Flutter interview. Use this codebase's real code. End with 5 questions and model answers. Then ask me 3 questions to test my understanding.

## Simplify
Find the most over-engineered part of <area>. Propose a simpler design that keeps tests green and explain the trade-off. Wait for approval.

## Dependency check
Before adding <package>: show pub.dev maintenance status (last release, issues, likes), license, Android support, alternatives, and why it is needed. Wait for approval.

## When the agent drifts
Stop. Re-read AGENTS.md "Non-negotiable" sections. List which rule you violated or were about to violate, revert the unrelated changes, and continue the original task only.
