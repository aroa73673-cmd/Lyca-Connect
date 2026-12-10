# Lyca Connect — Ultimate Edition

A native SwiftUI iOS app (iOS 17+, iPhone + iPad) that helps a Lyca Mobile UK
customer understand their cellular connection, run real speed tests, plan
their data use, and share their iPhone's internet with a Mac and iPad over
Personal Hotspot.

**Lyca Connect is an independent private network utility. It is not affiliated
with or endorsed by Lyca Mobile.**

## Honesty statement

This app never invents a number. iOS does not expose signal strength, hotspot
on/off state, connected hotspot clients, or total cellular usage to
third-party apps — so this app shows an honest **"Not available on iOS"**
state for all of those instead of a fabricated value. Hotspot checklists are
local reminders confirmed by you, not a live hotspot status. Speed results
come only from tests you run yourself. Usage totals come only from those
tests or from figures you type in manually. Widgets show only the last
snapshot the app recorded on this device while it was running. The app cannot
switch Personal Hotspot on or off and never claims to; it guides you through
Settings instead.

## What it does

- **Home** — connection status (NWPathMonitor), carrier name and radio
  technology (CoreTelephony), last real speed-test result, and shortcuts to
  Network Intelligence and Connection Advisor.
- **Hotspot** — guided Personal Hotspot setup with a local checklist,
  method-specific steps, security notes, Mac/iPad tethering guides,
  troubleshooting, and an "Open Settings" button (public API only).
- **Analytics** — Swift Charts of app-measured test traffic and
  manually-entered usage, labelled by source, with CSV export and an alert
  threshold.
- **Lab** — approved-size download/upload tests against Cloudflare (or an
  OVH download-only proof), TCP-connect latency, DNS and HTTPS checks, data
  estimates, local history with charts and CSV export.
- **More** — a smart tools hub: Network Intelligence (connectivity history,
  diagnostics, radio info), Connection Advisor (evidence-based suggestions),
  Plan Assistant (plan dates, cycle accounting, billing reminders),
  Multi-Device Setup, Automation & Shortcuts (App Intents and deep links),
  Security Center, SIM profile, Settings, About and Help.
- **Widgets** — Home Screen "Connectivity Snapshot" and "Last Speed Test"
  widgets fed only by the app's last on-device snapshot (local only).
- **Localization** — English and Sorani Kurdish (`ckb`), with an in-app
  language choice; right-to-left layout is supported.

## Build

Requires Xcode 26+ on a Mac. The CI build is unsigned
(`CODE_SIGNING_ALLOWED=NO`) and the project is preconfigured for automatic
signing with your own Apple Account: open `LycaConnect.xcodeproj`, select
your Team, and run. No App Group or other special capability is required.
Full steps: `SIGNING_GUIDE.md`.

```sh
xcodebuild -project LycaConnect.xcodeproj -scheme LycaConnect \
  -configuration Release -destination 'generic/platform=iOS' \
  CODE_SIGNING_ALLOWED=NO build
```

See `Documentation/Installation.md` and `Documentation/Testing.md`.

## Privacy

No trackers, no analytics SDKs, no third-party dependencies, no accounts.
No data leaves the device except the speed-test and diagnostic endpoints
you explicitly trigger (speed.cloudflare.com, www.cloudflare.com, 1.1.1.1,
proof.ovh.net). Widget snapshots stay in the local app group container. See
`Documentation/Privacy.md`.

## Repo layout

- `LycaConnect/` — app source (SwiftUI + MVVM, Swift 6)
- `LycaWidgets/` — WidgetKit extension (Connectivity Snapshot, Last Speed Test)
- `LycaConnectTests/` — XCTest unit tests
- `LycaConnectUITests/` — XCUITest smoke tests
- `Documentation/` — architecture, privacy, installation, testing, limitations,
  feature verification
- `.github/workflows/build.yml` — CI: builds, unit tests, UI tests, unsigned IPA
