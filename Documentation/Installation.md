# Installation

The CI build produces an **unsigned** IPA
(`LycaConnect-unsigned.ipa`). It is not signed and not tested on a real
device by the build pipeline — you sign it yourself.

## Install with ESign / Klyra

1. Download `LycaConnect-unsigned.ipa` from the GitHub Actions run
   (artifact `LycaConnect-unsigned-ipa`).
2. Open ESign (Klyra) on your iPhone.
3. Import the IPA and sign it with your own certificate.
4. Install and open the app.
5. On first launch, complete (or skip) the 5-page onboarding.

## Build locally (Mac with Xcode 26+)

```sh
# Simulator build
xcodebuild -project LycaConnect.xcodeproj -scheme LycaConnect \
  -configuration Release \
  -destination 'platform=iOS Simulator,name=iPhone 16' \
  CODE_SIGNING_ALLOWED=NO build

# Unsigned device build + IPA
xcodebuild -project LycaConnect.xcodeproj -scheme LycaConnect \
  -configuration Release -destination 'generic/platform=iOS' \
  CODE_SIGNING_ALLOWED=NO build
mkdir -p build/Payload
cp -R build/derived/Build/Products/Release-iphoneos/LycaConnect.app build/Payload/
cd build && zip -r LycaConnect-unsigned.ipa Payload
```

## App icons

The `AppIcon.appiconset` references PNG files supplied separately
(all derived from one 1024 master). The icon PNGs and `LaunchLogo.png`
must be present in the asset catalog before building for the App Store
or for a final signed build; a simulator build without them will warn
about missing images but still compiles.
