# Meta Ray-Ban Playground

A SwiftUI-based demo app for integrating with Meta Ray-Ban smart glasses using the [Meta Wearables Device Access Toolkit (MWDAT)](https://github.com/facebook/meta-wearables-dat-ios) SDK.

## Overview

This app demonstrates how to connect, register, and interact with Meta Ray-Ban smart glasses on iOS using Meta's official MWDAT SDK:

- Register and connect Ray-Ban Meta glasses via the Meta AI app OAuth handoff
- View connected devices and firmware compatibility
- Disconnect/forget glasses
- **Debug mode**: Simulate mock devices with the `MockDeviceKit` overlay (pair/unpair, toggle power/don/doff/fold, capacitive touch events, camera feed)

## Requirements

- **Xcode 26.4+**
- **iOS 26.4+**, macOS 26.3+, visionOS 26.4+
- **Swift 5.0**
- A Meta developer account with an app configured in the [Meta Developer Portal](https://developers.facebook.com/)

## Dependencies

The app uses Swift Package Manager (integrated via Xcode):

| Package | Version | Usage |
|---|---|---|
| [meta-wearables-dat-ios](https://github.com/facebook/meta-wearables-dat-ios) | 0.7.0 | `MWDATCore`, `MWDATCamera`, `MWDATMockDevice` |

## Setup

1. **Clone the repo:**
   ```bash
   git clone https://github.com/stussysenik/meta-rayban-playground.git
   cd meta-rayban-playground
   ```

2. **Configure Meta app credentials** in Xcode build settings:
   - `META_APP_ID` — Your Meta app ID from the developer portal
   - `CLIENT_TOKEN` — Your client token (`AR|<app_id>|<token>`)
   - `DEVELOPMENT_TEAM` — Your Apple Developer Team ID

3. **Open the project** in Xcode:
   ```bash
   open meta-rayban-playground.xcodeproj
   ```

4. **Build and run** on a simulator or device (iOS 26.4+).

## Architecture

```
meta-rayban-playground/
├── meta_rayban_playgroundApp.swift   # @main entry point, SDK configuration
├── MainAppView.swift                  # Root view routing (home vs connected)
├── HomeScreenView.swift               # Landing screen with "Connect My Glasses"
├── RegistrationView.swift             # Deep-link handoff from Meta AI app
├── WearablesViewModel.swift           # Central @Observable: registration, devices
├── DebugMenuView.swift                # DEBUG: floating debug overlay toggle
├── DebugMenuViewModel.swift           # DEBUG: debug menu state
├── Info.plist                         # App manifest & MWDAT config
├── meta-rayban-playground.entitlements
├── Views/
│   ├── Components/                    # Reusable UI (CardView, MediaPickerView)
│   └── MockDeviceKit/                 # DEBUG: mock device simulation UI
└── ViewModels/
    └── MockDeviceKit/                 # DEBUG: mock device view models
```

### Key Flow

1. **`WearablesViewModel`** streams device and registration state from `Wearables.shared`
2. **`MainAppView`** switches between `HomeScreenView` (unregistered) and Connected state (registered)
3. **`RegistrationView`** handles the `meta-rayban-playground://` URL scheme for OAuth completion
4. **Debug overlay** (DEBUG builds only): tap the floating ladybug to open `MockDeviceKit` for simulating mock glasses

## Testing

```bash
# Run unit tests
xcodebuild test \
  -project meta-rayban-playground.xcodeproj \
  -scheme meta-rayban-playground \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro Max' \
  -only-testing:meta-rayban-playgroundTests

# Run UI tests
xcodebuild test \
  -project meta-rayban-playground.xcodeproj \
  -scheme meta-rayban-playground \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro Max' \
  -only-testing:meta-rayban-playgroundUITests
```

## License

This project is for educational/demo purposes. See the [MWDAT SDK](https://github.com/facebook/meta-wearables-dat-ios) for its license terms.
