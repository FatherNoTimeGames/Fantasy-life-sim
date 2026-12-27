# O2b.2a · Relationships

**Implemented, pending playtest.** Can you explain why two people see each other differently and predict a choice that one of those opinions influences? The [agreed design](o2-structure.md#o2b2-relationships-and-memories) and [architecture review](o2b2a-review.md) remain the scope. This iteration keeps four residents, two workplaces and the existing merchant. No new profession, player control or combat.

## Try it

Use [the default observer](../README.md#o2b2a--relationships-default). Select a resident and open Relationships. Choose a Known or Noticed entry. Read the two directions of affection, trust and familiarity together. The dated cause list points to actual journal event numbers. Follow person changes the observed character even when the entry uses an unnamed description. It changes no knowledge.

- **Seed 16, Day 4.** Pause in Applications after stepping twice from dawn. Alys compares Rowan and Mara for bakery work. Rowan's practical employer score is −0.41 before personal preference and Mara's is +0.14. With affection, Rowan's score is 1.53 and Mara's 0.46. Advance Hiring to see Alys choose Rowan; the frozen offer comparison shows Mara without affection. Inspect both relationships and work records.
- **Seed 1, Day 1.** Oren prefers Kit to Rowan. Removing affection used in ranking the existing offers leaves the same match. Other evidence and kin preference still matter.
- **Seed 73, Day 9.** Set Observation Days to at least 14 in the scene inspector. Fen reviews Sera's work at dawn and retains her despite expected daily output value of 7.65c against 8.72c wages. The practical score is −1.17, personal contribution +1.42, and total +0.25. Sera independently prefers to stay. Jobs and Journal show the review. The worker's attendance is reliable despite low output.

These are reproducible examples in the default settings, rather than prescribed events. Try other seeds. Under Relationship Settings, turn Affection Weight to 0 to compare two complete runs; this changes the world during prehistory, too. Restore 6 for the default. The in-run Decision tab comparison holds offers fixed and omits affection in matching only. It is diagnostic and does not replay memory or alter the world.

## Playtest findings

**Seed 16.** The current motivation generator independently samples activity-specific interests and general preferences. Mara's generated Farm-specific interest is −3 and her Physical preference is +1, yielding overall Farm interest −2. Alys has Outdoors +2 and Farm-specific +1 (overall +3), Indoors −2 (overall Bakery −2). Their fixed roles are a prototype constraint. See [starting roles and generated history](simulation.md#generated-life-history-and-simulated-prehistory) for the agreed longer-term direction.

At the end of day 4, Alys's attendance observations of Rowan and Rowan's timely payment observations of Alys each comprise four successes and no failures. The displayed interpersonal trust formula is 100 × (good − bad) / (good + bad + 3), so both show 57.14. After their fifth shift on day 7 both show 62.5. The records are directional, but the displayed general trust summary currently weights these successes identically. Their trait-informed attendance and payment predictions differ (94.86% and 98.07% at day 4). Personality does not yet change the trust-evidence weight for an equivalent fulfilled commitment. Consider that distinction in the next memory-design review; do not introduce artificial differences simply to force asymmetry.

Rowan works casual bakery shifts on Prior 2 and days 2–4 and 7. On day 4 Alys has sufficient reserves, but her estimated offer confidence (3.197) is below the provisional 3.25 variable-job threshold; reliability is only one part of that calculation. On days 5–6 she has enough stock without help. Day 7 confidence reaches 3.294 and she starts a Variable agreement at 9c per assigned shift. Mara has held a Variable farm agreement at 10c per shift since Prior 1. Her family tie, work assessment and Oren's recurring staffing need helped her initially qualify. She still accepts work despite her aversion. Both continuing agreements are conditional on the workplace needing shifts.

**Observer feedback.** See [proposed observer follow-up](o2-structure.md#relationship-inspector). Actual directional columns, character-specific journal, overview charts and optional calculation detail are agreed directions. Confirm the bounded UI layout before implementation.

## What is implemented

- [Relationships resource](../simulation/characters/relationships.gd) stores sparse directional relationships, brief impressions and relevant observations. Familiarity runs from 0 to 100. Affection and interpersonal trust run from −100 to +100. Labels and rates are provisional. Each activity has a capped, diminishing affection contribution. Multiple kinds of meaningful experiences can support stronger bonds. Acquaintance thresholds vary with disposition. Routine commerce alone stays limited. Impressions normally last three days. Names require a meaningful introduction or an existing named history. The last six updates in each direction reference journal event IDs. Long-term forgetting is deferred.
- [Hamlet](../simulation/hamlet.gd) uses an independent seeded stream for selected relationships. The existing sibling pair has a past, and other local pairs have a provisional 35% chance of a shared history. Events precede the simulated prior days and do not move goods, cash or jobs. Ordinary gifts, shared activity and kept or missed meetings inform the starting judgments. Actual encounters, work, full or partial payroll, repayment, breaches, sales and gifts update relationships. Applying or delivering a direct approach creates contact in Hiring after the round is evaluated. A private calculation creates none. There is no all-pairs update every day. Linn remains the existing abstract merchant and receives no personal relationship records.
- [Hiring](../simulation/employment/hiring.gd) separates observed output from attendance. [Terms](../simulation/employment/terms.gd) uses predicted payment rather than nominal wages alone. Trust evidence has bounded effective counts and a small prior derived from the person's trust disposition; direct evidence for a particular question is excluded from the background used for that question. Attendance evidence is also excluded from claim credibility, so it is not reused directly in both the skill and attendance estimate. Claims still influence the competence estimate, with repeated comparable output taking precedence. Poor work alone never counts as failed attendance or a proven lie. Deeper interpretation of possible dishonesty is deferred.
- Employer comparison estimates incremental output value at the local margin against promised wages and uncertainty. A potential loss receives more weight when cash reserves are thin. Affection is weighted by generosity and separate from existing family value. Worker comparisons weigh expected income, urgency, interests, flexibility, security, family and affection. Same rules inform offers, existing jobs and reviews. Reviews compare separate employer and worker judgments against working alone / free time, with a small retention preference (−0.75 employer, −0.75 variable and −1.5 guaranteed worker at default settings). Updated terms must satisfy both sides' evaluation, allowing a bounded concession to help someone they like or a relative. Repeated low output, shortages, idle days and urgent needs can trigger reviews instead of mandatory dismissal at fixed counts. Terms, notice, cash and arrears accounting remain in the existing systems.
- [Observer](../observer/observer.gd) adds a Relationships tab, separately marks known and noticed people, preserves anonymous follow, and renames the trait Trust disposition. Decision details include practical value, personal scores, attendance, expected income and suggested outcome on fixed offers without affection. Jobs contains dated reviews and both valuations, including rejected alternatives. The journal records the original facts, while the observer shows the personal relationship effect. Replaying a seed with a different observer focus or speed leaves simulation outcomes unchanged.

## Results

Godot 4.8 stable, headless Linux. Seeds 1–500, two prior days, sampled at day 7, 30 and 90 of the same 90-day runs. Baseline from [O2b.1.3/1.4](o2b13-build.md#results). Arrow shows baseline → O2b.2a. Actual decisions may change during prehistory.

| Measure | Day 7 | Day 30 | Day 90 |
| --- | ---: | ---: | ---: |
| Worked shifts | 4,772 → 4,799 | 20,355 → 20,724 | 60,239 → 61,612 |
| Worker-days with current pay | 4,862 → 4,842 | 23,158 → 22,319 | 71,722 → 68,015 |
| Missed meals | 527 → 553 | 1,575 → 1,658 | 4,023 → 3,951 |
| Runs with a seven-day pay gap | 12 → 14 | 77 → 82 | 180 → 195 |
| Runs where someone never worked | 12 → 14 | 0 → 0 | 0 → 0 |
| Contested openings | 631 → 750 | 1,427 → 1,389 | 3,403 → 2,819 |
| First shared shifts in pairs without a prehistory shift | 233 → 184 | 312 → 219 | 380 → 252 |
| Owners below starting cash (out of 1,000) | 40 → 43 | 8 → 9 | 12 → 14 |
| Active continuing agreements | 758 → 795 | 737 → 840 | 736 → 846 |
| Guaranteed idle days | 90 → 43 | 2,803 → 1,595 | 11,485 → 6,403 |
| Outstanding wage coins | 0 → 0 | 3 → 0 | 29 → 0 |

In O2b.2a, 252 of 1,004 pairs without a prior shared shift worked together by day 90 (25.1%, previously 380 of 1,012 or 37.5%). Everybody worked somewhere by day 30. The same seeds do not imply identical starting social histories. Directional relationships numbered 4,798 across 500 worlds at day one and another 516 formed by day 90 (at most 6,000 directional resident pairs overall). No artificial requirement to preserve strangers.

At day 90 the fixed-offer matching diagnostic found 1,807 workplace matches or empty positions that would differ on removing affection, across all decision opportunities, including uncontested offers. In reviews, removing the affection contribution alone would put 699 employer scores below their retention threshold where they had been above it; this does not prove the agreement would have ended, since alternatives and other conditions still matter.

An independent 500-seed experiment with Affection Weight 0 (all other O2b.2a rules including trust unchanged) yielded 318 first shared shifts by day 90, 222 runs with a week without pay, 62,595 paid days and 4,384 missed meals. The diagnostic correctly returned zero changed matches. Affection therefore contributes to the observed employment access tradeoff, while also improving paid days and meals relative to this variant. The comparison cannot isolate trust from the other changes.

**Known tradeoff.** Stable jobs and affection reduce access to unfamiliar workplaces. Paid days and guaranteed idle days fell against O2b.1.4, while total worked shifts and aggregate owner cash increased (combined owner cash growth 472,104c compared with 428,175c). There were more runs with extended gaps in pay. Keep these figures visible for playtest rather than introduce forced worker rotation or unrelated economy changes. The existing guaranteed-worker staffing affordability limitation persists. No natural shortfalls appeared over the default 500 runs in this increment; controlled adverse scenarios verify partial pay, lasting debt and repayment. The four-resident test cannot establish migration or population capacity. Separate longer-term relationship and memory systems remain deferred.

## Verification

From the project root with Godot 4.8:

~~~sh
godot --headless -s tests/relationships.gd
godot --headless -s tests/decisions.gd
godot --headless -s tests/economy.gd
godot --headless -s tests/employment.gd
godot --headless -s tests/observer.gd
godot --headless -s tests/parity.gd
godot --headless -s tests/ui_parity.gd
godot --headless -s tests/metrics.gd -- 500
godot --headless -s tests/metrics.gd -- 500 --no-affection
~~~

The parity scripts now compare independent active runs because O2b.2a intentionally changes decisions. The unchanged baseline implementation and old parity checks remain accessible at [c313455](https://github.com/FatherNoTimeGames/Fantasy-life-sim/tree/c313455c1868b704455fd0e425526e4f367df690). The earlier archive is untouched. Controlled tests cover directional and asymmetric relationships, anonymous contact, expiry, diminishing gains, evidence-weighted pay and output predictions, retention under varying reserves, agreement handling, economic invariants and deterministic replay. Observer checks include focus, pointer, layout, anonymous navigation, seed entry, speed and page navigation. Physical Android and Steam Deck testing is still open.
