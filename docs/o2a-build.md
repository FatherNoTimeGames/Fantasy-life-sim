# O2a · Competitive employment

**Historical build.** These instructions, scene paths and test commands refer to the [archived prototype project](https://github.com/FatherNoTimeGames/Fantasy-life-sim/tree/archive/o2b1.3). For current development see [O2b.1.4](o2b14-build.md).

**Implemented, playtest in progress.** The question is whether an observer can explain why two employers and two workers agree to a particular set of shifts, including refusals and fallback offers. [Agreed design](o2.md) · [Structure](o2-structure.md) · [Run and compare](https://github.com/FatherNoTimeGames/Fantasy-life-sim/blob/61430c255e99f3b112240c676ef25a1575667abb/README.md).

## Implemented slice

- [Hamlet](https://github.com/FatherNoTimeGames/Fantasy-life-sim/blob/61430c255e99f3b112240c676ef25a1575667abb/o2/hamlet.gd) stores residents and workplaces by stable numeric IDs. Occupation, preferences and shift assignments are distinct records. It runs on a seed, not frame time, and generates two days of history before the seven observed days. One seeded sibling pair is a simple existing tie, not yet a generated family biography.
- [Hiring rules](https://github.com/FatherNoTimeGames/Fantasy-life-sim/blob/61430c255e99f3b112240c676ef25a1575667abb/o2/hiring.gd) score willingness separately from employer preference. The worker compares pay (multiplied by savings need and hunger), kin, craft interest and ambition against the value of resting. Candidates with a nonpositive net score decline. Owners rank only willing applicants.
- Each applicant communicates a skill claim. Under savings/hunger pressure, ambition and dishonesty can cause a one-level exaggeration. An initial estimate blends the default skill prior of 2 with the claim, using the owner's disposition and expertise and the applicant's charisma and persuasion. Expertise reduces reliance on the claim in this slice; whether it improves accuracy sufficiently remains a playtest question. A farm lifting demonstration contributes an observable strength bonus. Prototype attributes are integer scores; there is no full conversational or physical demonstration system.
- Employer evidence is sparse and directional. Completed comparable contributions update that employer's count and average, with a link to the latest event. The estimate blends that work evidence with the initial estimate, avoiding double-counting strength. Actual skill, hidden honesty and hunger are not inputs to employer scoring. Capped output from limited grain is not treated as a firm ability measurement. Uncertainty decreases with comparable experience and matters more when supplies or funds are tight. Kin contributes separately; affection and personal reliability are deferred.
- Employers propose in ranked order, applicants keep the preferred offer, and rejected employers try the next willing candidate. Exact score ties rotate by day. Both sides are autonomous within this local pool. No forced match or double assignment. The exclusive work phase reserves pay, time and productive capacity together; wages and material inputs are checked on commitment and spent on completion. No other phase can spend the reservation. General interruption/release logic is not needed in this closed prototype and remains deferred.
- Grain, bread, cash and meals reconcile after each phase. Owners produce alone when unstaffed. Farmers may sell grain to the bakery; the bakery retains its own meal and sells to residents in rotating order. Owners may share spare loaves. The economy is deliberately closed, with fixed prices (6c per loaf, 3c per grain), finite initial money and wages of 5–7c. Gifts are actual transfers but do not yet evolve affection or create repayable favors in O2a.
- Append dated events with actor IDs, facts and quantity arguments. [Observer](https://github.com/FatherNoTimeGames/Fantasy-life-sim/blob/61430c255e99f3b112240c676ef25a1575667abb/o2/observer.gd) formats the visible journal page and shows applications, scores, ranked alternatives, final assignments and proposal sequence. Historical hire events retain their own scores, not future beliefs. Observer selections and speed do not change decisions. No global candidate or per-frame AI scan.

**Provisional tuning.** Scores, rest value, tie policy, supply targets, initial stock/coin ranges, physical bonuses, skill and persuasion ranges and estimate weights are deliberately simple. The observed average measures contribution rather than pure skill; someone hungry may underperform without the employer knowing why. O2b will distinguish evidence of competence from judgments of commitment and honesty.

## Test cases

| Seed | Visible day | What to inspect |
| --- | --- | --- |
| 2 (default) | 1–2 | Tobin and Alys have two willing applicants. On day 2 both rank Rowan first; Rowan prefers the farm, so Alys offers Mara the bakery shift. |
| 1783 | 1, 4 | Day 1 Bren declines both offers; Edra gets both proposals and chooses Alys. Day 4 both employers want Edra; she prefers the farm, so Bren gets the bakery. |
| 1 | 1, later | Oren picks Kit over Rowan on day 1. Multiple later days have no openings; inspect the distinction between rejection and missing demand. |

## Verification

Godot 4.8 headless:

```sh
godot --headless -s tests/o2a.gd
godot --headless -s tests/o2a_ui.gd
godot --headless -s tests/week.gd
godot --headless -s tests/ui.gd
```

The first test runs 500 seeds with normal hiring, duplicate runs with reversed person storage order, and an alternate neutral employer ranking. It verifies repeatability, acceptance of willing applicants only, once-per-shift settlements, claim/knowledge separation, meal and stock conservation, and conflict resolution. The UI test checks all four residents, four seeds, both decision/person views, paging, focus, mouse input, seed loading and clock equivalence. Both O1 regression suites still pass. Device controls, rendering and touch ergonomics have not yet been playtested on the tablet or Deck.

### Labor and economy findings

500 seeds × seven visible days = 3,500 days / 7,000 worker-days in each mode. Neutral ranking sets all employer scores to zero and rotates ties (including during prehistory); worker preferences, generation and economic rules stay the same. Later stocks and openings diverge because who works changes outputs. It is not a pure single-memory counterfactual.

| Measurement | Normal | Neutral |
| --- | ---: | ---: |
| Days with zero / one / two vacancies | 1,159 / 1,707 / 634 | 994 / 1,714 / 792 |
| Vacancies with both workers willing | 2,626 | 2,989 |
| Paid worker-days | 2,893 | 3,219 |
| Worker-days with no vacancies | 2,318 | 1,988 |
| Worker-days declined all available work | 257 | 229 |
| Worker-days willing but not hired | 1,532 | 1,564 |
| Displaced/declined employer proposals | 366 | 765 |
| Repeat workplace hires (since prior employed day in visible week) | 1,479 | 1,326 |
| Seeds where both workers were hired at least once | 341 | 433 |
| Seeds with a worker jobless all seven visible days | 159 | 67 |
| Missed meals (all residents, including two prior days) | 1,739 | 1,537 |

**Finding, not a balance target.** The model produces numerous contests, refusals and fallback offers. But both insufficient demand and repeated selection of the same laborer are important. Neutral ranking reduces week-long exclusion without eliminating it; it also changes production and future vacancies. A job can pay less than one loaf. The closed economy is not a sustainable world model. Review these patterns with the user before increasing population or adding persistent reputation effects. Do not interpret all unemployment as favoritism or tune toward guaranteed full employment.

## Next gate

[O2b.1](o2b1-build.md) has since been implemented. This page preserves the O2a results.

After playtest, review prolonged exclusion and whether a newcomer has a believable opportunity to build evidence. O2b plans include [directional affection, trust and familiarity](simulation.md#relationships-over-time), favors, evolving beliefs about honesty, turning points and ambition changes, and a pre-hire snapshot for a specific-memory counterfactual. The normal O2a evidence and kin weights are useful starting points, not approved final values. O2.5 remains a separate architecture and scaling check before connecting settlements. No engine extensions, combat, magic, movement, persistent saves or final UI style are added here.
