# 百字百词 • Chinese Word Match (iOS)

Native SwiftUI iOS & iPadOS release of the 100-word Chinese matching game with **0 initial state** (all 100 words start unmastered: `0 Known / 100 Practice`) and native Apple Mandarin (`zh-CN`) speech recognition (`SFSpeechRecognizer`) + speech synthesis (`AVSpeechSynthesizer`).

## App Configuration
- **Display Name**: `百字百词`
- **Bundle ID**: `com.chinesewordmatch.app`
- **Team ID**: `WS68RSR2MA`
- **Deployment Target**: iOS 17.0 (iPhone & iPad)
- **Privacy**: 100% local `UserDefaults` storage, zero tracking, zero analytics SDKs.

## One-Time TestFlight Setup

1. **Create the App Store Connect App**
   - In Apple Developer → **Identifiers**, register App ID `com.chinesewordmatch.app` (or let Xcode automatic signing register it).
   - In App Store Connect → **Apps** → **+ New App**, create an iOS app for bundle ID `com.chinesewordmatch.app` on team `WS68RSR2MA`.

2. **Add GitHub Actions Secrets** (same App Store Connect API key used in `swift-extract` and `financial-picture-mobile`):
   - `APP_STORE_CONNECT_ISSUER_ID`
   - `APP_STORE_CONNECT_KEY_ID`
   - `APP_STORE_CONNECT_PRIVATE_KEY` (contents of `AuthKey_<KEY_ID>.p8`, raw PEM or base64)
   - *(Optional)* `APPLE_TEAM_ID` (defaults to `WS68RSR2MA`)

3. **Upload to TestFlight**
   - Go to **Actions → iOS TestFlight → Run workflow**, or push a tag matching `ios-v*` (e.g. `git tag ios-v1.0.0 && git push origin ios-v1.0.0`).
