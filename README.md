# Lyca Connect — Ultimate Edition

A native SwiftUI iOS app (iOS 17+, iPhone + iPad) that helps a Lyca Mobile UK
customer understand their cellular connection, run real speed tests, and share
their iPhone's internet with a Mac and iPad over Personal Hotspot.

**Lyca Connect is an independent private network utility. It is not affiliated
with or endorsed by Lyca Mobile.**

## Honesty statement

This app never invents a number. iOS does not expose signal strength, hotspot
on/off state, connected hotspot clients, or total cellular usage to
third-party apps — so this app shows an honest **"Not available on iOS"**
state for all of those instead of a fabricated value. Speed results come only
from tests you run yourself. Usage totals come only from those tests or from
figures you type in manually. The app cannot switch Personal Hotspot on or
off and never claims to; it guides you through Settings instead.

## What it does

- **Home** — connection status (NWPathMonitor), carrier name and radio
  technology (CoreTelephony), last real speed-test result.
- **Hotspot** — step-by-step Personal Hotspot setup, "Open Settings" button
  (public API only), Mac/iPad connection guides, troubleshooting.
- **Analytics** — Swift Charts of app-measured test traffic and
  manually-entered usage, labelled by source, with CSV export and an alert
  threshold.
- **Lab** — real download (25 MB), upload (10 MB), TCP-connect latency,
  DNS and HTTPS checks, with local history, share and delete.
- **More** — SIM profile (Keychain phone number), Security Center, Settings
  (Dark/Light/System, notifications, data retention), About, Help.

## Build

Requires Xcode 26+ on a Mac. The CI build is unsigned
(`CODE_SIGNING_ALLOWED=NO`); the IPA is signed by the user in ESign/Klyra
with their own certificate.

```sh
xcodebuild -project LycaConnect.xcodeproj -scheme LycaConnect \
  -configuration Release -destination 'generic/platform=iOS' \
  CODE_SIGNING_ALLOWED=NO build
```

See `Documentation/Installation.md` and `Documentation/Testing.md`.

## Privacy

No trackers, no analytics SDKs, no third-party dependencies, no accounts.
No data leaves the device except the speed-test endpoints
(speed.cloudflare.com, www.cloudflare.com, 1.1.1.1). See
`Documentation/Privacy.md`.

## Repo layout

- `LycaConnect/` — app source (SwiftUI + MVVM, Swift 6)
- `LycaConnectTests/` — XCTest unit tests
- `LycaConnectUITests/` — XCUITest smoke tests
- `Documentation/` — architecture, privacy, installation, testing, limitations
- `.github/workflows/build.yml` — CI on the Bitrise Boone-Mac runner
