# car-ownership-cost

[简体中文](README.zh-CN.md)

Answers one question: **how much more would switching cars cost than keeping the one you have?** It covers Canada, with Ontario as the default. It counts money only; it does not judge how a car drives or tell you whether to buy, and it does not cover leasing.

## Install

Claude Code:

```text
/plugin marketplace add weiwei-tsao/my-skills-marketplace
/plugin install car-ownership-cost@my-skills
```

If you already added the marketplace, run `/plugin marketplace update` instead of the first line.

Codex, from an up-to-date checkout of this repository:

```bash
./install-codex-skills.sh --apply
```

The skill needs a tool that can read web pages. Without one, you have to supply the prices and rates yourself.

## Use

Ask in plain language. A model name, a listing link or a dealer quote is enough to start:

```text
How much more would a 2026 Mazda CX-5 cost over five years than keeping my current car?
```

To get the extra cost of switching, add your current car. Leave out what you don't know:

```text
Current car: <year, model, km>
Value today:
Insurance per year:
Fuel use and grade:
Expected maintenance over five years:
```

Without current-car details, you get only the new car's ownership cost and a note on what is missing.

| You can also give | Effect |
|---|---|
| Dealer price or finance rate | Used instead of published figures |
| Insurance quote for the new car | Replaces the default; usually the most useful thing to add |
| Different years, km or loan term | Replaces the defaults (5 years, 18,000 km/year, 60 months) |

You can add or correct any of these later and ask for a recalculation.

## What you get

1. A one-sentence summary: extra cost, main drivers, main uncertainty.
2. A cost table: price and tax minus resale, interest, insurance, fuel, maintenance, one-time costs.
3. Key uncertainties and what the built-in review found.
4. Every input with its source, date and type: Quote, Published, Estimated or Default.

## Reading the result

- **Defaults are placeholders.** With no insurance quote, the result is marked provisional.
- **Resale value is an estimate** based on today's used market, not a forecast.
- Check that the source links open and support the numbers before you rely on them.

## Privacy

The skill stores none of your data and is told not to put it in web searches. Keep real insurance and vehicle details out of public posts: the extra-cost figure alone can reveal your premium.

The full rules are in [references/model.md](skills/car-ownership-cost/references/model.md) (Chinese).
