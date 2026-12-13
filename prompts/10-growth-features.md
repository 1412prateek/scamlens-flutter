# 10 — Post-launch growth features (pick ONE at a time)
A. Shareable result card: render a clean image (RepaintBoundary) with verdict, 1-line reason, app name; share via share_plus. No scanned content or domains in the image unless user opts in.
B. Scam-of-the-week: FCM topic "weekly_tip" + in-app tip archive (static JSON bundled/remote config), localized.
C. On-device classifier: train/export a small TFLite text classifier (provide a Python notebook under tools/ with dataset provenance + license notes, no private data), run via tflite_flutter in an isolate, ADD as a low-weight signal X02 only (never overrides rules); evaluate vs corpus; document metrics honestly.
D. More languages (see docs/adding-a-language.md).
E. Publish `scam_risk_engine` to pub.dev (README, example, CHANGELOG, tests, license, score check).
F. Community reports (v1.2): moderated, rate-limited, hashed indicators only; separate threat-model addendum BEFORE coding.
For each: plan artifact -> implement -> tests -> docs -> interview notes.
