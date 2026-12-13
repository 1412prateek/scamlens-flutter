# Human tasks (the agent cannot and must not fake these)

## Accounts & projects (Phase 0)
- [ ] Create GitHub repo `scamlens-flutter` (public after secrets audit). Enable Dependabot, branch protection on main, require CI.
- [ ] Choose the final applicationId (e.g., `dev.<yourname>.scamlens`). It CANNOT change after publishing.
- [ ] Create Supabase project (free). Save project URL + anon key (public) + service_role key (SECRET).
- [ ] Enable Anonymous sign-ins in Supabase Auth settings.
- [ ] Create Firebase project; add Android apps for dev and prod package names; download `google-services.json` (git-ignored); add SHA-1/SHA-256.
- [ ] Get Gemini API key from Google AI Studio. Store ONLY as Supabase secret: `supabase secrets set GEMINI_API_KEY=...`
- [ ] Register free abuse.ch Auth-Key (URLhaus). Optionally Google Safe Browsing key (non-commercial use) and VirusTotal key.
- [ ] Install: Flutter stable, Android Studio SDK, Supabase CLI, Docker (for local Supabase), Node/Deno as needed, Firebase CLI.
- [ ] Google Play Console developer account (one-time fee). Note your account creation date — new personal accounts need the closed-test rule.

## Data you must verify yourself
- [ ] Official domains for every brand in `brands.json` (from official sites/app listings). Never trust the agent's memory.
- [ ] Current helpline/report details (cybercrime.gov.in, 1930) before shipping copy.
- [ ] Hindi copy reviewed by a native speaker (friend/family). AI-translated text must be reviewed.
- [ ] Current Gemini free-tier model name and limits in AI Studio; check data-use terms and region restrictions. Distribute only to India in Play Console unless reviewed.

## Release (Phase 7–9)
- [ ] Recruit 15–20 testers (Google accounts) for the closed test; keep >=12 opted in for 14 continuous days.
- [ ] Create upload keystore; back it up offline; add to GitHub Secrets (base64) — never commit.
- [ ] Privacy policy hosted at a public URL (GitHub Pages). Complete Data safety + content rating + target audience forms.
- [ ] Screenshots, feature graphic, short/long description in en + hi.
- [ ] Respond to testers; log feedback as GitHub issues.

## Secrets handling
Local secrets: `supabase/.env` and `--dart-define` values in a git-ignored `env.json`. Rotate any key that was ever pasted into chat, a screenshot, or committed.
