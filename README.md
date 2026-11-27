# meta-rayban-playground

A SwiftUI harness for Meta Ray-Ban glasses, with a mock pair for development.

**Reviewed 2026-11-27** · 2026-05-15 → 2026-08-20 · 2 commits

- **What it is** — Xcode demo app on Meta's Wearables Device Access Toolkit 0.7.0
- **Focus** — Learning register, connect and forget without hardware in the loop
- **Learning outcome** — Pair glasses through the Meta AI OAuth handoff, inspect devices, drive mock touch and camera events
- **Innovation** — MockDeviceKit simulates power, don/doff, fold, capacitive touch and a camera feed behind a debug overlay
- **Build** — 97 days, 2 commits

## Screenshots / evidence

No captured visual surface — demo needs Xcode 26.4 and Meta developer credentials

## Run

```bash
open meta-rayban-playground.xcodeproj
xcodebuild test \
  -project meta-rayban-playground.xcodeproj \
  -scheme meta-rayban-playground \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro Max' \
  -only-testing:meta-rayban-playgroundTests
```

## Details

Set `META_APP_ID`, `CLIENT_TOKEN` and `DEVELOPMENT_TEAM` in build settings before launch; a custom URL scheme closes the OAuth handoff.
