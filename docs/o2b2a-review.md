# O2b.2a · Architecture review

**Reviewed baseline.** [O2b.1.4 at 7abfa70](https://github.com/FatherNoTimeGames/Fantasy-life-sim/tree/7abfa705dd6d8015d83ccec06a5eecf83731494d). The [agreed scope and playtest question](o2-structure.md#o2b2-relationships-and-memories) stand. This is a design review. Implementation recommendations remain provisional unless confirmed in the linked design.

## When does an application count as meeting?

[Applications](../simulation/hamlet.gd) calculate personalized terms before the worker decides whether to apply. A journal entry can therefore describe an option the worker never pursued. Counting these entries as meetings would remove most opportunities to observe strangers.

Godot 4.8 headless, default settings, seeds 1–500. Count distinct employer–worker pairs per world over the two prior days only. Each row tests a different rule against the same events. The four pairs exclude purchases, kinship, gifts and future generated relationships.

| Qualifying event | Pairs out of 2,000 | Worlds with all four pairs out of 500 |
| --- | ---: | ---: |
| Any terms calculation | 1,913 | 432 |
| Willing application or targeted approach | 1,847 | 384 |
| Actual proposal or targeted approach | 1,191 | 4 |
| Worked shift | 988 | 2 |

**Decision settled.** The second row is the closest baseline proxy for active applications, although a targeted calculation alone does not prove an approach was delivered. Use the [confirmed employment contact rule](simulation.md#first-contact). Rural employment in fourteenth-century England commonly used oral agreements ([historical research](https://www.cambridge.org/core/journals/continuity-and-change/article/regulation-of-the-rural-market-in-waged-labour-in-fourteenth-century-england/C7726EC8A2D0C628ACFF49428FDA95A7)). The hamlet may naturally become acquainted quickly. The counts above diagnose the distinction between calculations and encounters, rather than setting a target number of strangers. Test unfamiliarity in controlled scenarios.

Record one exchange per pair per opportunity, even when the same approach appears in terms, proposals and an agreement. Freeze both sides’ evaluation inputs for the matching round. Resolve new contact afterward so candidate order cannot change what another candidate knew. Follow the [first contact rules](simulation.md#first-contact) for each participant.

## Where existing rules need to change

1. **Personality and evidence.** [Hiring](../simulation/employment/hiring.gd) uses disposition in claim credibility and risk. [Terms](../simulation/employment/terms.gd) adds it again to offer confidence. In a controlled check, a claim of 2, batch bonus 2 and 20 comparable shifts of 4 gave every employer an output estimate of 4. With 80 coins, wage 9, steady demand, neutral ambition, no stock pressure and default settings, disposition −3 still produced Variable and +3 Guaranteed. This demonstrates a persistent influence even after output uncertainty falls. Output history alone cannot establish attendance. Test those two records independently.
2. **One prediction per question.** Estimate craft output from claims, observable limits and comparable work. Separately predict attendance or timely pay using the [trust disposition](simulation.md#trust-disposition) when evidence is thin. Let firsthand evidence take precedence. Keep counts by type so the general judgment used as background can exclude the evidence already used for that specific prediction. Use the result once in expected contribution or income. Remove the extra disposition term in offer confidence and the duplicate debt discount in switching when the same shortfall already informs that valuation. Retain actual debt for settlement and release rules. Familiarity alone cannot raise skill or reliability. Keep [family preference and affection](o2.md#hiring) distinct.
3. **Economic choices.** Reuse the same evaluation for offers, incumbent comparisons and [reviews](o2-structure.md#employment-reviews-in-o2b2a). Calculate the practical value before applying personal preferences. Show the expected sacrifice in grain, bread or coins where supported. Keep actual wage, capacity, affordability and notice constraints. At dawn compare continuing with the feasible fallback using information already known. Evaluate new offers when delivered. Never choose on the basis of unseen applicants, hidden intent or an employer's private purse.
4. **Independent reviews.** The current review automatically dismisses after enough poor shifts and forces exit at two wages owed. Use these pressures to prompt evaluation. Record both judgments before resolving continued work, mutually accepted changes, notice or exit. Recheck on new evidence or the scheduled date. Repeated inspection of an unchanged balance or poor streak creates no new experience. Keep the existing guaranteed-worker staffing limitation visible in results and isolate it in tests.

## Where evidence enters

Keep the six phases and one observer. Have the hamlet deliver resolved facts to a small relationship module. Leave scores in the existing decision functions and balances in [payroll](../simulation/employment/payroll.gd).

| Resolved fact | Update once | Guard against |
| --- | --- | --- |
| Generated shared experience | Apply the usual directional rules with a distinct origin and cause | Rerolling residents or changing opening stocks, jobs or cash |
| Worked shift | Employer observes attendance and any comparable output separately | Treating low or capped production as a broken promise |
| Payroll with wages due | Worker observes due and received amounts, including guaranteed idle pay | Counting the same shortfall through paid, payroll and arrears records |
| Repayment or breach | Preserve the old delay and record who fulfilled or broke which commitment | Erasing a delay, guessing the responsible party from actor order, or treating mutual release as breach |
| Local sale or voluntary gift | Update each participant from their own perspective and circumstances | Counting each unit as another meeting, treating Linn as a fifth resident, or creating favor debts |

Store the responsible party explicitly on breaches. Attribute side shifts to the actual workplace. Variable idle days and suspensions create no missed wage or attendance obligation. Keep [impressions](simulation.md#attention-and-recognition) distinct from established ties. Use an independent deterministic stream for [generated history](simulation.md#generated-life-history-and-simulated-prehistory).

**Scaling.** Use person IDs and sparse directional records created on contact. Keep compact routine summaries, recent causes and links into the short journal. Read only the relevant pair when evaluating an option. Avoid scanning the journal or copying a relationship history into every assessment. The present vacancy loop still compares local workers with openings, and the full journal grows with time. Measure those separately in [O2.5](o2-structure.md#build-sequence). Four residents establish no population budget.

## Proposed implementation and acceptance order

1. **History and contact.** Start with generated ties and resolved encounters. Check zero and two prior days, independent views, unnamed impressions, expiration, diminishing routine gains and the [growth checks](o2-structure.md#proposed-checks-before-moving-on). Reordering equivalent inputs or following a person must preserve outcomes.
2. **Decisions.** Hold terms, skill, kinship and resources fixed. Find one choice changed by affection and one where practical needs prevail. Test late pay with and without savings, disputed claims with identical observable facts, and reliable attendance with weak output. Verify that a known late payer stays a payment risk even when liked. Check both staying and leaving and reconcile all earned wages after separation.
3. **Observer.** Add the [Relationships tab](o2-structure.md#relationship-inspector) and Trust disposition label. Preserve dated evidence and the actual decision-time comparisons, including both review reasons. Distinguish a factor that changed a score from one that changed the choice. Verify anonymous follow, touch, focus, paging and speed independence. Keep single-memory replay for O2b.2b.
4. **Playtest gate.** Before revealing an outcome, use the two perspectives to predict a decision and identify what the person expects to give up. Show an ordinary run where the relationship matters and another where other needs win. Compare seeds 1–500 at days 7, 30 and 90 against [accepted results](o2b13-build.md#results). Separate first shared shifts from first acquaintances. Report available contests, changed choices, exclusion, owner costs, food shortages and unpaid wages. Preserve deterministic replay and resource checks. Use controlled scenarios for rare cases. Revisit access to work if opportunities disappear.

**Baseline examples.** Seed 12 gives Fen three consecutive shifts of three grain from Rowan on days 2–4, then automatic notice on day 5. At the local price that is 9 coins of output for 9 coins in wages each day, before actual sales. Use this to test retention under different reserves without presuming dishonesty or requiring this seed to repeat its old outcome. Across 500 baseline runs, 273 had a contested opening by day 7. Across 90 visible days per run there were only seven wage shortfalls and two breaches. The existing decision, economy, employment and observer checks passed headlessly. Device coverage remains open.
