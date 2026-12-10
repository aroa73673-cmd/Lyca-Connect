# Signing guide — VIP Number Finder

The project is deliberately prepared so you can sign it with **your own Apple ID** without editing code or sharing credentials. The repository contains no certificates, provisioning profiles, team IDs or tokens.

- Bundle ID (app): `com.aroa73673.vipnumberfinder`
- Bundle ID (tests): `com.aroa73673.vipnumberfinder.tests`
- Bundle ID (UI tests): `com.aroa73673.vipnumberfinder.uitests`
- Signing style: **Automatic** on every target
- Entitlements: none (no App Groups, push, or capabilities)
- Team: intentionally **not** pinned

## Option A — Run on your iPhone from Xcode (recommended)

1. Install the latest Xcode from the Mac App Store and open `VIPNumberFinder/VIPNumberFinder.xcodeproj`.
2. Select the project in the navigator, then the **VIPNumberFinder** target → **Signing & Capabilities**.
3. Tick **Automatically manage signing**, choose your **Team** (a free Apple ID works), and confirm the bundle identifier.
   - If `com.aroa73673.vipnumberfinder` is already taken, change it to something unique such as `com.yourname.vipnumberfinder`.
   - Repeat for the two test targets so their bundle IDs stay unique (for example add `.tests`, `.uitests`).
4. Connect your iPhone, enable **Developer Mode** (Settings → Privacy & Security → Developer Mode), and trust the Mac when prompted.
5. Select your iPhone as the run destination and press **Run**.
6. First launch on the phone: Settings → General → VPN & Device Management → trust your developer certificate.

Free Apple ID notes: the app expires after 7 days and must be re-signed; up to 3 apps can be sideloaded per device. A paid Apple Developer account extends this to 1 year and unlocks TestFlight/App Store distribution.

## Option B — Sign the CI unsigned IPA

The workflow artifact `VIPNumberFinder-unsigned-ipa` contains `VIPNumberFinder-unsigned.ipa` (unsigned). It **cannot** be installed as-is. Sign it using one of:

- **Sideloadly / AltStore** with your Apple ID on Windows or macOS.
- **Apple Configurator** or Xcode's **Devices and Simulators** window with a development-signed build.
- Your own `codesign` + provisioning profile, if you have a paid developer account.

Verify what you downloaded:

```bash
shasum -a 256 VIPNumberFinder-unsigned.ipa
unzip -l VIPNumberFinder-unsigned.ipa | head
codesign -dv Payload/VIPNumberFinder.app 2>&1 || echo "unsigned (expected)"
```

## Option C — Archive and distribute with a paid account

1. Select **Any iOS Device (arm64)** as the destination.
2. Product → Archive.
3. In Organizer choose **Distribute App** → Development or Ad Hoc (register devices) or App Store Connect.
4. Xcode manages certificates and profiles automatically.

## Verify the signing configuration

```bash
cd VIPNumberFinder
xcodebuild -showBuildSettings -project VIPNumberFinder.xcodeproj -scheme VIPNumberFinder \
  | grep -E "CODE_SIGN_STYLE|PRODUCT_BUNDLE_IDENTIFIER|DEVELOPMENT_TEAM"
grep -c "CODE_SIGN_STYLE = Automatic;" VIPNumberFinder.xcodeproj/project.pbxproj   # 6
grep -n "CODE_SIGN_IDENTITY\|CODE_SIGN_ENTITLEMENTS\|DEVELOPMENT_TEAM" VIPNumberFinder.xcodeproj/project.pbxproj || echo "none — good"
```

The CI workflow repeats these assertions and builds the device app with `CODE_SIGNING_ALLOWED=NO`, confirming the project compiles without any signing identity.

## Troubleshooting

| Symptom | Fix |
|---|---|
| "Failed to register bundle identifier" | Change the bundle ID to a unique value for your account. |
| "No signing certificate" | Xcode → Settings → Accounts → select your Apple ID → Manage Certificates → create Apple Development. |
| "Untrusted Developer" on iPhone | Settings → General → VPN & Device Management → trust the certificate. |
| "Unable to install" | iPhone must be iOS 17+, arm64, unlocked with Developer Mode enabled. |
| Free provisioning expired | Re-run from Xcode to renew the 7-day signature. |

## What is never included

- No Apple ID password, app-specific password, API key or GitHub token.
- No `.p12`, `.mobileprovision`, `ExportOptions.plist` or team identifier.
- No entitlement that requires a paid account.
