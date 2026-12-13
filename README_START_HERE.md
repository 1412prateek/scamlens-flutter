# ScamLens kit for Google Antigravity — START HERE

## What this is
A drop-in project kit: agent rules, workflows, skills, product/engineering specs, SQL, CI, and 11 phase prompts.
It is designed so the agent plans first, builds in small tested slices, and never violates the privacy/security rules.

## Setup (30 minutes)
1. Create an empty folder `scamlens` and copy this kit's contents into it (including hidden `.agents/`, `.github/`, `.gitignore`).
2. `git init`, first commit "chore: add agent kit and specs". Create the GitHub repo and push.
3. Open the folder in Antigravity as the workspace.
4. Folder naming: recent guides say Antigravity reads `.agents/` (older ones used `.agent/`). If your build does not
   show the rules/workflows, rename `.agents` to `.agent` (or put copies in both). AGENTS.md at the root is also read; GEMINI.md
   just points to it.
5. Complete Phase 0 in docs/human-tasks.md (accounts, projects, keys). Keys go ONLY in Supabase secrets / git-ignored files.
6. Fill placeholders: <APP_ID> in prompts, product name/seed color, support email.

## How to run the build with the agent
1. Use Planning mode for every phase; review the plan artifact; say "approved" or request changes.
2. Paste prompts in order from /prompts (00 → 10). One phase at a time. Do not paste two phases together.
3. After each phase: run the checks yourself (`flutter analyze`, `flutter test`), run the app on a real phone, read the diff,
   then commit (the agent suggests the message). Tag: `git tag phase-N`.
4. Use /new-feature, /add-risk-rule, /release-check, /explain-module workflows when relevant.
5. Run the "Code review" helper prompt before merging each phase (preferably with a different model than the one that wrote the code).
6. Run /explain-module on each module so you can explain it in interviews. If you cannot explain it, simplify it.

## Rules of thumb
- Agent output is a draft. You are the engineer: read every diff, run everything, understand everything.
- Never paste real keys into the chat. If you did, rotate them.
- If the agent claims something works, ask for the actual command output.
- Keep phases small. If a phase drifts or the context gets long, start a new conversation and use the "Start of every session" prompt.
- Antigravity model/quotas change over time; if you hit limits, switch models or wait, and keep prompts scoped.

## Order of files to read yourself first
AGENTS.md → docs/product-brief.md → docs/architecture.md → docs/risk-engine-spec.md → docs/roadmap.md

## Start the closed-test clock early
Personal Play accounts need 12+ testers opted in continuously for 14 days before production access. Start recruiting at Phase 5
and upload your first internal/closed build by week 8–9 (docs/roadmap.md, Phase 7).
