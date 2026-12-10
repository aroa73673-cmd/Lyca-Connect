# Signing guide — VIP Number Finder

This project is delivered **unsigned** so it can be signed with your own Apple developer account. No development team, provisioning profile or signing certificate is stored in the repository.

## Delivered artifact

- Xcode project: `VIPNumberFinder.xcodeproj`
- Scheme: `VIPNumberFinder`
- Bundle identifier: `com.aroa73673.vipnumberfinder`
- Unsigned IPA: produced by CI as `VIPNumberFinder-unsigned.ipa`
- Device family: iPhone and iPad (`1,2`)
- Swift language mode: 6.0
- Deployment target: iOS 17.0

## Sign with Xcode

1. Open `VIPNumberFinder/VIPNumberFinder.xcodeproj`.
2. Select the **VIPNumberFinder** target, then **Signing & Capabilities**.
3. Enable **Automatically manage signing**.
4. Choose your Apple ID team.
5. If the bundle identifier is already registered, replace `com.aroa73673.vipnumberfinder` with a unique identifier of your own. The test targets use related identifiers and must be updated consistently.
6. Connect an iPhone or iPad running iOS 17 or later and run.

The repository settings intentionally contain:

- `CODE_SIGN_STYLE = Automatic`
- no `DEVELOPMENT_TEAM`
- no `CODE_SIGN_IDENTITY`
- no `PROVISIONING_PROFILE`
- no entitlements file

CI asserts these properties before building.

## Sign with a provisioning profile manually

If you prefer manual signing:

1. Create an App ID matching your bundle identifier.
2. Create an iOS development or distribution provisioning profile.
3. Set the signing certificate and profile in Xcode or `xcodebuild`.
4. Build for the device and export an IPA or upload to App Store Connect.

Do not commit certificates, provisioning profiles or private keys.

## Build and test locally

```bash
cd VIPNumberFinder
python3 tools/generate_xcodeproj.py
xcodebuild -project VIPNumberFinder.xcodeproj -scheme VIPNumberFinder \
  -destination 'generic/platform=iOS Simulator' CODE_SIGNING_ALLOWED=NO build
```

Unit tests:

```bash
xcodebuild test -project VIPNumberFinder.xcodeproj -scheme VIPNumberFinder \
  -destination 'platform=iOS Simulator,name=iPhone 15 Pro Max' \
  CODE_SIGNING_ALLOWED=NO -only-testing:VIPNumberFinderTests
```

UI tests:

```bash
xcodebuild test -project VIPNumberFinder.xcodeproj -scheme VIPNumberFinder \
  -destination 'platform=iOS Simulator,name=iPhone 15 Pro Max' \
  CODE_SIGNING_ALLOWED=NO -only-testing:VIPNumberFinderUITests
```

## iPad layout

`Info.plist` declares portrait, both landscape orientations and iPad upside-down support. Result and guide grids use adaptive columns, so the same binary responds to iPhone and iPad widths. No full-screen requirement is set.

## Companion app

The app declares `lycaconnect` in `LSApplicationQueriesSchemes` and opens the Lyca Connect URL scheme. Nothing in this project signs, modifies or redistributes Lyca Connect.
