# O2b.1.2 · Business planning and trade

**Historical build.** These instructions, scene paths and test commands refer to the [archived prototype project](https://github.com/FatherNoTimeGames/Fantasy-life-sim/tree/archive/o2b1.3). For current development see [O2b.1.4](o2b14-build.md).

**Preserved for comparison with [continuing employment](o2b13-build.md).** [Run](https://github.com/FatherNoTimeGames/Fantasy-life-sim/blob/61430c255e99f3b112240c676ef25a1575667abb/README.md#o2b12--business-planning-and-trade-preserved) · [Design question and boundaries](o2-structure.md#o2b12-experiment) · [Preserved baseline](o2b1-build.md)

## Playtest

- Seed 2, **Next visit**. On day 1 Alys has seven loaves. Linn offers 8c against the local 6c. Alys sells five to Linn, one locally and keeps one. Use **Next** on Market to see the competing incentives. Step to supper. Tobin and Rowan both go hungry despite having tried to buy bread.
- **Next visit** again. Linn had mentioned buying seven loaves. Alys projected nine from that report and past orders. On day 4 Linn instead offers cheaper bread and sells three loaves. Alys retains eleven. Tobin protects local demand and stock despite an attractive grain bid. Can you explain both decisions from the observer?
- Seed 1, day 3 after dawn. Oren has seven grain and can make three. Local use plus reserve requires ten. His forecast adds two to today's target, so he offers a 9c shift. Follow the effect on Kit. Under **Person**, workers show visible work outcomes through the last work phase and the longest gap recorded at hiring.

## How it works

The [trade simulation](https://github.com/FatherNoTimeGames/Fantasy-life-sim/blob/61430c255e99f3b112240c676ef25a1575667abb/o2b12/hamlet.gd) reuses the six phases, generated residents, competition, production, gifts and supper from [O2](https://github.com/FatherNoTimeGames/Fantasy-life-sim/blob/61430c255e99f3b112240c676ef25a1575667abb/o2/hamlet.gd). Owner planning and the market change. The [observer](https://github.com/FatherNoTimeGames/Fantasy-life-sim/blob/61430c255e99f3b112240c676ef25a1575667abb/o2b12/observer.gd) preserves the character sheet. Next visit runs ordinary phases to the next market with Linn, pausing before supper. Next event also stops for visits. Journal entries distinguish local scarcity, affordability and export priority. The two Market pages show the latest plans, orders, completed sales and seller reasoning, including observer-only information about the destination.

**Provisional tuning.** Edit the [Economy resource](https://github.com/FatherNoTimeGames/Fantasy-life-sim/blob/61430c255e99f3b112240c676ef25a1575667abb/o2b12/economy.gd) on TradeObserver before starting a run. Prices remain 3c per grain and 6c per loaf locally. Wages start at 9c, rise 1c for low stocks and fall 1c when funds are tight. Solo output remains 2–3 before hunger and capacity limits. A helper adds two batch units on top of skill and applicable strength, also reflected in employer estimates. Earlier trials with smaller solo batches produced more hunger. The baker targets a ten-unit grain bin.

At dawn, each owner adds a reserve, smoothed local demand and a share of forecast exports rounded up over remaining market days. No export allowance precedes the first visit. Local estimates start at four and give new requests 30% weight, capping daily grain observations at six and including the baker's own meal. Past affordable orders carry forward with 50% smoothing. Owners blend those orders with Linn's latest intention, starting at 50% weight on the statement and adjusting by ten percentage points per disposition level. Opening a shift requires unmet target, capacity and funding. If local demand is covered, even a full extra batch must be able to cover wages at local margins. This is a rough screen, with no guarantee of a sale.

[Linn](https://github.com/FatherNoTimeGames/Fantasy-life-sim/blob/61430c255e99f3b112240c676ef25a1575667abb/o2b12/route.gd) starts with 100c and a 14-unit cart. Trips take three days including prehistory. On arrival the game settles the previous trip against a separately seeded outside market. Each good has demand from zero to twice its configured midpoint, sampled independently per trip. Sales consume available cargo. Remaining goods and cash persist. On low-demand trips each good has a 25% chance of an import opportunity. Linn can source up to four more units within budget and space, and may resell carried stock. Cheaper imports get first choice at one coin below local prices. Otherwise bids vary with outside demand. Grain settles before bread, so cash and space may constrain bread orders. Expected next purchases use observed demand and actual sales, bounded by cart size and estimated spending power.

For competing orders, the export premium, ambition and cash pressure compete with local preference, generosity and Security. The seller can protect stock from exports, draw down reserves, or favor Linn. The baker keeps one loaf for supper. Daily job matching remains unchanged. No continuing contracts, extra residents, simulated road movement, spoilage, laws or new relationship mechanics.

## Results

[Comparison script](https://github.com/FatherNoTimeGames/Fantasy-life-sim/blob/61430c255e99f3b112240c676ef25a1575667abb/tests/economy_runs.gd) · Godot 4.8 headless · seeds 1–500 for each version. Sample the same 90-day runs after days 7, 30 and 90. No choice uses the end date. Two prior days influence behavior but are excluded from these measurements. Each day has two worker-days and four meals. The final journal total includes prehistory.

| Version | Days | Paid | No opening | Declined all | Lost competition | Missed meals | Paid but hungry | Seeds with 7+ consecutive unpaid days | Seeds with a worker never paid |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| O2b.1.1 | 7 | 2,943 | 2,174 | 511 | 1,372 | 1,729 | 8 | 152 | 152 |
| O2b.1.2 | 7 | 4,707 | 892 | 391 | 1,010 | 526 | 49 | 19 | 19 |
| O2b.1.1 | 30 | 7,218 | 18,404 | 1,091 | 3,287 | 15,013 | 206 | 425 | 134 |
| O2b.1.2 | 30 | 20,005 | 3,662 | 1,619 | 4,714 | 2,142 | 117 | 118 | 0 |
| O2b.1.1 | 90 | 11,315 | 72,502 | 1,712 | 4,471 | 68,692 | 472 | 472 | 134 |
| O2b.1.2 | 90 | 59,186 | 11,928 | 4,649 | 14,237 | 6,624 | 246 | 270 | 0 |

| Version | Days | Local units sold | Exports grain / bread | Imports grain / bread | Owner-days below reserve | Mean farm / bakery cash change (c) | Mean absolute order error (units) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| O2b.1.1 | 7 | 19,888 | — | — | 2,991 | 12.93 / 1.11 | — |
| O2b.1.2 | 7 | 26,673 | 4,270 / 5,639 | 629 / 485 | 3,254 | 54.71 / 50.64 | 4.06 |
| O2b.1.1 | 30 | 65,269 | — | — | 11,122 | 27.45 / −12.87 | — |
| O2b.1.2 | 30 | 115,056 | 14,105 / 19,736 | 2,290 / 1,642 | 11,295 | 200.16 / 149.73 | 3.91 |
| O2b.1.1 | 90 | 163,696 | — | — | 40,094 | 30.01 / −15.08 | — |
| O2b.1.2 | 90 | 343,184 | 41,255 / 60,801 | 6,916 / 4,984 | 31,021 | 594.17 / 479.13 | 3.94 |

Order error compares the owner's estimate against the actual affordable order before seller allocation, excluding visits without a previous statement. Cash changes include household spending. They do not measure full profit. The comparison changes production, planning, pay and trade together, so it cannot isolate the effect of forecasts alone.

**Limits.** Trade improves access to work and food but increases early cases of paid workers missing supper. Over 90 days there were 1,613 seller decisions where exports took precedence and some affordable local requests went unmet. Cash accumulates because spending opportunities are narrow. Outside conditions lack persistent regional trends. This experiment does not establish a self-sustaining larger economy. In a seed 2 stress case with both external demand midpoints set to zero, paid shifts fell from 121 to 9 over 90 days. Review these risks before persistent employment.

## Verification

Run from the project root with Godot 4.8.

```sh
godot --headless -s tests/o2b12.gd
godot --headless -s tests/o2b12_ui.gd
godot --headless -s tests/economy_runs.gd
```

[Model checks](https://github.com/FatherNoTimeGames/Fantasy-life-sim/blob/61430c255e99f3b112240c676ef25a1575667abb/tests/o2b12.gd) cover changes in intention, hidden information, allocation, adverse prices, insufficient funds, limited capacity, low demand, prehistory, jump equivalence, employment totals and reconciled flows. Every phase checks local and external money and goods. [UI checks](https://github.com/FatherNoTimeGames/Fantasy-life-sim/blob/61430c255e99f3b112240c676ef25a1575667abb/tests/o2b12_ui.gd) cover four seeds, focus, pointer input, visit and event jumps, character sheets, journal, measured text fit and speed equivalence. All seven previous suites also passed. Physical Android and Steam Deck testing is outstanding.
