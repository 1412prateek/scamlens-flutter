# ADR 0003: Custom Kotlin `ShareIntakePlugin` vs. Third-Party Share Plugin

## Context
ScamLens needs to receive `ACTION_SEND` (`text/plain`, `image/*`) and `ACTION_SEND_MULTIPLE` (`image/*`) from Android's share sheet for both cold-start and already-running app states, while copying `content://` image URIs safely into app cache without requesting broad storage permissions.

## Decision
Implement a small, self-contained Kotlin `ShareIntakePlugin` in `android/app/src/main/kotlin/com/rcc/scamlens/ShareIntakePlugin.kt` using `MethodChannel` (`scamlens/share_methods`) and `EventChannel` (`scamlens/share`), rather than adding a third-party share-intent plugin (such as `receive_sharing_intent`).

## Consequences
- **Pros:**
  - Zero risk of unmaintained third-party Android Gradle/AGP incompatibilities (especially on AGP 9+ / Android 16).
  - Full control over `content://` stream copying into `cacheDir/share_intake` and immediate cache cleanup after OCR.
  - Demonstrates native Kotlin + Platform Channel skills in portfolio interviews.
- **Cons:**
  - Android-only (matches ScamLens's Android-first scope); iOS would require a separate Swift implementation if ever added.
  - Requires manual on-device testing across WhatsApp, Chrome, Messages, and Gallery.

