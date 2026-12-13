# Manual Device Test Checklist — Phase 3 (Input Channels)

Run these checks on your physical Android device (`ScamLens Dev`, `com.rcc.scamlens.dev`).

## 1. Android Share Sheet (`ACTION_SEND` / `ACTION_SEND_MULTIPLE`)
- [ ] **WhatsApp (cold start):** Force-stop ScamLens Dev → share a suspicious text message from WhatsApp → select **ScamLens Dev** → verify `InputDebugScreen` opens with `type: text`, `source: share_sheet`, and the exact message text.
- [ ] **Chrome (warm start):** Leave ScamLens Dev in background → share a webpage URL from Chrome → select **ScamLens Dev** → verify `InputDebugScreen` opens with `type: url` and the URL.
- [ ] **Messages (SMS):** Share an SMS message from Google Messages → select **ScamLens Dev** → verify text is received without requesting SMS permissions.
- [ ] **Gallery (image share):** Share a screenshot from Google Photos / Gallery → select **ScamLens Dev** → verify ML Kit OCR extracts text (`type: image`, `source: share_sheet`) and temporary cache image is deleted.

## 2. Clipboard Paste
- [ ] Copy a short URL or message → tap **Paste message or link** → verify `InputDebugScreen` shows `source: paste`.
- [ ] Clear clipboard or copy whitespace → tap **Paste message or link** → verify localized empty-clipboard SnackBar appears.
- [ ] Copy > 5,000 characters → tap **Paste message or link** → verify `InputDebugScreen` shows the 5,000-char truncation notice.

## 3. Screenshot OCR (Gallery)
- [ ] Tap **Scan screenshot** → pick a screenshot containing **English + Devanagari Hindi** text → verify both scripts are extracted cleanly.
- [ ] Pick a blank/photo-only image with no text → verify localized `"No readable text found in this image."` SnackBar appears.
- [ ] Press Back / cancel picker → verify app returns cleanly to idle state.

## 4. Live & Gallery QR Scanner
- [ ] Tap **Scan QR code** → verify camera rationale banner is visible.
- [ ] Deny camera permission → verify permission-denied fallback UI appears with **Pick QR from gallery** button.
- [ ] Grant camera permission → scan a **URL QR** (`https://...`) and a **UPI QR** (`upi://pay?...`) → verify `type: qr`, `source: qr_camera`, and payload is displayed without ever opening the link.
- [ ] Test torch toggle and **Pick QR from gallery** with a saved QR screenshot.

