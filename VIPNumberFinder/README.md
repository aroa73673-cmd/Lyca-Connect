# VIP Number Finder

A native Swift 6 / SwiftUI iPhone and iPad app for zero-cost UK mobile number discovery. The app only lists numbers that pass every zero-cost verification check with current official evidence.

## Zero-cost policy

A qualifying number must be:

- **Verified Free** — activation and keeping the number are confirmed at zero total cost.
- **Payment-free** — no top-up, paid plan, card requirement or minimum spend.
- **Permanent** — not a trial, public/shared inbox, temporary, recycled or VoIP number.
- **Fresh** — supporting evidence is no older than 30 days.
- **Evidence-backed** — at least one official provider URL supports the decision.

The eligibility engine enforces these rules in the data layer. The interface cannot promote an offer the engine rejected.

## Verification states

| State | Meaning | Enters results |
|---|---|---|
| Verified Free | All checks pass with current official evidence | Yes |
| Conditional | Free only when eligibility conditions are met | No |
| Unverified | Evidence incomplete or conflicting | No |
| Expired | Evidence older than the 30-day window | No |
| Rejected | Payment or another exclusion applies | No |

## Current research outcome

As of **10 December 2026**, no UK provider in the evidence register supplies a permanent mobile number that is completely free to activate and keep. Free SIM offers from giffgaff, Vodafone, EE, O2, Three, Lyca Mobile, Lebara and SMARTY all require a plan, top-up, card or trial condition before the number can be used. The National Databank scheme is recorded as **Conditional** because eligibility is restricted.

The Search screen therefore shows an honest empty state rather than inventing inventory. Ofcom numbering allocations are never treated as proof that an individual number is available.

## Architecture

```
VIPNumberFinder/
  App/                  SwiftUI app entry and tab navigation
  Core/
    Models.swift        Verification states, evidence, offers, guides
    NumberTools.swift   UK mobile normalisation and masking
    Persistence/        SavedNumberStore, SearchHistoryStore
    Services/
      ZeroCostEligibilityEngine.swift
      NumberPatternEngine.swift
      ProviderEvidenceRepository.swift
      ProviderVerificationService.swift
      NumberDiscoveryService.swift
      NumberOfferRepository.swift
      LycaHandoffCoordinator.swift
  DesignSystem/         Navy/cyan/purple/gold theme and components
  Features/             Search, Details, Saved, Guides, Evidence, More
```

- **Swift 6**, SwiftUI, MVVM, async/await.
- **iPhone and iPad** (`TARGETED_DEVICE_FAMILY = "1,2"`) with adaptive grids and full iPad orientations.
- No third-party dependencies, no tracking, no account.
- Only the declared `lycaconnect` URL scheme is queried for the companion app handoff.

## Lyca Connect handoff

The app can open Lyca Connect, but it never submits a port or activates an eSIM. The guide explains PAC collection (text `PAC` to `65075`, valid for 30 days) and warns that porting normally replaces the existing number on the Lyca line.

## Build and test

The project is generated from `tools/generate_xcodeproj.py`:

```bash
cd VIPNumberFinder
python3 tools/generate_xcodeproj.py
```

CI (`.github/workflows/vip-finder.yml`) runs on macOS with Xcode 26.3:

1. Static checks for Swift 6, iPad configuration, no monetary symbols, no commerce vocabulary and no paid marketplace references.
2. Release simulator build.
3. Unit tests.
4. UI tests with one simulator reset retry.
5. Unsigned device build.
6. Unsigned IPA packaging and artifact upload.

Local compilation was not available in the delivery environment; all build and test evidence comes from the GitHub Actions run recorded in `FINAL-REPORT.md`.

## Limitations

- No public provider API exposes real-time zero-cost number availability. Research is evidence-based and re-checked within the freshness window.
- Provider terms can change; the official links in the evidence register remain the source of truth.
- The app does not bypass bot protection, scrape paid inventory or generate telephone numbers.
- Pattern examples are masked templates, never invented availability.
