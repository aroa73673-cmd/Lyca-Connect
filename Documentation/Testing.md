# Testing

## Unit tests (LycaConnectTests)

```sh
xcodebuild test -project LycaConnect.xcodeproj -scheme LycaConnect \
  -configuration Debug \
  -destination 'platform=iOS Simulator,name=iPhone 16' \
  CODE_SIGNING_ALLOWED=NO -only-testing:LycaConnectTests
```

Covered:

- Speed-test math (Mbps from bytes + seconds, zero guards)
- Formatters (Mbps, ms, MB/GB, CSV export)
- Keychain round-trip (save / read / delete phone number)
- UsageStore add, total, prune by retention, sum-by-day aggregation
- ProfileStore save / load / delete
- Analytics aggregation (measured bytes by day, ping average)
- Download with a mock `URLSession` (URLProtocol stub — no real network)

No unit test hits the real network.

## UI tests (LycaConnectUITests)

```sh
xcodebuild test -project LycaConnect.xcodeproj -scheme LycaConnect \
  -configuration Debug \
  -destination 'platform=iOS Simulator,name=iPhone 16' \
  CODE_SIGNING_ALLOWED=NO -only-testing:LycaConnectUITests
```

Covered: onboarding appears on launch, Skip reveals all 5 tabs, all tabs
tappable, Hotspot shows the honest "Not available on iOS" state and the
Open Settings button, Network Lab shows the empty history state, About
shows the full disclaimer text. No real speed test is run in UI tests.

## What is NOT verified

- The app has **not** been built or run on a real device by this project
  (the authoring environment has no macOS/Xcode). The first CI build on
  the Bitrise Boone-Mac runner is the first real build.
- Speed-test results against a live network have not been measured here;
  they are measured on-device at runtime.
- Simulator carrier info is empty — carrier name / radio technology only
  appear on a real device with a SIM.
