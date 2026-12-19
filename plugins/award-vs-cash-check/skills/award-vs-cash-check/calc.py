#!/usr/bin/env python3
"""Award vs cash — two separate questions, all money in CAD, values in cents per SOURCE point.

cost   : what does one source point cost to earn via a fee-bearing reload channel?
         cost_per_reload = reload_fee + withdraw_fee * reload_amt / withdraw_amt + monthly_fee / reloads_per_month
         points_per_reload = (reload_amt + reload_fee) * earn_rate        # the fee is charged on the card too
         -> used to judge "is the reload channel still worth running?", NOT to judge a redemption.

redeem : is THIS ticket worth points, given points already in hand (acquisition cost is sunk)?
         value = (cash_fare - cash_ticket_earn - award_surcharges) / source_points
         source_points = miles / (1 + transfer_bonus) / transfer_ratio
         compare value with the points' best alternative use: cash-out floor and the keep-for-later target.
"""
import argparse
import math

EPS = 1e-9  # float slack so a value exactly on a threshold lands on the right side


def _floor4(cents):
    """Printed value per point: truncated to 4 decimals (same slack as EPS), never above the
    true value, so the printed number and the verdict always agree."""
    return math.floor(cents * 1e4 + 1e-5) / 1e4


def _ceil_cents(cad):
    """Printed threshold fare: the lowest whole-cent fare that reaches the tier."""
    return math.ceil(round(cad * 100, 6)) / 100


def _check(name, x, lo=None, hi=None, lo_open=False):
    """Reject non-finite and out-of-range inputs with a message that names the flag."""
    if not math.isfinite(x):
        raise ValueError(f"--{name} must be a finite number, got {x}")
    if lo is not None and (x <= lo if lo_open else x < lo):
        raise ValueError(f"--{name} must be {'>' if lo_open else '>='} {lo}, got {x}")
    if hi is not None and x > hi:
        raise ValueError(f"--{name} must be <= {hi}, got {x}")


def acq_cost(reload_fee=7.85, reload_amt=500.0, withdraw_fee=1.95, withdraw_amt=1000.0,
             monthly_fee=1.0, reloads_per_month=7.0, earn_rate=3.0):
    for name, x in (("reload-fee", reload_fee), ("withdraw-fee", withdraw_fee), ("monthly-fee", monthly_fee)):
        _check(name, x, lo=0)
    for name, x in (("reload-amt", reload_amt), ("withdraw-amt", withdraw_amt),
                    ("reloads-per-month", reloads_per_month), ("earn-rate", earn_rate)):
        _check(name, x, lo=0, lo_open=True)
    cost = reload_fee + withdraw_fee * reload_amt / withdraw_amt + monthly_fee / reloads_per_month
    pts = (reload_amt + reload_fee) * earn_rate
    return dict(cost_per_reload_cad=round(cost, 3), points_per_reload=round(pts, 2),
                cost_rate_pct=round(cost / reload_amt * 100, 3),
                acq_cents=round(cost / pts * 100, 4))


def evaluate(cash, surcharges, miles, ratio=1.0, bonus=0.0, earn=0.0,
             cashout=0.58, target=1.0, acq=None):
    for name, x in (("cash", cash), ("surcharges", surcharges), ("earn", earn)):
        _check(name, x, lo=0)
    _check("miles", miles, lo=1)
    _check("ratio", ratio, lo=0, lo_open=True)
    if math.isfinite(bonus) and bonus >= 1:
        raise ValueError(f"--bonus is a fraction (0.15 means 15%), got {bonus}")
    _check("bonus", bonus, lo=0)
    # cents per point: values above these are almost always a unit mistake (58 instead of 0.58)
    _check("cashout", cashout, lo=0, hi=5)
    _check("target", target, lo=0, hi=10, lo_open=True)
    if target < cashout:
        raise ValueError(f"--target ({target}) must not be below --cashout ({cashout})")
    if acq is not None:
        _check("acq", acq, lo=0, hi=10)
    pts = miles / (1 + bonus) / ratio
    value = (cash - earn - surcharges) / pts * 100
    verdict = ("REDEEM" if value >= target - EPS else
               "BORDERLINE — redeem only if no better use is coming" if value >= cashout - EPS else
               "PAY CASH, keep points")
    out = dict(source_points=round(pts), value_cents=_floor4(value),
               cashout_floor_cents=cashout, target_cents=target, verdict=verdict,
               breakeven_cash_fare=_ceil_cents(surcharges + earn + pts * cashout / 100),
               target_cash_fare=_ceil_cents(surcharges + earn + pts * target / 100))
    if acq is not None:  # informational only: profit on the points' original cost
        out["profit_vs_acq_cad"] = round((value - acq) * pts / 100, 2)
    return out


def demo():
    # acquisition: Ontario reload $7.85 per $500, withdraw $1.95 per $1,000, $1/month, 3x card
    c = acq_cost()
    assert abs(c["acq_cents"] - 0.5886) < 0.0005, c
    assert abs(acq_cost(reloads_per_month=1)["acq_cents"] - 0.6449) < 0.0005
    assert abs(acq_cost(withdraw_amt=500)["acq_cents"] - 0.6526) < 0.0005  # withdrawing every $500
    # redemption, per person YYZ<->HGH via HKG round trip (Cathay, 2026-10): 76,000 Asia Miles,
    # Avion->Asia Miles 1:1 +15%, taxes+surcharges ~CAD 720 (a 3-passenger charge split per person)
    a = evaluate(1500, 720, 76000, bonus=0.15, acq=c["acq_cents"])
    assert a["source_points"] == 66087 and abs(a["value_cents"] - 1.180) < 0.01, a
    assert a["verdict"] == "REDEEM" and a["profit_vs_acq_cad"] > 0, a
    b = evaluate(1200, 720, 76000, bonus=0.15)
    assert abs(b["value_cents"] - 0.726) < 0.01 and b["verdict"].startswith("BORDERLINE"), b
    d = evaluate(1000, 720, 76000, bonus=0.15)
    assert abs(d["value_cents"] - 0.424) < 0.01 and d["verdict"] == "PAY CASH, keep points", d
    assert abs(d["breakeven_cash_fare"] - 1103.3) < 1, d
    # printed threshold fares are the lowest fare that reaches the tier: entering them must reach it
    assert d["breakeven_cash_fare"] == 1103.31, d          # true breakeven 1103.3043...
    assert evaluate(1103.30, 720, 76000, bonus=0.15)["verdict"] == "PAY CASH, keep points"
    assert evaluate(d["breakeven_cash_fare"], 720, 76000, bonus=0.15)["verdict"].startswith("BORDERLINE")
    assert evaluate(d["target_cash_fare"], 720, 76000, bonus=0.15)["verdict"] == "REDEEM", d
    assert evaluate(1103.30, 720, 76000, bonus=0.15)["value_cents"] == 0.5799  # printed value agrees with verdict
    # exact thresholds must not flip on float error (115,000 miles at +15% = 100,000 source points)
    e = evaluate(2000, 1000, 115000, bonus=0.15)
    assert e["value_cents"] == 1.0 and e["verdict"] == "REDEEM", e
    f = evaluate(880, 300, 115000, bonus=0.15)
    assert f["value_cents"] == 0.58 and f["verdict"].startswith("BORDERLINE"), f
    # unit mistakes and impossible inputs are rejected with a clear message, not a traceback
    for bad in (dict(bonus=15), dict(cashout=58), dict(target=0.5), dict(miles=0), dict(miles=0.5),
                dict(ratio=0), dict(cash=float("nan")), dict(miles=float("inf")), dict(surcharges=-1)):
        args = dict(cash=1500, surcharges=720, miles=76000)
        args.update(bad)
        try:
            evaluate(**args)
        except ValueError:
            pass
        else:
            raise AssertionError(f"accepted bad input {bad}")
    for bad in (dict(reloads_per_month=0), dict(reload_amt=0), dict(withdraw_amt=0),
                dict(earn_rate=0), dict(reload_fee=-1), dict(monthly_fee=float("nan"))):
        try:
            acq_cost(**bad)
        except ValueError:
            pass
        else:
            raise AssertionError(f"accepted bad input {bad}")
    print("self-check ok")


if __name__ == "__main__":
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("--demo", action="store_true", help="run the self-check")
    sub = p.add_subparsers(dest="cmd")

    pc = sub.add_parser("cost", help="cost per source point of a fee-bearing reload channel")
    pc.add_argument("--reload-fee", type=float, default=7.85, help="fee+tax per reload, CAD (flat)")
    pc.add_argument("--reload-amt", type=float, default=500.0, help="amount per reload (store cap), CAD")
    pc.add_argument("--withdraw-fee", type=float, default=1.95, help="flat fee per withdrawal, CAD")
    pc.add_argument("--withdraw-amt", type=float, default=1000.0, help="amount taken out per withdrawal, CAD")
    pc.add_argument("--monthly-fee", type=float, default=1.0, help="account fee per month, CAD")
    pc.add_argument("--reloads-per-month", type=float, default=7.0)
    pc.add_argument("--earn-rate", type=float, default=3.0, help="card points per $ at the reload store")

    pr = sub.add_parser("redeem", help="is this award worth the points already in hand?")
    pr.add_argument("--cash", type=float, required=True, help="same-itinerary cash fare, CAD")
    pr.add_argument("--surcharges", type=float, required=True, help="award taxes + carrier surcharges, CAD")
    pr.add_argument("--miles", type=float, required=True, help="award miles required")
    pr.add_argument("--ratio", type=float, default=1.0, help="program miles per source point before bonus")
    pr.add_argument("--bonus", type=float, default=0.0, help="transfer bonus, e.g. 0.15")
    pr.add_argument("--earn", type=float, default=0.0, help="CAD value of points the CASH ticket would earn")
    pr.add_argument("--cashout", type=float, default=0.58, help="cash-out value of one source point, cents")
    pr.add_argument("--target", type=float, default=1.0, help="'keep for a better redemption' bar, cents")
    pr.add_argument("--acq", type=float, help="optional: acquisition cost, cents (report profit only)")

    a = p.parse_args()
    if a.demo or a.cmd is None:
        demo()
    else:
        try:
            if a.cmd == "cost":
                res = acq_cost(a.reload_fee, a.reload_amt, a.withdraw_fee, a.withdraw_amt, a.monthly_fee,
                               a.reloads_per_month, a.earn_rate)
            else:
                res = evaluate(a.cash, a.surcharges, a.miles, a.ratio, a.bonus, a.earn,
                               a.cashout, a.target, a.acq)
        except ValueError as err:
            p.error(str(err))
        for k, v in res.items():
            print(f"{k}: {v}")
