#!/usr/bin/env python3
"""Cheapest checkout — net cost of each buying route, ranked. All money in one currency (CAD).

Per route:
  goods    = price - instant                      # store / platform discounts taken at checkout
  base     = goods + taxable_fees                 # what HST is charged on
             (tax_on="before_instant": price + taxable_fees, when the checkout taxes the pre-coupon price)
  total    = base + tax + untaxed_fees + tip      # what the checkout asks you to pay
  gc_used  = min(total, gift-card face value)     # paid with discounted gift cards
  charged  = total - gc_used                      # paid with the card at checkout
  spend    = gc_used * (gc_cost / gc_face) + charged        # money actually spent on THIS order
  net      = spend - card_pct * spend             # card earns on gift-card purchase and on the rest
             - portal_pct * goods                 # cashback portal, on pre-tax goods only
             - points_per_dollar * goods * point_cents / 100
  out_of_pocket = gc_cost (all cards bought) + charged - card_pct * (that)
  leftover = gift-card face value not used by this order (kept as platform credit, not counted in net)

`card_on_giftcard: false` when the card does not earn on gift-card purchases.
Mark the plain no-tricks route with `"reference": true` to get a "saves vs reference" column.
A route with both a portal and gift cards gets a CONFLICT warning: most portals void cashback on
gift-card payment. Set `portal_allows_giftcard: true` only when the portal terms say otherwise.
"""
import argparse
import json
import sys


def evaluate(route, tax_rate=0.13, card_pct=0.0):
    r = dict(route)
    price = float(r["price"])
    instant = float(r.get("instant", 0))
    fees = float(r.get("taxable_fees", 0))
    untaxed = float(r.get("untaxed_fees", 0))
    tip = float(r.get("tip", 0))
    rate = float(r.get("tax_rate", tax_rate))
    cpct = float(r.get("card_pct", card_pct))
    goods = price - instant
    tax_base = (price + fees) if r.get("tax_on") == "before_instant" else (goods + fees)
    total = goods + fees + tax_base * rate + untaxed + tip

    cards = r.get("giftcards", [])
    face = sum(float(c["face"]) * int(c.get("count", 1)) for c in cards)
    cost = sum(float(c["cost"]) * int(c.get("count", 1)) for c in cards)
    ratio = cost / face if face else 1.0
    gc_used = min(total, face)
    charged = total - gc_used
    spend = gc_used * ratio + charged

    gc_earn = cpct if r.get("card_on_giftcard", True) else 0.0
    card_back = gc_earn * gc_used * ratio + cpct * charged
    portal_pct = float(r.get("portal_pct", 0))
    warnings = list(r.get("warnings", []))
    if portal_pct and cards and not r.get("portal_allows_giftcard"):
        warnings.append("CONFLICT: portal cashback is usually void when paying with gift cards — counted as 0")
        portal_pct = 0.0
    portal = portal_pct * goods
    points = float(r.get("points_per_dollar", 0)) * goods * float(r.get("point_cents", 0)) / 100
    net = spend - card_back - portal - points
    oop = cost + charged - (gc_earn * cost + cpct * charged)
    if instant and float(r.get("min_spend", 0)) > price:
        warnings.append(f"coupon needs ${r['min_spend']} before discount; price is ${price}")
    return dict(name=r["name"], checkout_total=round(total, 2), giftcard_used=round(gc_used, 2),
                charged_to_card=round(charged, 2), portal=round(portal, 2), points_value=round(points, 2),
                card_back=round(card_back, 2), net=round(net, 2), out_of_pocket=round(oop, 2),
                leftover_credit=round(face - gc_used, 2), steps=r.get("steps", ""), warnings=warnings,
                reference=bool(r.get("reference")))


def rank(cfg):
    rows = [evaluate(r, cfg.get("tax_rate", 0.13), cfg.get("card_pct", 0.0)) for r in cfg["routes"]]
    refs = [x for x in rows if x["reference"]]
    for x in rows:  # saving vs the plain reference route (mark one route "reference": true)
        x["saves_vs_reference"] = round(refs[0]["net"] - x["net"], 2) if refs else None
    return sorted(rows, key=lambda x: x["net"])


def table(rows):
    out = ["| # | route | checkout total | net cost | saves vs reference | out of pocket | leftover credit | notes |",
           "|---|---|---|---|---|---|---|---|"]
    for i, x in enumerate(rows, 1):
        sv = "reference" if x["reference"] else ("" if x["saves_vs_reference"] is None else f"{x['saves_vs_reference']:.2f}")
        out.append(f"| {i} | {x['name']} | {x['checkout_total']:.2f} | **{x['net']:.2f}** | {sv} | "
                   f"{x['out_of_pocket']:.2f} | {x['leftover_credit']:.2f} | {'; '.join(x['warnings'])} |")
    return "\n".join(out)


DEMO = {
    "tax_rate": 0.13, "card_pct": 0.02,
    "routes": [
        {"name": "Best Buy via Uber Eats + $40 targeted coupon + Uber GC 15% off (Amazon)",
         "price": 199, "instant": 40, "min_spend": 150, "taxable_fees": 8.49,
         "giftcards": [{"face": 200, "cost": 170}]},
        {"name": "bestbuy.ca via Rakuten 1%", "price": 249.99, "portal_pct": 0.01},
        {"name": "Amazon.ca via Aeroplan eStore 2 pts/$", "price": 239, "points_per_dollar": 2, "point_cents": 1.18},
        {"name": "Walmart.ca via Rakuten 10%", "price": 229, "portal_pct": 0.10},
        {"name": "Costco via Instacart (no membership)", "price": 214.99, "taxable_fees": 3.99 + 0.05 * 214.99},
        {"name": "bestbuy.ca plain (reference)", "price": 249.99, "reference": True},
    ],
}


def demo():
    nets = [x["net"] for x in rank(DEMO)]
    assert nets == sorted(nets)
    uber = rank(DEMO)[0]
    assert uber["name"].startswith("Best Buy via Uber"), uber
    assert abs(uber["checkout_total"] - 189.26) < 0.01 and abs(uber["net"] - 157.65) < 0.01, uber
    assert abs(uber["out_of_pocket"] - 166.60) < 0.01 and abs(uber["leftover_credit"] - 10.74) < 0.01, uber
    expect = {"Walmart.ca via Rakuten 10%": 230.69, "Costco via Instacart (no membership)": 254.40,
              "Amazon.ca via Aeroplan eStore 2 pts/$": 259.03, "bestbuy.ca via Rakuten 1%": 274.34,
              "bestbuy.ca plain (reference)": 276.84}
    for x in rank(DEMO)[1:]:
        assert abs(x["net"] - expect[x["name"]]) < 0.01, x
    assert abs(uber["saves_vs_reference"] - (276.84 - 157.65)) < 0.02, uber
    # tax charged on the pre-coupon price
    t = evaluate(dict(DEMO["routes"][0], tax_on="before_instant"), 0.13, 0.02)
    assert abs(t["checkout_total"] - 194.46) < 0.01, t
    # portal + gift cards -> conflict, portal counted as 0
    c = evaluate({"name": "x", "price": 100, "portal_pct": 0.1, "giftcards": [{"face": 50, "cost": 45}]}, 0.13, 0.02)
    assert c["portal"] == 0 and any("CONFLICT" in w for w in c["warnings"]), c
    # card that does not earn on gift-card purchases
    n = evaluate(dict(DEMO["routes"][0], card_on_giftcard=False), 0.13, 0.02)
    assert abs(n["net"] - 160.87) < 0.01, n
    print("self-check ok")


if __name__ == "__main__":
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("routes", nargs="?", help="JSON file: {tax_rate, card_pct, routes:[...]}; '-' for stdin")
    p.add_argument("--demo", action="store_true", help="run the self-check")
    p.add_argument("--json", action="store_true", help="print JSON instead of a markdown table")
    a = p.parse_args()
    if a.demo:
        demo()
        sys.exit(0)
    if not a.routes:
        p.error("give a routes JSON file, '-' for stdin, or --demo")
    cfg = json.load(sys.stdin if a.routes == "-" else open(a.routes, encoding="utf-8"))
    rows = rank(cfg)
    if a.json:
        print(json.dumps(rows, ensure_ascii=False, indent=1))
    else:
        print(table(rows))
        for x in rows:
            if x["steps"]:
                print(f"- {x['name']}: {x['steps']}")
