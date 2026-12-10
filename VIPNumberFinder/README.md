# VIP Number Finder

A standalone iPhone app that finds UK VIP and gold mobile numbers by searching **live public inventories** from legitimate UK providers. It is an independent research and discovery tool: no invented numbers, no static sample inventory, and no payments inside the app.

Built additively alongside the Lyca Connect project; it shares no code or configuration with it.

## What the app does

- Searches NumbersMarket, GoldNumbers4You and 1pMobile's official Gold Numbers page at search time.
- Shows only fields the provider publishes: number (or product title), price, network, availability flag, listing URL.
- Filters by availability, maximum price, advertised eSIM support and source; sorts by price or fetch time.
- Offer details: price, provider, network, eSIM claim, voice/SMS expectation, fetch timestamp, live source link, copy/share, save.
- Saved numbers and recent searches persist locally (UserDefaults); no account, no upload.
- Guides for safe buying, PAC porting to Lyca, eSIM activation, SMS/voice verification, and source methodology.
- Evidence screen with the provider register, official-link reachability checks and explicit "not claimed" limits.

## Requirements

- Xcode 16 or newer (CI uses the newest installed Xcode on `macos-15-intel`).
- iOS 17.0+ iPhone (arm64). The app is iPhone-only, portrait-only.
- No entitlements, no App Groups, no third-party SDKs, no package dependencies.

## Run

```bash
open VIPNumberFinder/VIPNumberFinder.xcodeproj
```

Select the **VIPNumberFinder** scheme and an iPhone simulator or a connected iPhone. For device installs, choose your team under **Signing & Capabilities** (automatic signing is already configured). See `SIGNING_GUIDE.md`.

## Test

```bash
cd VIPNumberFinder
xcodebuild test -project VIPNumberFinder.xcodeproj -scheme VIPNumberFinder \
  -destination 'platform=iOS Simulator,name=iPhone 16 Pro' \
  CODE_SIGN_IDENTITY="-" CODE_SIGNING_ALLOWED=YES CODE_SIGNING_REQUIRED=NO
```

The GitHub Actions workflow `.github/workflows/vip-finder.yml` runs build, unit tests, UI tests, asserts signing-safe configuration, builds an unsigned device `.app`, packages an unsigned IPA and uploads it as an artifact.

## Project layout

```
VIPNumberFinder/
  App/            App entry point and tabs
  Core/           Models, number utilities, networking, live sources, search service, persistence
  DesignSystem/   Theme and reusable components
  Features/       Search, Details, Saved, Guides, Evidence, Settings
  Resources/      Asset catalog (app icon, launch logo, colors)
  Info.plist
  VIPNumberFinderTests/
  VIPNumberFinderUITests/
```

Live sources are isolated behind the `NumberSource` protocol (`Core/Sources/`). All network traffic is HTTPS with a 20-second request timeout. Prices and availability remain the provider's responsibility and are confirmed on the provider's checkout page.

## Honesty boundaries

- The app does not test SMS, voice or portability, does not install eSIMs, does not transfer numbers and does not guarantee stock, price or delivery.
- If a source is blocked (HTTP 403/429) or fails, the app shows the error and shows no results for that source; it never substitutes cached, sample or invented data.
- Automated link checks can be blocked by bot protection; that is reported as blocked, not as a provider outage.

See `RESEARCH-SOURCES.md` for the source register and verification notes.
