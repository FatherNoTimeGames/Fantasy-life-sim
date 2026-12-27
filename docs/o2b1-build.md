# O2b.1 · Individual motivations

**Historical build.** These instructions, scene paths and test commands refer to the [archived prototype project](https://github.com/FatherNoTimeGames/Fantasy-life-sim/tree/archive/o2b1.3). For current development see [O2b.1.4](o2b14-build.md).

**Implemented and playtested.** [Approved increments](o2-structure.md#o2b-playtest-plan) · [Run the observer](https://github.com/FatherNoTimeGames/Fantasy-life-sim/blob/61430c255e99f3b112240c676ef25a1575667abb/README.md). Does a person choose differently when their values and interests differ, even with the same offers and capabilities?

## Implemented slice

The new [scene](https://github.com/FatherNoTimeGames/Fantasy-life-sim/blob/61430c255e99f3b112240c676ef25a1575667abb/o2b1/observer.tscn) uses the shared O2 [hamlet](https://github.com/FatherNoTimeGames/Fantasy-life-sim/blob/61430c255e99f3b112240c676ef25a1575667abb/o2/hamlet.gd), [hiring](https://github.com/FatherNoTimeGames/Fantasy-life-sim/blob/61430c255e99f3b112240c676ef25a1575667abb/o2/hiring.gd) and [observer](https://github.com/FatherNoTimeGames/Fantasy-life-sim/blob/61430c255e99f3b112240c676ef25a1575667abb/o2/observer.gd), with individual motivations enabled. The original [O2a scene](https://github.com/FatherNoTimeGames/Fantasy-life-sim/blob/61430c255e99f3b112240c676ef25a1575667abb/o2/observer.tscn) disables them and retains its exact rules and default seed outcomes. O1 remains separate.

[Motivation definitions](https://github.com/FatherNoTimeGames/Fantasy-life-sim/blob/61430c255e99f3b112240c676ef25a1575667abb/o2/motivations.gd) are independent of the observer. Every resident has baseline Family and Security values of 2 on a provisional 0–4 scale, with one generated individual variation. A separate seeded stream generates profiles without rerolling kin, skills, traits or starting resources. Every character can have general preferences for outdoor, indoor, physical and precision work, and activity-specific interests. Unspecified preferences are neutral. Farm activity uses outdoor and physical characteristics. Bakery uses indoor and precision characteristics. Sum the applicable preferences and specific interest, clamped to −3 through +3. Skills are never read when calculating interest.

Workers weigh wages, hunger, savings need weighted by Security, Family value when the owner is related, interest, ambition and rest. The wage multiplier is 1 plus consecutive missed meals (capped at two) plus half the Security value if below the savings goal. Family contributes its full value for a related owner. Employer family preference is 0.75 times their Family value for a relative. A donor with a related recipient also considers their own Family value when sharing food. Other O2a hiring and economy rules remain unchanged. Ambition is still the earlier personality disposition and the goal is still the simple reserve target. Owner Security does not yet change their business reserve or hiring decisions, and owners do not yet choose professions. Profile interests do not yet evolve through experience.

The Person tab shows family and security values, both interests, the contributing activity characteristics and specific interest. The Decision tab shows the actual score, including the savings multiplier and family value, and the separate basis for each interest. The employer's skill estimate remains distinct from the worker's interest. The recorded application contains the factors as they were when the decision was made.

## Duration and controls

Select MotivationObserver in the O2b.1 scene in the Godot Inspector and adjust **History Days** (0–60) and **Observation Days** (1–90) independently. Defaults are two and seven. A day is still six phases. The **Next event** button advances ordinary simulation phases until a contested hiring decision, rejected or replaced offer, gift, missed supper or the end of the run. It pauses and shows the newest journal page. It skips presentation only; all intervening production, decisions and meals still occur. Long runs are diagnostic, given the economy findings below.

## Playtest

On seed 2, day one, Rowan's farming skill is 2 and bakery skill is 3. Both offers are available. His Family value is 2, Security is 3, physical work preference is +2 and his specific farm interest is +1.

| Factor | Farm | Bakery |
| --- | ---: | ---: |
| Wage | 6c | 7c |
| Pay score, ×2.5 | 15 | 17.5 |
| Family | 2 | 0 |
| Interest | 3 | 0 |
| Ambition | 3 | 3 |
| Rest | −7 | −7 |
| **Total** | **16** | **13.5** |

He prefers the farm, even though baking pays more and he is more skilled at it. The employer match can still assign him to the bakery if the farmer prefers another available applicant. Inspect the applications before revealing the match.

Seed 1783 day one: Edra dislikes outdoor work, yet financial security and the wage make the farm the preferred option. Bren has enough saved and declines both shifts. Seed 1 is a useful case for seeing a weak family value and a strong aversion to bakery work.

## Verification and economy review

Godot 4.8 headless:
```sh
godot --headless -s tests/o2b1.gd
godot --headless -s tests/o2b1_ui.gd
godot --headless -s tests/o2a.gd
godot --headless -s tests/o2a_ui.gd
godot --headless -s tests/week.gd
godot --headless -s tests/ui.gd
```

[Model tests](https://github.com/FatherNoTimeGames/Fantasy-life-sim/blob/61430c255e99f3b112240c676ef25a1575667abb/tests/o2b1.gd) hold circumstances fixed and change individual motivations, check that changing skills leaves interest and worker scoring unchanged, check employer family weighting, compare generated people before prehistory, verify deterministic runs, balances, assignment counts, configurable prehistory and equivalent significant-event jumps. [UI checks](https://github.com/FatherNoTimeGames/Fantasy-life-sim/blob/61430c255e99f3b112240c676ef25a1575667abb/tests/o2b1_ui.gd) exercise focus, pointer input, all resident decision/person pages across four seeds, clock equivalence, seed entry and a 30-day event-jump run. No measured label overflow. O1 and O2a regression suites still pass.

500 seeds in each mode. Seven-day runs have 3,500 observed days and 7,000 worker-days. The neutral employer mode uses the same motivations but rotates employer ties.

| Measure | O2a | O2b.1 | Neutral O2b.1 |
| --- | ---: | ---: | ---: |
| Days without vacancies | 1,159 | 1,087 | 945 |
| Days with one / two vacancies | 1,707 / 634 | 1,681 / 732 | 1,707 / 848 |
| Paid worker-days | 2,893 | 2,943 | 3,204 |
| Worker-days with no vacancy | 2,318 | 2,174 | 1,890 |
| Declined all shifts | 257 | 511 | 508 |
| Willing but lost | 1,532 | 1,372 | 1,398 |
| Contested vacancies | 2,626 | 2,399 | 2,671 |
| Rejected/replaced offers | 366 | 423 | 749 |
| Seeds with both laborers hired | 341 | 348 | 423 |
| Seeds with a laborer jobless all week | 159 | 152 | 77 |
| Missed meals including prehistory | 1,739 | 1,751 | 1,590 |

Individual motivations increase voluntary refusals and slightly reduce exclusion, but the overall food and employment problems remain. Neutral rankings still have a sizeable effect on who gains access to shifts. Neutral mode runs from generation and consequent goods and cash diverge.

The 30-day stress test (two prior days, 500 seeds) had 9,202 of 15,000 visible days with zero openings, 7,218 paid shifts out of 30,000 worker-days, and 15,035 missed meals including prehistory out of 64,000 meal opportunities. 134 seeds saw a worker jobless for all 30 days. Long-term demand and access to food are insufficient. The closed economy, fixed prices and reserve targets remain an experimental model. Do not accelerate growth curves to compensate for shortage of work or interpret a lack of progression as low aptitude. Device ergonomics and real rendering still need tablet/Deck playtesting.

**Next gate.** O2b.1 was accepted. Review the [business planning and merchant experiment](o2-structure.md#business-planning-and-employment) before expanding into O2b.2. The [economic test](o2b12-build.md) is now available. Dynamics of interest, relationships and individual memories, learning, revelations and full attribute development remain outside this slice. All numerical values are provisional.


## Playtest follow-up — Character sheet

Tanner reports that O2b.1 otherwise looks good. **Confirmed and implemented in O2b.1.1.** Replace the Person tab's paginated list with a compact tabletop RPG-style character sheet, using columns and clear sections. Aim for a single screen with all currently available character information, including identity, current intent, goals, family, needs, inventory, values, traits, attributes, skills, interests and known employment evidence. Use approximately 10-point text throughout the observer as requested, translating that to Godot font sizing and checking the result on the tablet and Steam Deck. Keep touch and controller targets usable even with smaller text.

Every trait must show its category, including neutral traits (for example, Trust toward strangers: Neutral, as shown in O2b.1.1. See the [broader trait label](simulation.md#trust-disposition) confirmed for O2b.2a). Group general activity preferences separately from specific activity interests and the resulting overall appeal. Omit zero-valued score contributions, while retaining neutral trait categories and neutral overall interests. Missing information must remain distinguishable from a zero, neutral or unknown judgment. Show the factors behind decisions without changing any scores. Do not invent unavailable fields or hide existing information to fit the page. If the sheet grows beyond a screen in later increments, allow inspection without losing information. Visual styling is provisional.

In the archived project the [O2b.1.1 scene](https://github.com/FatherNoTimeGames/Fantasy-life-sim/blob/61430c255e99f3b112240c676ef25a1575667abb/o2b1/refined_observer.tscn) uses a three-column, single-page sheet; the original [O2b.1 scene](https://github.com/FatherNoTimeGames/Fantasy-life-sim/blob/61430c255e99f3b112240c676ef25a1575667abb/o2b1/observer.tscn) is still runnable by F6. The new scene uses 14 Godot pixels by default (approximately 10.5 pt at 96 DPI, before viewport scaling); Text Pixels is adjustable from 10 to 14 in the Inspector. Existing touch targets and navigation remain. Neutral totals and actual zero counts remain visible, but zero-valued contribution rows are omitted. Offsetting nonzero contributions remain visible even when the total is neutral. The sheet distinguishes no firsthand evidence from measured output.

[O2b.1.1 UI tests](https://github.com/FatherNoTimeGames/Fantasy-life-sim/blob/61430c255e99f3b112240c676ef25a1575667abb/tests/o2b11_ui.gd) passed in Godot 4.8 headless: profile coverage over 200 seeds, four full seven-day runs checking every resident and phase, decision and journal pages, pointer and keyboard focus, seed entry, 30-day event jumps, and equality with the direct simulation. No measured label overflow at the default text size. All six earlier suites passed again. Physical tablet and Steam Deck rendering remain unverified.

The motivation formula remained unchanged in this UI pass. See [implemented slice](#implemented-slice). The [economic design review](o2-structure.md#business-planning-and-employment) and O2b.2 remain separate tasks.
