# Source register and verification notes

Verified on **10 December 2026** from the development environment. All endpoints are public, HTTPS and were exercised without accounts, payment or circumvention of access controls.

The app performs these queries **live at search time**. Nothing below is bundled as sample inventory, and observed examples are recorded only as evidence of the integration, not as a promise of current stock.

## Live inventory sources

### 1. NumbersMarket — `numbersmarket.co.uk`

- Platform: Shopify storefront.
- Endpoint used: `GET https://numbersmarket.co.uk/search/suggest.json?q=<query>&resources[type]=product&resources[limit]=<n>`
- Response: JSON product search results with `title`, `price`, `url`, `available`, `vendor`, `tags`.
- App mapping: a title that normalises to a UK mobile (for example `07884177777`) becomes an individual number offer; other titles become product-level offers (number and availability confirmed with the provider).
- eSIM status in app: **eSIM advertised by provider** (provider claim; confirm for the exact number at checkout).
- Observed during verification: query `777` returned product `07884177777`, price `1595.00`, vendor `Vodafone`, available `true`, URL `/products/07884177777-vodafone-vip-gold-number`.
- Notes: public storefront search endpoint. `/products.json` responded HTTP 429 during testing, so the app does not use bulk product enumeration. No scraping of customer or order data.

### 2. GoldNumbers4You — `goldnumbers4you.co.uk`

- Platform: Shopify storefront.
- Endpoint used: same public suggest endpoint:
  `GET https://goldnumbers4you.co.uk/search/suggest.json?q=<query>&resources[type]=product&resources[limit]=<n>`
- App mapping: product-level listings (titles are package names, not single numbers) are shown with the published price and a clear "confirm exact number with provider" note. No number is invented or inferred.
- eSIM status in app: **Physical SIM reported by provider** (listings describe physical SIM cards).
- Portability: provider asks buyers to confirm PAC availability via chat; the app repeats that limitation.
- Observed during verification: live products at prices such as `12.99`, `14.99`, `6.99`, available `true`. Exact numbers are disclosed on the product page, so the app links there.

### 3. 1pMobile Gold Numbers — `www.1pmobile.com/gold-numbers`

- Endpoint used: `POST https://www.1pmobile.com/gold-numbers` with form field `search=<three or more digits>`.
- Response: HTML search results. Price tiers appear as headings such as `Gold+ numbers - &pound;100`; listings appear as basket links such as `basket?gn=1560053` containing the number split by `<br>`.
- Parsed fields: UK mobile number, tier price, basket URL, pattern tags. Only valid `07` + 9-digit numbers are accepted.
- eSIM status in app: **Check eSIM with provider** (1pMobile sells eSIMs, but Gold-number/eSIM compatibility is not assumed).
- Observed during verification: query `777` returned `07962<br>848777` at `£100` with basket link `basket?gn=1560053`.
- Notes: `robots.txt` permits crawling the gold-numbers path. The app performs one POST per user search and does not bulk crawl. Basket links open 1pMobile's official checkout page.

## Destination-network guidance (not an inventory source)

### Lyca Mobile

The app does **not** claim Lyca sells VIP numbers. It links to Lyca's official guidance for porting and eSIM:

- `https://www.lycamobile.co.uk/en/help/how-to-transfer-your-number`
- `https://lycamobile.co.uk/en/help/transfer-your-number/`
- `https://www.lycamobile.co.uk/en/esim`
- `https://lycamobile.co.uk/esim/how-do-i-activate-my-esim/`

Automated GET requests to these Lyca pages can return HTTP 403 because of bot protection. The Evidence screen reports that as "blocked automated checks", not as a provider outage; links are meant to be opened in Safari. The companion Lyca Connect app declares the `lycaconnect` URL scheme, allowing a hand-off.

### Ofcom

- `https://www.ofcom.org.uk/phones-and-broadband/switching-provider/switching-mobile-phone-provider` (HTTP 200 during verification)
- Used for the PAC process: text `PAC` to `65075`; PAC valid for 30 days.

## Provider links opened by the app

- NumbersMarket product URLs as returned by its storefront.
- GoldNumbers4You product URLs as returned by its storefront.
- 1pMobile `https://www.1pmobile.com/basket?gn=<id>` links as returned by its official search.

## Data honesty rules implemented

1. Every offer carries `sourceId`, `sourceName`, `listingURL` and `fetchedAt`; there is no bundled offer array.
2. Source failure is surfaced per source; failed sources contribute zero offers. No cached or sample fallback is used in the UI.
3. Availability is exactly the provider's flag. If the provider omits it, the app shows "Availability unconfirmed" rather than assuming availability.
4. eSIM and portability are attributed provider claims, never tests performed by the app.
5. Price is the provider's published listing price. The app does not add fees, estimates or "from" reinterpretations.
6. Search history and saved offers are device-local; there is no telemetry and no account.

## Rate and compliance posture

- One request per source per user-initiated search, plus a 5-minute in-memory cache in the app.
- No authentication, no cookies, no CAPTCHA bypass, no headless-browser scraping.
- Only public search-result pages/endpoints are used.
- Provider terms and `robots.txt` should be re-checked before any distribution beyond personal use.

## Delivery-time re-verification (10 December 2026, ~13:15 UTC)

A fresh search was executed immediately before final delivery:

- NumbersMarket suggest for `777` returned HTTP 200 with `07884177777` (£1,595, Vodafone, available) and `07851977777` (£795, O2, available) among the results.
- GoldNumbers4You suggest returned HTTP 200 with live products at `£12.99` and `£14.99`, available.
- 1pMobile POST search for `777` returned HTTP 200 with 12 basket-linked numbers: three in the `Gold+ numbers - £100` tier (first: `07962 848777`, `basket?gn=1560053`) and nine in the `Gold numbers - £50` tier.
- The 1pMobile page now begins with a generic intro heading containing "from £10". The parser was hardened to set tier prices only from headings containing "Gold", so intro copy can never be mistaken for a listing price. A regression test (`testGenericHeadingDoesNotSetTierPrice`) covers this.

These observations document integration health at delivery; they are not inventory guarantees.

## Maintenance checklist

- Re-run the in-app Evidence checks and one live search per source after provider redesigns.
- Re-verify the 1pMobile HTML selectors (`h2` price tiers, `basket?gn=` links) whenever parsing yields zero results.
- Re-verify Shopify suggest keys if product JSON changes.
- Keep `ProviderRegistry.verifiedOn` and this document in sync.
