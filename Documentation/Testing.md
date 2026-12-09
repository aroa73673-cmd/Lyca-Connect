# Testing

CI (`.github/workflows/build.yml`) runs on every push to `main` and on
manual dispatch: a simulator Release build, unit tests, UI tests, then an
unsigned device build zipped as `LycaConnect-unsigned.ipa`.

## Unit tests (LycaConnectTests)

```sh
xcodebuild test -project LycaConnect.xcodeproj -scheme LycaConnect \
  -configuration Debug \
  -destination 'platform=iOS Simulator,name=iPhone 16' \
  CODE_SIGN_IDENTITY="-" CODE_SIGNING_REQUIRED=NO \
  -only-testing:LycaConnectTests
```

Covered:

- Speed-test math (Mbps from bytes + seconds, zero guards)
- Speed-test size and endpoint configuration (download/upload bytes, OVH
  download-only rules, estimates)
- Formatters (Mbps, ms, MB/GB, CSV export)
- Latency jitter calculation
- Keychain round-trip (phone number / opt-in secret save / read / delete)
- UsageStore add, total, prune by retention, sum-by-day aggregation
- ProfileStore and PlanStore save / load / delete, billing-cycle math
  (cycle containing a date, next cycle start, cycle label)
- NetworkHistoryStore recording, pruning and hourly uptime aggregation
- AdvisorEngine recommendation for offline / high-latency / healthy evidence
- Encrypted export round-trip (AES-GCM) and wrong-passphrase handling
- Widget snapshot encode/decode defaults
- Localization key fallback behaviour
- Download with a mock `URLSession` (URLProtocol stub — no real network)

No unit test hits the real network.

## UI tests (LycaConnectUITests)

```sh
xcodebuild test -project LycaConnect.xcodeproj -scheme LycaConnect \
  -configuration Debug \
  -destination 'platform=iOS Simulator,name=iPhone 16' \
  CODE_SIGN_IDENTITY="-" CODE_SIGNING_REQUIRED=NO \
  -parallel-testing-enabled NO \
  -only-testing:LycaConnectUITests
```

Covered:

- Onboarding appears on first launch and Skip reveals the app
- All 5 tabs are present and tappable
- Hotspot shows the honest "Not available on iOS" state and Open Settings
- Network Lab shows the exact empty-history state
- About shows the full independent-utility disclaimer
- More → Smart tools opens the Tools hub ("Understand your network")
- Reset launch argument clears persisted onboarding state between runs

No real speed test is run in UI tests. UI tests run on the primary simulator
with parallel testing disabled because Intel CI runners can wedge simulator
clones during Metal initialisation.

## What is NOT verified

- UI tests run on the simulator only; they do not verify a real cellular
  network, a real SIM, real hotspot clients, or widget placement on a Home
  Screen.
- Widget snapshot sharing requires the app group to be present in the signing
  profile; CI builds the extension but does not install widgets.
- Speed-test results against a live network are measured on-device at runtime.
- Simulator carrier info is empty — carrier name / radio technology only
  appear on a real device with a SIM.
