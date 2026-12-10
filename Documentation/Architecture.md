# Architecture

## Stack

- SwiftUI + MVVM, Swift 6 (`SWIFT_VERSION 6.0`), strict concurrency.
- iOS 17.0 deployment target, universal (iPhone + iPad).
- WidgetKit extension target (`LycaWidgets`) sharing a local app-group snapshot.
- No third-party dependencies. No storyboards.

## Layout

```
LycaConnect/
  App/            Entry point (LycaConnectApp), AppConfiguration, AppState
  Core/
    Networking/   ReachabilityMonitor (NWPathMonitor), ConnectivityHistoryRecorder,
                  SpeedTestService (URLSession, sizes + endpoints), PingService
                  (NWConnection TCP connect), DNSCheckService,
                  NetworkDiagnosticsService, NetworkHistoryStore,
                  SharedSnapshotStore (app-group widget snapshot)
    Security/     KeychainHelper (phone number + opt-in secrets),
                  SecureExportService (AES-GCM encrypted local export)
    Persistence/  UsageStore, TestHistoryStore, ProfileStore, PlanStore
                  (JSON in Application Support)
    Diagnostics/  CarrierInfoProvider (CoreTelephony), AdvisorEngine
    Automation/   AppRouter (tabs, More path, deep links), LycaAppIntents
    Localization/ L10n (English source keys + Sorani Kurdish catalog)
    Utilities/    Formatters, Haptics, ContentLibrary
  DesignSystem/   Colors, Typography, Components (buttons, cards, tool cards,
                  guide rows, badges, honest unavailable states)
  Features/       Dashboard, SIMProfile, Hotspot, NetworkLab, Analytics,
                  Security, Settings (incl. About, Help, NotificationManager),
                  Onboarding, Tools, NetworkIntelligence, ConnectionAdvisor,
                  PlanAssistant, MultiDevice, Automation (Automation Center)
  Resources/      Assets.xcassets (AppIcon, LaunchLogo, LaunchBackground)
  Info.plist, Localizable.xcstrings, LycaConnect.entitlements
LycaWidgets/
  LycaWidgetsBundle.swift, ConnectivityWidget.swift, SpeedWidget.swift,
  WidgetSupport.swift, Info.plist, LycaWidgets.entitlements
```

## Targets

- **LycaConnect** — the app (bundle id `com.aroa73673.lycaconnect`).
- **LycaWidgets** — WidgetKit extension (`com.aroa73673.lycaconnect.widgets`),
  embedded in the app and signed with the same identity.
- **LycaConnectTests** — unit tests.
- **LycaConnectUITests** — XCUITest smoke tests.

The app stores its small JSON snapshot (connectivity and last measured
speeds) locally via `SharedSnapshotStore` and asks WidgetKit to reload
timelines. The project intentionally ships without an App Group entitlement
so any Apple Account can sign it; widgets therefore use their built-in
fallback state rather than the app's snapshot.

## Concurrency

- View models are `@MainActor` classes conforming to `ObservableObject`.
- Networking services are `Sendable` structs; async/await throughout.
- Speed tests run in a `Task` and honour cancellation (`Task.checkCancellation`).
- `ReachabilityMonitor` runs `NWPathMonitor` on a background queue and
  publishes updates back on the main actor.
- `ConnectivityHistoryRecorder` is a `@MainActor` singleton started when the
  root view appears; it records connectivity changes into `NetworkHistoryStore`
  and the widget snapshot while the app is running.

## Data flow

- Speed-test results → `TestHistoryStore` (JSON, Application Support).
- Manual usage entries → `UsageStore` (JSON, Application Support).
- SIM profile → `ProfileStore` (JSON); phone number and opt-in secrets →
  Keychain only.
- Plan details and billing-cycle notes → `PlanStore` (JSON).
- Connectivity and diagnostic evidence → `NetworkHistoryStore` (JSON).
- Widget snapshot → `SharedSnapshotStore` (app-group UserDefaults JSON).
- Settings (appearance, haptics, notifications, retention, language, hotspot
  checklist) → UserDefaults / `@AppStorage`.
- Routing (selected tab, More path, pending deep link) → `AppRouter`.
- Analytics reads only the stores above and labels every total by source.

## Honesty invariants

1. No signal strength, hotspot state, hotspot client count or total usage is
   ever displayed as a number — only "Not available on iOS".
2. Hotspot checklist items are labelled as user-confirmed reminders, never as
   live hotspot state.
3. Speed results are only ever produced by `SpeedTestService` from real
   bytes/time; there is no simulated or fallback value anywhere.
4. Diagnostics report measured evidence (reachability, DNS, HTTPS, TCP
   latency) only; they do not claim firewall, VPN, malware or carrier-quality
   detection.
5. Widgets render only the last recorded snapshot; when no snapshot exists
   they show an honest "open the app" fallback, never placeholder numbers.
6. Hotspot control uses only `UIApplication.openSettingsURLString`.
7. No private APIs, no App-prefs URLs, no trackers.
