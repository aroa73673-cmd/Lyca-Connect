# Final report — VIP Number Finder (zero-cost rebuild)

## Status

Implementation of the zero-cost-only rebuild is complete in the working tree. Build, unit-test, UI-test, device-build and IPA evidence is pending the GitHub Actions run for the final commit. This section is updated only with real CI output.

## Mission outcome

- The app is now a **zero-cost UK number verification and discovery app**. All paid marketplace code, prices and paid listings have been removed.
- A number can enter Search results only when the **data-layer eligibility engine** returns Verified Free.
- The current evidence register contains **no Verified Free provider**. Free SIM offers require a plan, top-up, card or trial condition, so the Search screen shows a truthful empty state.
- Pattern examples are masked and labelled **"Pattern example — not an available number."**
- The app supports iPhone and iPad, uses Swift 6 and has no third-party dependencies.

## What was removed

- Paid marketplace source clients and their parsing tests.
- Every price field, sorting mode, filter and UI component.
- Checkout/basket links and paid listing claims.
- Paid provider names and storefront endpoints from the app, project and docs.
- The old paid-build release is superseded by the zero-cost build.

## Architecture delivered

- `ZeroCostEligibilityEngine` — assesses total cost, top-up/plan, card, trial, shared, VoIP and freshness gates.
- `ProviderEvidenceRepository` — dated official-source register (nine providers).
- `ProviderVerificationService` — freshness-normalised verification results and qualified-offer filtering.
- `NumberDiscoveryService` — async discovery report combining evidence and candidates.
- `NumberOfferRepository` — observable state boundary; re-applies the engine to every candidate.
- `NumberPatternEngine` — masked pattern templates and local highlights.
- `SavedNumberStore`, `SearchHistoryStore` — persistence with verified-only save guard.
- `LycaHandoffCoordinator` — PAC steps, replacement warning, official links, deep-link scheme.
- SwiftUI MVVM screens: Search, Details, Saved, Guides, Provider evidence, More.

## Zero-cost evidence summary

| Provider | State | Reason |
|---|---|---|
| giffgaff | Rejected | Plan payment required during activation |
| Vodafone | Rejected | Minimum top-up or bundle required |
| EE | Rejected | Top-up required to use the number |
| O2 | Rejected | Top-up required to activate |
| Three | Rejected | Paid Data Pack required to order |
| Lyca Mobile | Rejected | Plan or top-up required; trial conditions excluded |
| Lebara | Rejected | Plan or positive credit required |
| SMARTY | Rejected | Paid monthly plan required |
| National Databank | Conditional | Restricted eligibility; never listed |

Official URLs and detailed evidence are in `RESEARCH-SOURCES.md` and in the app's Provider evidence screen.

## Test inventory

Unit tests cover:

- Zero-cost eligibility acceptance and every rejection path.
- Conditional, unverified and expired states never qualifying.
- Evidence freshness and default-register audit.
- **Paid-offer regression: a provider claiming Verified Free but requiring a top-up never appears in results.**
- Repository failure and recovery.
- Saved-number and search-history persistence, including rejection of unqualified saves.
- Masked pattern examples, pattern matching and highlights.
- UK mobile normalisation and masking.
- Lyca handoff scheme, PAC guidance, replacement warning and official hosts.

UI tests cover the launch empty state, evidence-register navigation, all four tabs and accessibility identifiers.

## Honest limitations

- No public provider API exposes live zero-cost number availability.
- The register is a point-in-time research result with a 30-day freshness rule.
- The app does not scrape paid inventory, bypass bot protection or generate numbers.
- The app cannot submit a Lyca port or activate an eSIM.

## Evidence to be filled from CI

- Commit hash
- Workflow run URL and conclusion
- Unit/UI test counts
- Unsigned IPA name, size and SHA-256
- Release URL
