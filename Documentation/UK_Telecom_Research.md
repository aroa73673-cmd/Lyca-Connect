# UK Free Telecom Research — Lyca Connect (ULTIMATE UK FREE TELECOM HUB)

- **Mission:** Extend Lyca Connect with a genuinely free UK telecommunications stack:
  UK private numbers with incoming SMS, real SMS receiving, and free eSIM discovery /
  activation — all at zero payment, no subscriptions, no paid APIs, no hidden charges.
- **Scope:** United Kingdom only, `+44` numbers only, user-controlled activation.
- **Authority:** Autonomous senior software engineer / iOS architect / telecom QA lead.
- **Verification date:** 2026-12-09 (research session; several sources checked live on the web).
- **Method:** Official provider pages, official PDF terms, and web search summaries.
  No scraping, no assumptions, no simulated SMS, no invented activation state.

## Source register

| Source | URL | Status |
| --- | --- | --- |
| ASMS (formerly AnonymSMS) — UK free numbers | <https://asms.ai/united-kingdom> | Live, checked |
| ASMS — free phone numbers / OTP / private rentals | <https://asms.ai/free-phone-numbers>, <https://asms.ai/otp>, <https://asms.ai/numbers> | Live, checked |
| Vodafone UK — eSIM overview / setup / trial | <https://www.vodafone.co.uk/sim-only/esim>, <https://www.vodafone.co.uk/help/sim/how-do-i-activate-and-set-up-my-new-sim> | Live, checked |
| Vodafone UK — network trial terms (May 2026) | <https://binaries.vodafone.co.uk/gbnnsauqav4t/46FjjluZ6iqfd7d0OcvCiX/af7b13abd16aad45fffd9bcb1179f9cf/network-trial-may-2026.pdf> | Official PDF, live |
| Vodafone UK — 7-day trial plan summary (Apr 2025) | <https://www.vodafone.co.uk/cs/groups/configfiles/documents/document/network-trial-plan.pdf> | Official PDF, live |
| Vodafone UK — trial news (London, festivals) | <https://www.vodafone.co.uk/newscentre/news/next-four-cities-join-esim-network-trial/>, <https://www.vodafone.co.uk/newscentre/press-release/free-7-day-network-trial-festivals-summer/> | Live, checked |
| Vodafone UK — free SIM campaign | <https://freesim.vodafone.co.uk/check-out-payasyougo-campaign> | Live, checked |
| Fuse Mobile — free eSIM trial | <https://www.fusemobile.co.uk/free-trial> | Live, checked |
| CALA — free eSIM | <https://calafly.net/free-esim> | **404 / unavailable** |
| co:sim — free eSIM for UK | <https://cosim.io/en/blog/free-esim-for-uk> | Live, checked |
| Bitrefill — UK free eSIM trial | <https://www.bitrefill.com/esims/free-esim-united-kingdom> | Live, checked |
| IQ Travel — free eSIM trial | <https://www.iqtravel.net/en-gb/free-trial> | Live, checked |
| Nomad — free eSIM trial | <https://cheapsimcard.com/nomad/> | Live, checked |
| StayConnected365 — free trial | <https://stayconnected365.com/free-trial> | Live, checked |
| 99 e SIM — UK free eSIM | <https://www.99esim.com/free-esim/united-kingdom> | Live, checked |
| Firsty / Roamless / Nomad / GoMoWorld / GigSky / Eskimo / Yoho Mobile — free data eSIMs | <https://vefru.com/free-esim-trial/> | Live, checked (31 Oct 2026) |
| SMSToMe — UK free numbers | <https://smstome.com/country/united-kingdom> | Live, checked |
| SMSOnline — UK temporary numbers | <https://www.smsonline.cloud/country/United%20Kingdom> | Live, checked |
| GetSMS.uk — free temporary numbers | <https://getsms.uk/> | Live, checked |
| SMSZ — free temporary numbers | <https://www.smsz.net/free-numbers> | Live, checked |
| Cloakmobile — UK number | <https://cloakmobile.com/gb> | Live, checked |
| FreePhoneNum — UK numbers | <https://freephonenum.com/gb> | Live, checked (numbers archived) |
| VSIMPro — UK virtual numbers | <https://vsimpro.com/virtual-number/uk> | Live, checked |

## Phase 1 findings

### 1. UK private number with incoming SMS — zero cost

- **ASMS (AnonymSMS):** the best-known free route. UK numbers are real `+44` mobile numbers that receive SMS in real time; the public listing is **shared/public** (anyone viewing the number's inbox sees the messages), free with **no signup, no card, no registration**. Private numbers (dedicated inbox) are a **paid** product: pay-per-code from **$0.80**, number rental from **$4.99** (1 day–12 months). Private codes auto-refund if no SMS arrives; a rental holds the number for the paid period. API and MCP exist, but as **paid tiers** separate from the free public numbers. Messages on shared numbers are cleared periodically; private numbers hold persistent history.
- **Conclusion:** a **genuinely free private/dedicated UK number with incoming SMS does not exist** in the researched set. Zero-cost private numbers are not available; the only free numbers are shared/public.

### 2. Free public/shared UK SMS numbers — genuinely free

- **ASMS:** free UK numbers, real +44 numbers, SMS received within seconds, live counts (as of 9 Dec 2026: thousands of free UK numbers, 348,632 SMS in prior 30 days; popular senders SHEIN/Facebook/Instagram/TikTok/Telegram).
- **SMSToMe:** 100% free UK numbers, no registration required (UK requires a free account per its FAQ), shared/public, auto-delete after 2–3 days, rotated ~monthly.
- **SMSOnline:** UK temporary numbers fully free, no registration; private from **$0.10**; messages ~5–10 min; public/shared.
- **GetSMS.uk:** 100% free, no registration, shared/public inboxes, ad-supported, unlimited messages.
- **SMSZ:** free temporary numbers, public/shared, SMS receive-only, paid dedicated numbers for developers.
- **Cloakmobile:** UK temporary number free, captcha-gated, public/disposable, discard after 48h.
- **FreePhoneNum:** UK free temporary numbers, currently showing archived (no live) numbers.
- **VSIMPro:** UK virtual numbers free while stock lasts; paid from **$0.06**; genuine +44 numbers; public/private options.

### 3. UK eSIM offers — genuinely free (zero cost, no charge, no auto-renew while free)

- **Fuse Mobile — Free Trial (primary candidate):** 7-day free multi-network eSIM covering **EE, Three, Vodafone, O2** (automatic strongest-signal switching). Data-only eSIM (existing SIM keeps number/calls; trial adds multi-network data). No charge during trial; cancel any time before day 7 and pay nothing; rolls into £5.99/month plan only if not cancelled. Requires payment method at sign-up, but nothing charged during trial. iPhone XS+ eligible; QR via email; free.
- **Vodafone UK — Network Trial (primary carrier route):** official free 7-day trial, **Pay as you Go Plus eSIM** with **50GB UK data, 500 min, 500 texts**; new UK mobile customers only; UK resident + UK billing address; device eSIM-enabled and located in UK at order; must download/register via My Vodafone app; one trial per customer/device; must activate within 7 days of order completion; not extendable/transferable; trial not ownable (Vodafone owns eSIM profile). Upfront cost £0.00; plan monthly cost £0.00. Trial was London (May 2025: 50GB/500/500; June 2025: +Liverpool, Sheffield, Watford, Belfast), festival variants (summer 2026, 50GB/500/500). Also Vodafone eSIM plans: Pay monthly (30-day, 12/24-month contract) and Pay as you go Plus (rolling 30-day **auto-renew**) — auto-renew is a zero-cost-risk consideration for any paid plan.
- **co:sim — Free eSIM for UK:** 1GB data, 7 days, free for new users, payment card verified at checkout but never charged, data-only, one per person, free.
- **Bitrefill — UK Free eSIM Trial:** 1GB, 7 days, no card needed, no hidden fees, data-only, free; multi-network (Three, O2, Vodafone UK).
- **IQ Travel — Free eSIM Trial:** 500MB across Europe (incl. UK), 2 days, no card, no auto-renew, data-only, free.
- **Nomad — Free eSIM Trial:** 1GB, 3 days, new users, no card, 80 destinations incl. UK, hotspot supported, data-only, free (auto-activate 15 days after redeem if unused).
- **StayConnected365 — Free trial:** UK 500MB/7 days, $0 no card, no auto-renew, data-only, free; limited availability.
- **99 eSIM — UK Free eSIM:** 3GB, 3 days, free for new users, credit card for identity verification only (never charged), data-only, free.

### 4. Free SMS provider landscape (broader)

ASMS, SMSToMe, SMSOnline, GetSMS.uk, SMSZ, Cloakmobile, FreePhoneNum, VSIMPro, receive-smss.live, freephonenum.com, smsz. All free tiers are public/shared/disposable; private tiers paid (from ~$0.06–0.10).

### 5. Candidates rejected / unavailable at research time

- **CALA free eSIM (`calafly.net/free-esim`):** URL no longer resolves (404) → candidate rejected/unavailable for zero-cost UK eSIM with SMS.
- **Vodafone UK free SIM (`freesim.vodafone.co.uk`):** free SIM issued, but Pay as you go requires top-up to use; eSIM trial is the clean zero-cost route (no top-up needed to use).

## Classification summary

| Candidate | Feature | Zero-cost? | Private? | SMS? | eSIM? | Calls? | Verdict |
| --- | --- | --- | --- | --- | --- | --- | --- |
| ASMS free UK numbers | SMS (public/shared) | Yes | No (private = paid) | Yes | No (data? no) | No | Free public SMS available; private not free |
| ASMS private UK number | SMS (private/dedicated) | No ($0.80/code, $4.99 rental) | Yes | Yes | No | No | Paid; not zero-cost |
| SMSToMe UK | SMS (public) | Yes | No | Yes | No | No | Free public SMS |
| SMSOnline UK | SMS (public) | Yes | Private $0.10 | Yes | No | No | Free public; private paid |
| Fuse Mobile trial | eSIM data | Yes (7d) | n/a (data-only) | n/a (data-only) | Yes (data) | No (data-only) | **Genuinely free eSIM trial** |
| Vodafone UK trial | eSIM (Pay as you Go Plus) | Yes (£0, 7d) | n/a (trial) | Min/SMS 500/500 | Yes (eSIM) | Yes | **Genuinely free eSIM trial with number/minutes/SMS** (new-customer) |
| co:sim / Bitrefill / IQ / Nomad / StayConnected365 / 99esim | eSIM data | Yes (various) | n/a | n/a (data-only) | Yes | No (data-only) | Free data-only eSIM trials |

## Zero-cost capability matrix (as researched)

1. **Genuinely free private UK number with incoming SMS at zero cost:** NOT FOUND. Best genuine free option is public/shared (ASMS, SMSToome, SMSOnline, GetSMS.uk, SMSZ, Cloakmobile, VSIMPro). Dedicated/private numbers are paid (ASMS $0.80/code / $4.99 rental; SMSOnline $0.10; VSIMPro $0.06).
2. **Genuinely free UK eSIM (data) with zero payment:** FOUND — Fuse Mobile 7-day multi-network; co:sim; Bitrefill; IQ Travel; Nomad; StayConnected365; 99 eSIM; Vodafone UK 7-day trial (with minutes/SMS via PAYG Plus); travel eSIMs (Firsty, Roamless, GoMoWorld, GigSky, Eskimo, Yoho).
3. **Free UK eSIM with number + SMS + calls:** FOUND only via Vodafone UK network trial (free 7-day PAYG Plus eSIM: 50GB data, 500 min, 500 texts) and Fuse (data-only). Vodafone trial is carrier-issued eSIM with number; Fuse data-only (existing number retained).

## Rejected alternatives / open questions

- CALA free eSIM: unavailable (404).
- Vodafone free SIM: requires top-up for PAYG; not a pure zero-cost eSIM route.
- Free trials with payment-card verification (co:sim, 99 e SIM): card required but never charged — counts as zero cost for the free tier.
- No free UK eSIM offering calls + SMS beyond Vodafone trial at research time; travel eSIMs are data-only.

## Next research steps (Phase 2 — autonomous alternative discovery)

- Re-check availability of the free offers on subsequent sessions (offers expire).
- Investigate additional MVNOs / UK-only providers with free number or eSIM routes (e.g., Giffgaff, Lebara, Smarty, Hyperoptic?).
- Investigate official UK carrier APIs for programmatic SMS (e.g., Vodafone/Vodafone UK developer programmes, ASMS API paid tier for programmatic polling).
- Investigate Apple eSIM provisioning APIs (e.g., `CellularPlanManager` / carrier profiles) and what is permitted for a free-data eSIM flow.
- Validate whether Vodafone trial eligibility (new customer, UK resident, device in UK) is satisfiable for the user.

## Sources

1. <https://asms.ai/united-kingdom>
2. <https://asms.ai/free-phone-numbers>
3. <https://asms.ai/otp>
4. <https://asms.ai/numbers>
5. <https://www.vodafone.co.uk/sim-only/esim>
6. <https://www.vodafone.co.uk/help/sim/how-do-i-activate-and-set-up-my-new-sim>
7. <https://binaries.vodafone.co.uk/gbnnsauqav4t/46FjjluZ6iqfd7d0OcvCiX/af7b13abd16aad45fffd9bcb1179f9cf/network-trial-may-2026.pdf>
8. <https://www.vodafone.co.uk/cs/groups/configfiles/documents/document/network-trial-plan.pdf>
9. <https://www.vodafone.co.uk/newscentre/news/next-four-cities-join-esim-network-trial/
10. <https://www.vodafone.co.uk/newscentre/press-release/free-7-day-network-trial-festivals-summer/
11. <https://freesim.vodafone.co.uk/check-out-payasyougo-campaign
12. <https://www.fusemobile.co.uk/free-trial
13. <https://calafly.net/free-esim
14. <https://cosim.io/en/blog/free-esim-for-uk
15. <https://www.bitrefill.com/esims/free-esim-united-kingdom
16. <https://www.iqtravel.net/en-gb/free-trial
17. <https://cheapsimcard.com/nomad/
18. <https://stayconnected365.com/free-trial
19. <https://www.99esim.com/free-esim/united-kingdom
20. <https://vefru.com/free-esim-trial/
21. <https://smstome.com/country/united-kingdom
22. <https://www.smsonline.cloud/country/United%20Kingdom
23. <https://getsms.uk/
24. <https://www.smsz.net/free-numbers
25. <https://cloakmobile.com/gb
26. <https://freephonenum.com/gb
27. <https://vsimpro.com/virtual-number/uk
