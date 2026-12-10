# Privacy

- **No trackers.** No analytics SDKs, no advertising SDKs, no third-party
  dependencies of any kind.
- **No accounts.** The app never logs into any Lyca account and never asks
  for Lyca credentials.
- **Local by default.** Test history, connectivity history, manual usage
  entries, SIM profile, plan details, hotspot checklist, diagnostics and
  settings are stored on the device only (Application Support JSON,
  UserDefaults, Keychain).
- **Phone number and opt-in secrets.** The optional phone number and any
  secrets you choose to store are kept in the iOS Keychain
  (device-only, `kSecAttrAccessibleWhenUnlockedThisDeviceOnly`). They are
  never stored in UserDefaults and never transmitted.
- **Widgets.** The app keeps a small snapshot (connection type,
  metered-data flag, radio technology, last measured speeds and total
  measured bytes) locally in its own container. The project does not use an
  App Group, so widgets do not receive it and show their built-in fallback
  state. Nothing is sent anywhere. Clearing app data clears the snapshot.
- **Encrypted export.** Security Center can export your data as a local file
  encrypted with AES-GCM and a passphrase you choose. The app does not upload
  it; sharing happens only through the iOS share sheet you open.
- **Network calls.** The only network calls the app makes are the ones you
  explicitly start in the Network Lab or diagnostic tools:
  - Download test: `https://speed.cloudflare.com/__down?bytes=...`
    (2 MB / 10 MB / 25 MB depending on your chosen size)
  - Upload test: `https://speed.cloudflare.com/__up`
    (1 MB / 5 MB / 10 MB depending on your chosen size)
  - OVH proof download: `https://proof.ovh.net/files/1Mb.dat` or `10Mb.dat`
    (download only)
  - Latency: TCP connections to `1.1.1.1:443` and `speed.cloudflare.com:443`
  - DNS check: `speed.cloudflare.com`
  - HTTPS check: `https://www.cloudflare.com`
  - Reachability: local `NWPathMonitor` only (no network traffic).
- **Notifications.** Weekly summary and billing-cycle reminders are local
  notifications scheduled on-device. No push, no server.
- **Delete everything.** Security Center → Delete All App Data removes
  history, diagnostics, plan data, widget snapshot, manual entries, profile,
  Keychain items and settings.
