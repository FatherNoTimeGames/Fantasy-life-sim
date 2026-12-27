# O2b.1.3 · Continuing employment

**Historical build.** These instructions, scene paths and test commands refer to the [archived prototype project](https://github.com/FatherNoTimeGames/Fantasy-life-sim/tree/archive/o2b1.3). For current development see [O2b.1.4](o2b14-build.md).

**Accepted for this iteration.** [Run](https://github.com/FatherNoTimeGames/Fantasy-life-sim/blob/61430c255e99f3b112240c676ef25a1575667abb/README.md#o2b13--continuing-employment-default) · [Confirmed design](o2-structure.md#o2b13-continuing-employment) · [Daily hiring baseline](o2b12-build.md)

Can a job survive ordinary fluctuations and still change for reasons an observer can explain? Before expanding, try predicting one choice from the information on screen. Check who gets work after a job changes hands.

## Playtest

- **Seed 37, day 1.** Follow Bren. Step twice and compare the offer with his existing job under Decision. Oren pays 11c a shift and needs help more often. Bren strongly dislikes farm work. He has a family tie to Nell and feels neutral about baking. Her 9c offer scores 4.50 against 2.76 for staying plus 1.50 to change jobs. Step again and check Jobs for the reserved start. He still works for Oren today. On day 2 he starts at the bakery. On day 3 he can take a casual farm shift while keeping the bakery job.
- **Seed 2, Mara.** Her variable agreement with Tobin began before day 1. She earns nothing on day 2. At dawn on day 4, steady demand, cash reserves and her desire for security support guaranteed pay. With Observation Days set to 14, inspect day 8 after work. She receives 10c without producing a batch. At 90 days, see why the agreement ends on day 47.
- **Seed 119, day 6.** Fen needs help immediately. Bren takes 12c per shift and breaks his notice obligation to Iven. Check who fills the bakery vacancy the following day.
- **Long runs.** Seed 33 shows a mutually agreed unpaid pause on day 8. Seed 32 shows an 11c shortfall on day 71 and repayment the following dawn. Next event stops on agreement changes and shortfalls. Use Jobs to review the selected person's history after a jump.

## How to read the experiment

[The hamlet](https://github.com/FatherNoTimeGames/Fantasy-life-sim/blob/61430c255e99f3b112240c676ef25a1575667abb/o2b13/hamlet.gd) retains the trade observer's production, food, route and six daily phases. It checks existing commitments before opening positions. A workplace can have one incumbent or a reserved future hire. A worker can hold one continuing job, with a casual shift elsewhere on a free variable or suspended day. Work and pay are separate facts. Jobs shows both, along with any wages still owed. Its history includes prior days. The work totals cover visible days only.

**Provisional tuning.** The [Employment resource](https://github.com/FatherNoTimeGames/Fantasy-life-sim/blob/61430c255e99f3b112240c676ef25a1575667abb/o2b13/terms.gd) exposes the review interval, quiet days, poor shifts, confidence, demand, reserves, notice, waiting time and cost of switching. The rolling estimate starts at 50% and gives today's funded need a quarter of the weight. It uses the same base wage and supply test as the trade scene. An employer may therefore leave a guaranteed worker idle even when using already-paid labor could have been worthwhile.

Offers reflect recent demand, output estimates, risk, disposition, ambition and reserves. Skill and recruitment premiums can offset the initial discount for guaranteed work. Repeated weak comparable output can limit a candidate to a trial shift. A strong newcomer can qualify immediately. Employers rank willing applicants using the existing hiring rules. Direct approaches draw on experience, kinship or employer ambition and still compete with public applicants.

Workers weigh expected daily pay using hunger and savings pressure, then add security and the value of free days. Family, interest, ambition and the cost of giving up rest apply on workdays. A casual shift is evaluated for today. A continuing offer must also beat the existing job plus a switching cost, reduced by unpaid wages. The estimates use local staffing history as a shared proxy. Family obligations beyond kin preference, personal forecasts and bargaining remain deferred.

Review normally occurs every five days or sooner after significant pressure. Giving notice preserves existing terms until the stated dawn. A worker can obtain an early release, wait, decline or breach. Strong demand and adequate funds can support a request for security. A cash shortage can lead to replacement terms, a temporary pause by agreement or separation. Another pause requires a fully paid day first. [Payroll](https://github.com/FatherNoTimeGames/Fantasy-life-sim/blob/61430c255e99f3b112240c676ef25a1575667abb/o2b13/payroll.gd) records each employer and worker separately. At dawn, repayment uses available funds above one loaf's price. Exit never cancels a balance. Enforcement and reputation effects remain deferred.

## Results

Godot 4.8 headless, seeds 1–500, two prior days, default settings. Each cell with an arrow compares O2b.1.2 → O2b.1.3. Each horizon samples the same 90-day runs. Both models generate the same residents and route seeds and apply their own rules during prehistory.

| Measure | Day 7 | Day 30 | Day 90 |
| --- | ---: | ---: | ---: |
| Worked shifts | 4,707 → 4,772 | 20,005 → 20,355 | 59,186 → 60,239 |
| Worker-days with current pay | 4,707 → 4,862 | 20,005 → 23,158 | 59,186 → 71,722 |
| Wages received including repayments, coins | 43,319 → 46,528 | 184,280 → 222,889 | 544,694 → 692,583 |
| Runs with a seven-day gap in current pay | 19 → 12 | 118 → 77 | 270 → 180 |
| Runs where someone never worked | 19 → 12 | 0 → 0 | 0 → 0 |
| Missed meals across all residents | 526 → 527 | 2,142 → 1,575 | 6,624 → 4,023 |
| Owners below starting cash, out of 1,000 | 33 → 40 | 8 → 8 | 4 → 12 |
| Openings with competing applicants | 4,005 → 631 | 16,708 → 1,427 | 48,946 → 3,403 |
| First shifts with unfamiliar employers | 362 → 233 | 456 → 312 | 478 → 380 |

An unfamiliar pair had no shared shift in prehistory. By day 90, 380 of 1,012 such pairs worked together (37.5%), down from 478 of 940 (50.9%). Everyone worked somewhere by day 30. These four residents cannot establish how a new arrival would fare. Owner cash changes include household purchases and exclude inventory value. Combined owner cash still grew by 428,175c versus 536,648c previously.

| Continuing jobs only | Day 7 | Day 30 | Day 90 |
| --- | ---: | ---: | ---: |
| Active agreements at close | 758 | 737 | 736 |
| Starts during observation | 417 | 620 | 1,142 |
| Endings during observation | 95 | 319 | 842 |
| Endings for another offer | 44 | 81 | 110 |
| Mean completed duration, days | 4.3 | 12.5 | 28.3 |
| Mean age of active jobs, days | 6.9 | 25.6 | 59.0 |
| Guaranteed idle days | 90 | 2,803 | 11,485 |
| Variable idle days without side work | 1,083 | 3,645 | 9,113 |
| Unpaid wages remaining, coins | 0 | 3 | 29 |

Duration includes prior days. By day 90 there were 709 mutual releases, 131 completed notices and two breaches. Of 44c in shortfalls, 15c was repaid. Two guaranteed idle days received no current pay. A repayment by itself does not reset a gap in current pay.

**Open question.** Most of the gain in paid days came from guaranteed downtime. Do the jobs feel dependable while leaving believable opportunities to switch employers? Check the first-shift decline and the cost to employers before adjusting rates, adding residents or proceeding to O2b.2.

## Verification

Run from the project root.

```sh
godot --headless -s tests/o2b13.gd
godot --headless -s tests/o2b13_ui.gd
godot --headless -s tests/employment_runs.gd
```

[Model tests](https://github.com/FatherNoTimeGames/Fantasy-life-sim/blob/61430c255e99f3b112240c676ef25a1575667abb/tests/o2b13.gd) cover need, notice, release, breach, side work, partial payment, repayment after separation and deterministic replay through a demand shock. [UI tests](https://github.com/FatherNoTimeGames/Fantasy-life-sim/blob/61430c255e99f3b112240c676ef25a1575667abb/tests/o2b13_ui.gd) exercise focus, pointer input, five tabs, label fit, speeds and event jumps. [Matched runs](https://github.com/FatherNoTimeGames/Fantasy-life-sim/blob/61430c255e99f3b112240c676ef25a1575667abb/tests/employment_runs.gd) reconcile daily outcomes. Every phase checks balances, goods and employment constraints. Physical Android tablet and Steam Deck testing remains open.
