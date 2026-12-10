# SIGNING_GUIDE — run Lyca Connect on your own iPhone

The project is preconfigured. Bundle identifiers, deployment target, iPhone-only
device settings, the Widget extension and automatic signing are already set up.
You do **not** need to edit Swift files, project settings, bundle identifiers or
entitlements. The project requests **no** certificates, provisioning profiles,
passwords or private keys; Xcode handles all of that with your Apple Account.

Your only manual steps are the four below.

## 1. Open the project

1. Copy the project folder to your Mac (or clone the repository).
2. Double-click `LycaConnect.xcodeproj`.
3. Wait for Xcode to finish opening. There are no package dependencies to
   resolve and no setup scripts to run.

Requires: macOS with **Xcode 26 or newer**, and an iPhone 15 Pro Max on
**iOS 17.0 or newer**.

## 2. Add your Apple Account to Xcode

1. In Xcode's menu bar: **Xcode → Settings…** (or **Preferences…** on older
   Xcode).
2. Open the **Accounts** tab.
3. Click the **+** button, choose **Apple ID**, and sign in with your own
   Apple Account. Xcode asks Apple directly; this guide and the project never
   see your password.

If your account already appears, skip this step.

## 3. Select your Team (two targets)

The project already uses **Automatically manage signing**. You only choose the
Team.

1. In Xcode's left sidebar, click the blue **LycaConnect** project icon at the
   top.
2. In the middle pane, under **TARGETS**, select **LycaConnect**.
3. Open the **Signing & Capabilities** tab.
4. Confirm the **Automatically manage signing** checkbox is ticked.
5. In the **Team** dropdown, select your Apple ID (shown as
   “Your Name (Personal Team)” or your paid team name).
6. Still under **TARGETS**, select **LycaWidgets**, open
   **Signing & Capabilities**, confirm **Automatically manage signing**, and
   select the **same Team**.

Do not change the Bundle Identifier fields. They are already configured:

- App: `com.aroa73673.lycaconnect`
- Widget: `com.aroa73673.lycaconnect.widgets`

## 4. Run on your iPhone 15 Pro Max

1. Connect the iPhone with a USB cable. Unlock it and tap **Trust** if asked.
2. Enable Developer Mode if iOS asks: **Settings → Privacy & Security →
   Developer Mode → On**, then restart the iPhone and confirm.
3. In Xcode's toolbar, choose the **LycaConnect** scheme and select your
   iPhone as the run destination (not a simulator).
4. Press **Run** (⌘R).
5. First launch only: if iOS blocks the app, open
   **Settings → General → VPN & Device Management → Developer App**, select
   your Apple ID, and tap **Trust**, then launch the app again.

That's it — Lyca Connect (with its widgets) runs on your iPhone.

## What is already prepared for you

- `CODE_SIGN_STYLE = Automatic` for the app, widget, unit-test and UI-test
  targets; no pinned `DEVELOPMENT_TEAM`, no provisioning-profile specifier and
  no hardcoded signing identity.
- App and Widget bundle identifiers are unique and consistently prefixed.
- No App Group or other capability is required, so a free **Personal Team**
  works just as well as a paid account.
- iPhone-only device family (`TARGETED_DEVICE_FAMILY = 1`) with a minimum of
  iOS 17.0, matching iPhone 15 Pro Max.
- The Widget extension (`LycaWidgets.appex`) is embedded in the app and uses
  the same Team automatically.
- No third-party packages or missing files; the GitHub Actions
  **Signing Verification** workflow builds the project with
  `CODE_SIGNING_ALLOWED=NO` on every push to `main`.

## Notes and troubleshooting

- **Free (Personal Team) accounts:** development signatures expire after
  7 days. Re-run from Xcode to refresh; no settings change is needed.
- **Widget data:** because the project deliberately ships without an App
  Group, widgets show their built-in fallback instead of the app's live
  snapshot. The app itself works normally.
- **“Bundle identifier is not available”:** rare, because the prepared IDs
  are distinctive. Stop and contact the project owner rather than editing
  identifiers manually.
- **Xcode cannot find a signing certificate:** open
  **Xcode → Settings → Accounts**, select your Apple ID, click
  **Manage Certificates…**, and add an **Apple Development** certificate
  (Xcode usually does this automatically the first time you Run).
