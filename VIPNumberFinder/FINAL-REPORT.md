# VIP Number Finder — final report

Date: 10 December 2026  
App commit: `9e118fa` (standalone, additive to the Lyca Connect repository)  
CI run: [48573029805](https://github.com/aroa73673-cmd/Lyca-Connect/actions/runs/48573029805) — **success**

## Delivered

| Item | Location / value |
|---|---|
| Complete Xcode project | `VIPNumberFinder/VIPNumberFinder.xcodeproj` |
| App source | `VIPNumberFinder/VIPNumberFinder/**` (21 Swift files) |
| Unit tests | `VIPNumberFinder/VIPNumberFinderTests/**` (6 files, 18 tests) |
| UI test | `VIPNumberFinder/VIPNumberFinderUITests/**` (1 test) |
| App icon and launch assets | `VIPNumberFinder/VIPNumberFinder/Resources/Assets.xcassets` (1024×1024 icon + launch logo + colors) |
| Signing guide | `VIPNumberFinder/SIGNING_GUIDE.md` |
| Source register | `VIPNumberFinder/RESEARCH-SOURCES.md` |
| CI workflow | `.github/workflows/vip-finder.yml` |
| Unsigned IPA (local) | `/home/paseo/VIPNumberFinder-unsigned-9e118fa.ipa` — 811,896 bytes |
| IPA SHA-256 | `c2eeca7b4a71ea00931e0224482fe8416be80c6eae4db5f10fb2268e1966e317` |
| Public release | https://github.com/aroa73673-cmd/Lyca-Connect/releases/tag/vipfinder-unsigned-9e118fa |
| CI artifact | `VIPNumberFinder-unsigned-ipa` (artifact ID 16420166244) |

The IPA contains `Payload/VIPNumberFinder.app` only — no widget or extensions. The device app was verified **unsigned** (`codesign` reports no Authority) and its Info.plist reports `com.aroa73673.vipnumberfinder` and `MinimumOSVersion 17.0`. The IPA is intentionally unusable until signed with a user's own Apple ID; see the signing guide.

## What was built

The app is a standalone iPhone app with its own name, icon, design system, bundle ID and codebase. It does not modify, depend on, or share configuration with Lyca Connect; the only hand-off is opening the `lycaconnect://` scheme if that app is installed.

Screens and behaviour:

- **Search** — live search across three official provider sources, source status chips, error reporting per source, 5-minute in-memory cache, debounce-free explicit search, recents, sort and result count.
- **Filters** — availability, optional price ceiling (off by default), advertised-eSIM-only, per-source selection; reset.
- **Details** — number/product, price, provider, network, availability, eSIM claim, fetch timestamp, copy/share, save, live listing link, PAC/porting guidance, Lyca port-in and eSIM links, Lyca Connect hand-off, evidence link.
- **Saved** — local bookmark collection with persistence and clear-all.
- **Guides** — safe buying, PAC porting to Lyca, eSIM activation, SMS/voice/portability verification, source methodology, with official links.
- **Evidence & sources** — provider register, live-data methodology, optional reachability checks of official pages, explicit "not claimed" list.
- **More** — app info, official Lyca/Ofcom links, companion-app hand-off, disclaimer.

## Live data sources (no fabricated inventory)

- **NumbersMarket** — public Shopify search-suggest JSON; individual-number listings become number offers, product listings are labelled as products.
- **GoldNumbers4You** — public Shopify search-suggest JSON; product-level VIP/gold listings (exact number disclosed on the provider page).
- **1pMobile Gold Numbers** — official POST search of `1pmobile.com/gold-numbers`; HTML parser extracts number, tier price and basket link.
- **Guidance only** — Ofcom switching pages and Lyca port-in/eSIM pages. Lyca is not presented as selling numbers.

Every offer carries its source, listing URL and fetch timestamp at runtime. If a source fails or is rate-limited/blocked, the app shows the error and contributes zero offers for that source — there is no bundled fallback inventory anywhere in the project.

Detailed endpoint evidence and observed samples: `RESEARCH-SOURCES.md`.

**Delivery-time live re-check (10 Dec 2026, ~13:15 UTC):** NumbersMarket returned HTTP 200 for `777` with `07884177777` (£1,595, Vodafone, available) and `07851977777` (£795, O2, available); GoldNumbers4You returned live `£12.99`/`£14.99` products; 1pMobile returned 12 basket-linked numbers for `777` (three at £100, nine at £50). The 1pMobile page had added a generic intro heading containing "from £10", so the parser was hardened to take tier prices only from headings containing "Gold", with a regression test. No price is inferred from marketing copy.

## Actual test results (CI)

Environment: `macos-15-intel`, Xcode 26.3, iPhone 16 Pro simulator, iOS 18.6 (x86_64).

| Check | Result |
|---|---|
| Signing-safe configuration assertions | Passed |
| Simulator build (Release, `CODE_SIGNING_ALLOWED=NO`) | Passed |
| Unit tests | **18 passed, 0 failed, 0 skipped** (6 suites) |
| UI tests | **1 passed, 0 failed** (`testLaunchSearchAndTabs`) |
| Device build (Release, `CODE_SIGNING_ALLOWED=NO`) | Passed |
| Unsigned-product assertion | Passed (no signing Authority; bundle ID and iOS 17.0 confirmed) |
| IPA packaging + SHA-256 | Passed |
| Overall workflow | Success, run `48573029805` |

Unit-test breakdown: NumberTools 4, OnePMobileParser 4, RegistryAndService 3, SearchFilter 3, ShopifyParser 2, Store 2.

The UI test covers launch, search field/buttons, the filter sheet and tab navigation. It does **not** individually click through every guide, evidence or detail screen; those screens are compiled and code-reviewed but not end-to-end exercised by an automated test. The UI test disables the automatic initial network search (`-skipAutoSearch`) so CI does not depend on live provider availability.

## Limitations (explicit, not hidden)

1. **eSIM, SMS, voice and portability are provider claims, not tests performed by this app.** The app states exactly which claim came from which provider and asks the buyer to confirm before paying.
2. **GoldNumbers4You listings are product-level.** Exact numbers are disclosed on the product page, so the app links there and does not invent a number.
3. **1pMobile parsing depends on its current HTML.** Tier prices are accepted only from headings containing "Gold" (intro copy is ignored); the parser is covered by unit tests against the observed page structure, but a redesign could still require selector updates.
4. **Provider endpoints can change, rate-limit (HTTP 429) or block (HTTP 403).** The app reports those conditions and never falls back to sample data.
5. **Lyca/Ofcom pages can block automated checks (HTTP 403).** The Evidence screen reports "blocked automated checks"; links are intended for Safari.
6. **No checkout, payment, account, telemetry or background refresh.** Saved offers can go stale; each offer shows when it was fetched and must be re-checked at the provider.
7. **Maximum-price filter is opt-in.** When enabled it caps at £2,500; listings above that are hidden only while the user keeps the limit on.
8. **No App Store submission or paid-account distribution.** Signing with the user's Apple ID is required; a free Apple ID signature expires after 7 days.
9. **The unsigned IPA cannot install by itself.** Use Xcode with your team, or Sideloadly/AltStore. Instructions: `SIGNING_GUIDE.md`.
10. **CI validates compilation, unit logic and UI navigation, not live stock.** Live endpoints were exercised manually during research (documented in `RESEARCH-SOURCES.md`) and parser logic is unit-tested against captured real response shapes.

## Install (after signing)

1. Open `VIPNumberFinder/VIPNumberFinder.xcodeproj` on a Mac with Xcode 16+.
2. Target **VIPNumberFinder** → Signing & Capabilities → choose your Team (automatic signing), keep or change the unique bundle ID.
3. Connect an iPhone on iOS 17+, enable Developer Mode, select the device and Run.
4. Trust the developer certificate on the iPhone when prompted.
5. Alternatively sign the release IPA with Sideloadly/AltStore using your Apple ID.

## Rebuild and verify

```bash
cd VIPNumberFinder
xcodebuild -project VIPNumberFinder.xcodeproj -scheme VIPNumberFinder \
  -destination 'platform=iOS Simulator,name=iPhone 16 Pro' \
  CODE_SIGN_IDENTITY="-" CODE_SIGNING_ALLOWED=YES CODE_SIGNING_REQUIRED=NO test
xcodebuild -project VIPNumberFinder.xcodeproj -scheme VIPNumberFinder \
  -configuration Release -destination 'generic/platform=iOS' \
  -derivedDataPath build/device CODE_SIGNING_ALLOWED=NO build
shasum -a 256 /home/paseo/VIPNumberFinder-unsigned-9e118fa.ipa
```

## Repository safety

The change from `16732d7` to `9e118fa` is **purely additive**: new files under `VIPNumberFinder/` plus one new workflow `.github/workflows/vip-finder.yml`. No Lyca Connect source, project, documentation or workflow file was modified. Signing Verification passed on `9e118fa`. The full Lyca Connect build passed on the previous app commit `a4b86f0`; it was rerun on `9e118fa` and was still executing its UI-test phase when this report was written. No Lyca Connect file differs between those commits — the parser hardening touches only `VIPNumberFinder/`.
