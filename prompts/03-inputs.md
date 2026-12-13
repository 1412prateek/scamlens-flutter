# 03 — Input channels (Phase 3)
Mode: Planning, then implement per channel; test on a real device and tell me what to test.

Goal: all four input types produce a `ScanInput` (feature: input).
Tasks:
1. Kotlin ShareIntakePlugin: handle ACTION_SEND / ACTION_SEND_MULTIPLE (text/plain, image/*) for cold start and while running; expose via MethodChannel (initial payload) + EventChannel (stream). Typed Dart wrapper + domain interface. Intent filters in AndroidManifest. Read image URIs safely via content resolver into app cache; delete cache after scan. Unit-test the Dart wrapper with a fake channel; document manual test steps for the Kotlin side.
2. Paste flow: clipboard read ONLY on explicit tap ("Paste"); large input cap (e.g., 5,000 chars) with message.
3. Screenshot OCR: image_picker + google_mlkit_text_recognition (Latin + Devanagari). Run OCR then post-processing off the UI isolate. Handle: no text found, very large images (downscale), cancel, errors.
4. QR scanner: mobile_scanner with permission rationale and denied/permanently-denied states; accept URL/UPI/text payloads; torch toggle; gallery QR image (if supported by the package).
5. `ScanInput` entity + `InputRepository` interfaces + use cases (ReceiveSharedContent, PickScreenshot, ScanQr, PasteText).
6. UI: bottom sheet / Home actions wired; no scanning pipeline yet — just show extracted text/URL in a temporary debug screen (remove later).
Constraints: no SMS/contacts permissions; camera permission only for QR; never open links.
Acceptance: analyze/format/tests green; manual checklist (docs/manual-test-inputs.md) you write and I run on device: share from WhatsApp, Chrome, Messages, Gallery; QR with URL and UPI; Hindi screenshot OCR.
Report: failures you could not verify; ADR 0003 (custom share intake vs plugin); interview notes; commit messages.
