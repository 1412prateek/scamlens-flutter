---
description: Pre-release quality gate for a Play Store build (usage: /release-check)
---
1. Run analyze, format check, full tests with coverage. Report coverage for the engine and for the app.
2. Search the repo for secrets (keys, tokens, JWTs, service_role, .jks). Report findings; never print secret values.
3. Verify AndroidManifest permissions are only: INTERNET, CAMERA (QR), and nothing SMS/contacts/call related.
4. Build a release AAB with obfuscation: `flutter build appbundle --release --obfuscate --split-debug-info=build/symbols`.
5. Check: app label, applicationId, versionName/versionCode, adaptive icon, targetSdk meets current Play requirement.
6. Walk docs/play-store-checklist.md and mark each item done / blocked / needs human.
7. Produce a release-notes draft (en + hi) from the git log since the last tag.
