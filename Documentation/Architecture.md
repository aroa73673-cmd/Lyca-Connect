# Architecture

## Stack

- SwiftUI + MVVM, Swift 6 (`SWIFT_VERSION 6.0`), strict concurrency.
- iOS 17.0 deployment target, universal (iPhone + iPad).
- No third-party dependencies. No storyboards. No entitlements.

## Layout

```
LycaConnect/
  App/            Entry point (LycaConnectApp), AppConfiguration, AppState
  Core/
    Networking/   ReachabilityMonitor (NWPathMonitor), SpeedTestService
                  (URLSession), PingService (NWConnection TCP connect),
                  DNSCheckService (NWConnection + URLSession)
    Security/     KeychainHelper (phone number only)
    Persistence/  UsageStore, TestHistoryStore, ProfileStore
                  (JSON in Application Support)
    Diagnostics/  CarrierInfoProvider (CoreTelephony)
    Utilities/    Formatters
  DesignSystem/   Colors, Typography, Components (LCButton, LCCard,
                  LCStatTile, LCGaugeView, LCSectionHeader, LCUnavailableView)
  Features/       Dashboard, SIMProfile, Hotspot, NetworkLab, Analytics,
                  Security, Settings (incl. About, Help, NotificationManager),
                  Onboarding
  Resources/      Assets.xcassets (AppIcon, LaunchLogo, LaunchBackground)
  Info.plist, Localizable.xcstrings
```

## Concurrency

- View models are `@MainActor` classes conforming to `ObservableObject`.
- Networking services are `Sendable` structs; async/await throughout.
- Speed tests run in a `Task` and honour cancellation (`Task.checkCancellation`).
- `ReachabilityMonitor` runs `NWPathMonitor` on a background queue and
  publishes updates back on the main actor.

## Data flow

- Speed-test results → `TestHistoryStore` (JSON, Application Support).
- Manual usage entries → `UsageStore` (JSON, Application Support).
- SIM profile → `ProfileStore` (JSON); phone number → Keychain only.
- Settings (appearance, haptics, notifications, retention) → UserDefaults.
- Analytics reads only the two stores above and labels every total by source.

## Honesty invariants

1. No signal strength, hotspot state, hotspot client count or total usage is
   ever displayed as a number — only "Not available on iOS".
2. Speed results are only ever produced by `SpeedTestService` from real
   bytes/time; there is no simulated or fallback value anywhere.
3. Hotspot control uses only `UIApplication.openSettingsURLString`.
4. No private APIs, no App-prefs URLs, no trackers.
