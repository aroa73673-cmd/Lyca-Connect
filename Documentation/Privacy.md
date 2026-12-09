# Privacy

- **No trackers.** No analytics SDKs, no advertising SDKs, no third-party
  dependencies of any kind.
- **No accounts.** The app never logs into any Lyca account and never asks
  for Lyca credentials.
- **Local by default.** Test history, manual usage entries, SIM profile and
  settings are stored on the device only (Application Support JSON,
  UserDefaults, Keychain).
- **Phone number.** The optional phone number is stored in the iOS Keychain
  (device-only, `kSecAttrAccessibleWhenUnlockedThisDeviceOnly`). It is never
  stored in UserDefaults and never transmitted.
- **Network calls.** The only network calls the app makes are the ones you
  start in the Network Lab:
  - Download test: `https://speed.cloudflare.com/__down?bytes=25000000`
  - Upload test: `https://speed.cloudflare.com/__up`
  - Latency: TCP connections to `1.1.1.1:443` and `speed.cloudflare.com:443`
  - DNS check: `speed.cloudflare.com`
  - HTTPS check: `https://www.cloudflare.com`
  - Reachability: local `NWPathMonitor` only (no network traffic).
- **Notifications.** Optional weekly summary is a local notification
  scheduled on-device. No push, no server.
- **Delete everything.** Security Center → Delete All App Data removes
  history, manual entries, profile, Keychain items and settings.
