# 06 — Material 3 UI/UX polish (Phase 6)
Mode: Planning with screenshots as artifacts (use the browser/emulator tooling if available; otherwise golden tests).
Read docs/product-brief.md "UX principles" + .agents/rules/ui-material3.md.

Build, using only theme tokens + ARB strings:
1. Onboarding (3 pages): what it does, privacy promise (no SMS access, redaction, local history), AI-explanation consent toggle (explain exactly what is sent; default ON only after explicit action; fully optional).
2. Home: large "Paste or share" card, quick actions (Screenshot, QR), recent scans (max 5), rotating scam tip, offline indicator.
3. Scanning screen with 3 progress steps and cancel.
4. Result screen — 5 verdict variants: header (icon + label + band), single top instruction, reasons as expandable signal cards (plain-language), "Details" (domain age, sources checked, redirect hops, engine version), actions: Share warning (plain text via share_plus), Copy, Report (opens help links via url_launcher after confirm), Scan another. Always show limitations line for lowSignals.
5. History: list with verdict chips, search, filter, swipe-to-delete with undo, empty state, "Delete all".
6. Settings: language (en/hi, system default), AI explanations toggle + "Preview what is sent", clear data, privacy policy, About & limitations, open-source licenses, app version.
7. Motion: subtle M3 transitions; respect reduced-motion.
8. Accessibility: TalkBack labels, 48dp targets, contrast AA, 200% font scale no overflow, color never sole signal.
9. Tests: widget tests per screen state; goldens for Result in 5 verdicts x light/dark x en/hi x font 1.0/2.0.
Constraints: no new dependencies without approval; no hard-coded strings/colors.
Acceptance: all states reachable via fakes; goldens committed; manual a11y checklist docs/manual-test-a11y.md; screen recording script (list of steps) for README demo video.
Report: screenshots of each screen, ADR 0006 (verdict color system), commit messages.
