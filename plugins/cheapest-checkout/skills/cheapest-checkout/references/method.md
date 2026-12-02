# Cheapest checkout — method

This file is the single source of the layers, the conflict rules and the formula. Callers such as a price-watch email read it directly, so keep it self-contained. It holds no live rates: every rate, coupon or gift-card discount is checked at use time, or comes from the caller's data.

## The six layers

Check them in this order. A route is one choice per layer.

**Find the sellers first.** Search the exact model number (Google / Google Shopping) to list who sells it new, then check each of those plus the stores below. A store that doesn't carry the model is recorded as "not sold" and dropped. A store that blocks automated reading (bot check, login, address) is recorded as "blocked" after one try and moved on from; it is not dropped from the answer.

**Every candidate store gets its own layers.** Any store whose price is within about 10% of the lowest gets layers 2–5 checked in full. A store above that is dropped only after a quick check of layer 2 (coupons, platform coupons) and layer 4 (discounted gift cards) shows nothing that could close the gap. Do not pick a store before its portals are checked: when shelf prices tie, the portal decides. Don't carry a store or portal choice over from an earlier doc on a similar product.

| # | Layer | Where to look (Canada) | Notes |
|---|---|---|---|
| 1 | **Channel** — where the order is placed | **The brand's own store** (e.g. sharkninja.ca, philips.ca) — for small appliances it often has a sitewide code and its own portal rate; Amazon.ca; Walmart.ca; Best Buy; Canadian Tire; Staples; Costco; **platform storefronts** in Uber Eats, DoorDash and Instacart (e.g. Best Buy in Uber Eats, Costco in Instacart). Which stores each app carries differs by app and city: search the store name in each app | Platform prices can be **lower** (Best Buy inside Uber Eats) or **higher** (Costco on Instacart is marked up over warehouse prices). **No Costco membership is not a reason to skip Costco**: Instacart and Uber Eats sell Costco items without a membership. Price the platform's price plus its delivery and service fees. |
| 2 | **Store and platform promos** | Sale price, coupon codes, Amazon "clip coupon", price match, store loyalty (CT Money, PC Optimum, Triangle), **targeted platform coupons** in the Uber Eats / DoorDash / Instacart app (e.g. $X off over $Y) | Targeted coupons differ per account: report them as "if your account shows it". Note the coupon's minimum spend and whether it is checked before or after the discount. Note the store sale's end date where the store shows it. |
| 3 | **Cashback portal** | **Check every portal below for each store**, then pick the best: cash back — **Rakuten.ca**, **Great Canadian Rebates** (greatcanadianrebates.ca; some stores pay a flat $ per order instead of a %); points — **Aeroplan eStore**, **Blue Rewards** (bluerewards.ca, formerly Air Miles; value its points at the user's own rate). Add a portal here only after checking that it serves Canada (TopCashback.ca redirects to the US site) | Pick **one** portal per order: clicking a second one overwrites tracking. Use the rate for the product's **category** in the store's cash-back breakdown, not the "up to X%" headline. Marketplace (third-party) items are usually excluded. Portals generally do **not** track orders placed inside Uber Eats / DoorDash / Instacart, store pickup orders on some stores, or gift-card payments. If the store page shows one store-wide rate and no category breakdown, use that rate. Always read the store's **Special Conditions** for exclusions (gift cards, parts and accessories, codes not listed on the portal). Rates change often (holiday boosts): read the portal page. |
| 4 | **Discounted gift cards** | The store's own or the **platform's** gift cards (Uber, DoorDash, Instacart, Best Buy, Amazon, …), discounted on Amazon.ca, Snaplii, the brand's own app, **cash back on eGift cards sold by portals** (e.g. Great Canadian Rebates sells Uber / Best Buy / Walmart eGift cards with a rebate), or grocery/pharmacy gift-card promos (bonus loyalty points instead of a discount) | Gift cards are not taxed. Paying with them usually **voids layer 3**. A gift card for the platform (Uber) can pay for an order from a store on that platform (Best Buy via Uber Eats). The leftover balance stays as credit: report it, don't count it as savings. |
| 5 | **Payment card** | The user's cards: base rate, category multipliers, Amex Offers or similar merchant offers | The card earns on the **amount it is charged**: on a gift-card route that is the gift-card purchase, not the order. Some cards exclude gift-card purchases. Value points at the caller's or user's stated rate; don't invent one. |
| 6 | **After the purchase** | Return window and who handles it; price protection (store policy or card benefit); return-and-rebuy if the price drops; manufacturer warranty and proof of purchase | Orders placed through a platform storefront may have a harder return or warranty path. Say so on that route. Amazon.ca has no post-purchase price adjustment; the fallback there is return and rebuy. |

## Conflicts

| Combination | Rule |
|---|---|
| Two portals (Rakuten + Aeroplan eStore) | One only. Take the higher value. |
| Portal + paying with gift cards | Usually no cashback. Compute both routes and keep the cheaper. |
| Portal + platform storefront order | Portal doesn't track. Count 0. |
| Price match + other coupons | Usually the match is the final price. |
| Store coupon + platform coupon | Read the checkout. Don't assume they stack. |
| Card rewards + gift-card route | Rewards on the gift-card purchase, not on the order. 0 if the card excludes gift cards. |

- **Conflicting figures for the same discount** (store banner says 10%, portal page says 15%): rank on the store's own figure and add the other as an optimistic row.
- **A coupon you can't test** (no cart, no login): mark "applies to this item: verify at checkout". Say why it is likely to apply (e.g. the product page shows no "not eligible" note while others do).
- **Account-specific layers** (a targeted coupon, an app-only price) get two rows: with and without them. A platform route usually loses to the store's own site once its fees are paid and no portal applies, so it often wins only because of the coupon or a discounted gift card.

## Formula

```
goods     = price − instant discounts (store, platform coupons)
tax       = 13% (Ontario HST) × (goods + taxable fees)        # use the pre-coupon price if the checkout taxes that
total     = goods + taxable fees + tax + untaxed fees + tip
gc_used   = min(total, gift-card face value)
spend     = gc_used × (gift-card cost ÷ face) + (total − gc_used)
net       = spend − card % × spend − portal % × goods − points per $ × goods × point value
```

- Portal and points are earned on **pre-tax goods after instant discounts** (after the coupon, before tax). Card rewards are earned on what the card is charged.
- A layer whose conflict rule says "count 0" is counted as 0.
- If the checkout's tax treatment of a coupon is unknown, compute both ways and rank on the higher number.
- `calc.py` in the skill folder implements this formula; prefer it over hand arithmetic.

## Output

Per product:

1. **One line**: the cheapest route, its net cost, and how much less it is than the plain list price at the main store.
2. **Ranked table**, lowest net cost first: route | checkout total | net cost | out of pocket | leftover credit | risks.
3. **Steps for the top route**, in order (e.g. "buy a $200 Uber gift card on Amazon.ca with the 2% card → open Uber Eats → Best Buy → apply the coupon → pay with Uber credit").
4. **Conflicts and assumptions** that changed the ranking (portal voided by gift cards, tax on the coupon, targeted coupon only on some accounts).
5. **Deadline**: the earliest end date among the top route's layers (sale, coupon, portal boost), and whether to buy now or wait (e.g. compare with a known historical low).
6. **Verify before ordering**: every rate and coupon in the top route, with where to check it.
7. **Not checked**: stores and layers that were blocked or skipped, so the reader knows what the ranking doesn't cover.
