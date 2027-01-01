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

### Reuse your current-car details

To avoid typing them each time, save them as a vehicle profile. The suggested place is `~/.car-ownership-cost/profile.md`, which is read automatically to fill in whatever current-car details you leave out. You can also name another file or paste the contents, and the default file is then not read. To skip the profile, say "don't use my profile". Example (invented data):

```text
Updated: 2026-12-29
Car: 2017 Norvik Sella
Current km: 150,000
Value today: 14,000 (dealer trade-in estimate)
Value at the end: 6,000 (5 more years at 18,000 km/year)
Insurance per year: 2,200 (renewed 2026-09-15)
Fuel use and grade: 8.9 L/100 km, regular
Maintenance over the period: 8,500 (5 years at 18,000 km/year)
Loan still owed: none
```

- What you say this time wins over the profile; the other items still come from it. If you name a different current car, the profile is not used.
- Old figures are still used, with their date shown. Value at the end and maintenance must state the years and km they are based on: if that is missing or differs from this analysis, they are not used.
- Figures that were looked up or estimated are saved with their type, source link, lookup date and conditions, for example `Value at the end: 5,865 (5 more years at 18,000 km/year; Estimated, weak data: previous generation, only 3 listings; https://usedcars.example/on/norvik-sella?year=2012, looked up 2026-12-28)`. Figures you supply yourself need no source. If the page can no longer be opened, the figure is still used, and the report says it could not be verified this time. If the page now disagrees with the profile, the main result still uses the profile figure and the report shows the difference.
- Items that use a default are saved as "use model default", so later runs use the default of that time. Mark a budget you set yourself, for example `Maintenance over the period: 9,600 (5 years at 18,000 km/year; my own budget)`, and the default does not replace it.
- The skill creates or updates a profile only when you ask it to.

| You can also give | Effect |
|---|---|
| Dealer price or finance rate | Used instead of published figures |
| Insurance quote for the new car | Replaces the default; usually the most useful thing to add |
| Different years, km or loan term | Replaces the defaults (5 years, 18,000 km/year, 60 months) |

You can add or correct any of these later and ask for a recalculation.

## What you get

1. A one-sentence summary: extra cost, main drivers, main uncertainty.
2. A cost table: price and tax minus resale, interest, insurance, fuel, maintenance, one-time costs. Up to two charts follow: what one car's cost is made of, or, with a current car or several candidates, a comparison plus where the difference comes from or the scenario ranges. They use the environment's own chart tool when there is one and plain text otherwise. Say "no charts" to leave them out.
3. A plain-language reading: the main reasons, what financing and discounts really do to the cost, and which conclusions hold up.
4. Key uncertainties and what the built-in review found.
5. Every input with its source, date and type: Quote, Published, Estimated or Default.

## Reading the result

- **If you still owe money on the current car, or want to roll that debt into the new loan**, the normal trade-in calculation does not apply as is. The skill first asks for the payoff amount, the trade-in value, the amount actually financed, and the new loan's rate and term. It says so when a case is outside the model.
- **Defaults are placeholders.** With no insurance quote for the new car, the result is marked provisional.
- **Without your current car's insurance cost, you do not get the full extra cost**, only the difference excluding insurance. Add the insurance cost and ask for a recalculation.
- **Resale value is an estimate** based on today's used market, not a forecast.
- Check that the source links open and support the numbers before you rely on them.

## Privacy

The skill stores none of your data unless you ask it to create or update a vehicle profile, and it is told not to put your data in web searches. A profile stays on your own computer: keep it out of code repositories, and leave out names, plates, VINs, addresses and policy numbers. Keep real insurance and vehicle details out of public posts: the extra-cost figure alone can reveal your premium.

The full rules are in [references/model.md](skills/car-ownership-cost/references/model.md) (Chinese).
