# 07 — Localization & content quality
1. Audit ARB files: every user-facing string present in en + hi; no hard-coded strings (grep + test that fails on hardcoded Text('...') in lib/ presentation).
2. Hindi: natural, simple, non-formal Hindi; avoid literal translation. Mark every Hindi string with a `@@x-reviewed: false` metadata comment; I will get them reviewed by a native speaker and flip them.
3. Add pluralization/ICU messages where needed; date/number formats via intl.
4. Language switching at runtime and persisted; system-default option.
5. Structure for future languages (Bengali, Tamil, Telugu, Marathi, Gujarati, Kannada, Malayalam, Punjabi): document steps in docs/adding-a-language.md and ensure OCR script options and keyword data files can be extended per language without touching rule code.
6. Test: goldens in hi for Result + Home; text-expansion test (long Hindi strings do not overflow).
