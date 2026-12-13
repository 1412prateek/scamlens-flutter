# Rule: Security & privacy (applies to every change)
- Never write secrets into code, docs, tests, logs or commit messages. Use --dart-define / runtime config for public values
  (Supabase URL + anon key are public by design; the service-role key is NEVER in the app or repo).
- Run the redaction pipeline before ANY network call carrying user content. Add/extend tests when adding patterns.
- Never open, fetch or preview a suspicious URL on-device. No WebView for scanned links.
- Logs must not contain message text, URLs with query strings, phone numbers or ids. Log signal IDs and counts only.
- Crashlytics/Analytics: no PII, no message content. Analytics events limited to docs/threat-model.md "allowed telemetry".
- Edge Functions: validate input size/shape, enforce per-user and per-IP rate limits, return generic errors.
- RLS is ON for every table. Default deny. Document each policy in docs/database-schema.md.
- Local DB encrypted; key in flutter_secure_storage. Provide "Delete all my data" in Settings.
