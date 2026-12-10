# Research sources and zero-cost evidence register

Checked on **10 December 2026**. The app encodes these decisions in `ProviderEvidenceRepository.swift` and shows them in the Provider evidence screen.

## Method

- Review official provider offer, activation, help and terms pages.
- Record only evidence that can be linked to an official URL.
- Apply the zero-cost rule: a free SIM is irrelevant if the number requires a top-up, plan, card, trial or eligibility condition to activate or keep.
- Positive or conditional evidence expires after 30 days without a re-check.
- Never treat an Ofcom allocation or a page's reachability as proof that a specific number is available.

## Evidence register

### 1. giffgaff — Rejected

- Official sources: <https://www.giffgaff.com/activate>, <https://www.giffgaff.com/sim-only-deals>
- Finding: activation asks the customer to choose a plan and pay before the SIM is activated.
- Decision: a payment is required to use the number, so it cannot qualify.

### 2. Vodafone — Rejected

- Official sources: <https://www.vodafone.co.uk/sim-only/pay-as-you-go>, <https://www.vodafone.co.uk/help>
- Finding: activation guidance requires a minimum top-up or a paid bundle.
- Decision: the number is not usable without a payment.

### 3. EE — Rejected

- Official sources: <https://ee.co.uk/mobile/free-sim>, <https://ee.co.uk/help/mobile/getting-started/sim/set-up-my-new-sim>
- Finding: the free Pay As You Go SIM requires a top-up to cover the chosen plan before the number can be used. A SIM with no top-up is limited to free service texts.
- Decision: activation and use require payment.

### 4. O2 — Rejected

- Official sources: <https://www.o2.co.uk/help/phones-and-devices/sims-and-numbers/activating-your-sim>, <https://www.o2.co.uk/shop/sim-cards/pay-as-you-go>
- Finding: new Pay As You Go customers must top up to activate the SIM.
- Decision: top-up is part of activation.

### 5. Three — Rejected

- Official sources: <https://www.three.co.uk/pay-as-you-go/free-sim>, <https://www.three.co.uk/pay-as-you-go/sim-with-data-pack>
- Finding: a free Pay As You Go SIM cannot be ordered on its own. The order requires a paid Data Pack.
- Decision: a paid bundle is mandatory.

### 6. Lyca Mobile — Rejected

- Official sources: <https://www.lycamobile.co.uk/en/how-to-order/how-can-i-order-sim-online>, <https://www.lycamobile.co.uk/en/termscondition>
- Finding: a free SIM is included when a bundle plan is purchased. Services are prepaid and require credit. Free trial offers also require payment details and auto-renewal.
- Decision: the number is tied to a plan or top-up. Trial conditions are excluded.

### 7. Lebara — Rejected

- Official sources: <https://www.lebara.co.uk/en/free-sim.html>, <https://www.lebara.co.uk/en/terms-and-conditions.html>
- Finding: the SIM is free, but the service is used with a plan or top-up. The terms require a positive credit balance to use the services.
- Decision: payment is required to activate and keep service.

### 8. SMARTY — Rejected

- Official sources: <https://smarty.co.uk/free-sim>, <https://smarty.co.uk/all-plans>
- Finding: the SIM itself is free with a paid rolling monthly plan. The customer pays for the plan.
- Decision: the SIM is not a standalone zero-cost number.

### 9. National Databank — Conditional

- Official source: <https://www.goodthingsfoundation.org/find-support/mobile-sim-card-guidance>
- Finding: free data SIMs are available to eligible low-income households through participating Digital Inclusion Hubs.
- Decision: eligibility is restricted and distribution is not a general provider offer. Recorded as **Conditional**, never listed in results.

## What was intentionally excluded

- Paid number marketplaces and gold-number sellers.
- Public SMS receive sites, shared inboxes and VoIP aliases.
- Trial-only products, temporary numbers and recycled numbers.
- Any provider claim without an official link.
- Any price list. This app displays no monetary offers at all.

## Known limitations

- There is no public, authorised API that returns live zero-cost number availability.
- Some official pages use bot protection; research relies on publicly readable terms and help pages, not bypassing protection.
- Terms can change after the check date. The 30-day freshness rule forces re-verification.
- The evidence quotes in the app are short summaries, not complete reproductions of provider terms.
