---
name: cheapest-checkout
description: Use when the user wants to buy a specific product and asks how to get it for the least money — "怎么买最划算", "哪里买最便宜", "能不能叠加折扣", "返利加礼品卡", "cheapest way to buy", "stack discounts" — or when any answer about a product's price will end with a buy recommendation, even if the request only says "调研价格", "查一下价格", "价格和评价", "值不值得买", "price research" — or when writing the buy tips / "how to buy" section for a price-watch alert or a product research doc. Covers Canada-based shopping: store channels including Uber Eats / DoorDash / Instacart storefronts and Costco without a membership, targeted coupons, cashback portals (Rakuten, Great Canadian Rebates, Aeroplan eStore, Blue Rewards), discounted gift cards, payment-card rewards, returns and price protection.
---

# Cheapest Checkout

## Overview

The cheapest route is rarely the lowest shelf price. It is the best **stack** of six layers — channel, promos, portal, discounted gift cards, payment card, after-purchase — minus the layers that cancel each other. The layers, conflict rules and formula live in [references/method.md](references/method.md). Read it before researching; it is the one source of the method.

Shelf prices are the easy part. What gets missed is the layers that don't sit on the store's own page: buying the same store's stock **through a delivery platform**, a **platform gift card** bought at a discount, and an account-specific coupon.

## Inputs

| Input | Default |
|---|---|
| Product + exact model | required. Match model, bundle and seller (first-party vs marketplace) across stores. |
| Province / tax | Ontario, HST 13% |
| Payment card rate | ask once if unknown; otherwise state the assumption (e.g. 2% flat). Whether it earns on gift-card purchases matters only if a route uses gift cards |
| Point values | the user's own valuations from context; never invent one |
| Memberships | Costco membership is **not** needed: price Costco via Instacart / Uber Eats |

Ask only for what blocks the ranking. Start researching with stated defaults rather than opening with a list of questions.

## Workflow

1. **Read** `references/method.md`.
2. **Collect prices per channel** (layer 1): first list who sells the exact model (method.md → "Find the sellers first"), always including the brand's own store and the platform storefronts. Use the calling repo's browsing rules (e.g. browser-use first); if a page can't be read, say so — don't guess a price. Delivery apps (Uber Eats, Instacart) often block automated browsing or need a delivery address and the user's account; then hand the user a short list of what to read in their app (item price, delivery and service fees, coupon and its minimum, gift-card offers) and mark those rows as assumptions until they report back. Start from the store's own price: a "platform deal" is often just the store's sale price.
3. **Collect each layer's current terms**: promos, portal rates, gift-card discounts and where they are sold, card offers. Record source and time for each. Rates in memory or earlier docs are leads to re-check, not facts.
4. **Build routes**: one choice per layer, applying the conflict table. Include the plain no-tricks route at the main store as a reference row (`"reference": true` in the routes JSON).
5. **Compute** with the calculator rather than by hand:
   `python3 calc.py routes.json` (markdown table) or `--json`. `python3 calc.py --demo` runs the self-check. The JSON fields are documented at the top of `calc.py`.
6. **Report** in the shape in method.md → Output.

## Quick reference

| Easy to miss | Do this |
|---|---|
| Same store inside Uber Eats / DoorDash / Instacart | price it; it can be cheaper than the store's own site |
| Costco, no membership | price it via Instacart / Uber Eats with fees; don't skip it |
| Gift card for the **platform** | an Uber gift card pays for Best Buy via Uber Eats |
| Leftover gift-card balance | report as credit; net cost counts only the part used |
| Portal on a platform order or gift-card payment | count 0 |
| One portal checked | compare every portal in method.md layer 3 for that store (Rakuten, Great Canadian Rebates, Aeroplan eStore, Blue Rewards) |
| Portal "up to X%" | use the category rate from the breakdown |
| Targeted coupon | add a row without it; the platform route may lose without it |
| Coupon and tax | check whether tax is on the pre- or post-coupon price; if unknown, rank on the worse |

## Common mistakes

- Skipping Costco for lack of a membership.
- Defaulting to one store (usually Amazon) when several sell at the same or similar price, and checking portals only for that store. A tie on shelf price is decided by portals and promos: check every portal for every tied store. Holiday portal boosts (e.g. Rakuten Walmart 2% → 15%) flip the ranking.
- Reusing the store and portal choice from an earlier doc on a similar product instead of rebuilding the routes.
- Applying a portal rate to an order placed in a delivery app or paid by gift card.
- Earning card rewards twice: on the gift-card purchase and again on the order paid with it.
- Earning portal or points on the tax-inclusive total.
- Comparing different models, bundles, or a marketplace seller against a first-party listing without saying so.
- Stating a portal rate or gift-card discount from memory as current.
- Claiming post-purchase price adjustments that the store doesn't offer (Amazon.ca has none; use return and rebuy).
