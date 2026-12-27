# O2 · Simulation structure

**Design direction.** Keep [the four-person hiring test](o2.md) small enough to explain. Limit decisions to relevant events and known opportunities, keep relationships sparse, retain meaningful memories, and measure costs before connecting settlements. The following implementation choices are provisional. [O1](o1-build.md) remains playable.

## What changes from O1

| Current shortcut | O2 replacement | Why it matters |
| --- | --- | --- |
| The third person is always the worker | Stable person and workplace IDs. Store occupation and shift assignment separately. | The same hiring rules can serve both workers. Reordering a list cannot change who someone is. |
| One employer index represents a favor | Keep affection, trust evidence and each participant’s [view of favors](simulation.md#favors-and-repayment) in their own relationship records. Use the [first contact rules](simulation.md#first-contact). | Strangers need no preallocated records. People can disagree about repayment. |
| One winning job for one worker | Local vacancies, willing applicants and one confirmed assignment per person per shift. | An employer gains a choice and a worker can decline. |
| Insert formatted prose at the front of one history list | Append dated facts with participant IDs, quantities and a cause. Format visible entries on demand. | The same event can explain both a vacancy and a personal memory without copying prose into every biography. |
| Replay everything from the seed | Keep seed replay as a check. For an interactive comparison, keep one temporary snapshot before the contested decision. | Comparing two hires should eventually cost one decision and its consequences, independent of world age. |

Keep simulation records independent of Godot scenes. Use plain GDScript and the existing observer controls. Start with the existing phases and local lists. Defer a global scheduler, native extensions, threading and distant population models until measurements justify them.

## One day

1. **Post.** Each owner checks supplies, capacity and funds. Explain an opening or a refusal with its cause, such as yesterday's grain sale.
2. **Apply.** Each worker considers only known local vacancies and ranks acceptable jobs. Keep their stated ability separate from actual skill. Record willingness before matching.
3. **Choose.** Employers rank willing candidates using [their own evidence](o2.md#hiring). Both can offer the same worker a shift. The worker keeps the preferred offer. The rejected employer tries the next available candidate. Use stable rotating priority for equal scores. Each employer proposes to each applicant at most once.
4. **Commit and settle.** Reserve the agreed wage, time, inputs and workplace capacity together. Release failed reservations. Completed work creates output. Settle wages under the [employment agreement](#o2b13-continuing-employment), including guaranteed idle days. Keep outstanding wages separate from [personal favors](simulation.md#favors-and-repayment). Record personal contribution separately from limits such as an empty grain bin.
5. **Trade and eat.** Settle purchases, voluntary gifts and meals. Track missed meals by person. Let changed stocks and experiences affect the next opening.

A significant interruption wakes only those affected. For the first test, reconsider if an offer becomes infeasible before commitment. Defer emergencies and mid-shift cancellation. No routine decision runs every rendered frame.

## What a person remembers

Keep actual outcomes, individual knowledge and observer explanations distinct. An employer who saw a worker finish a shift can update reliability. Observable work informs skill estimates. A single bad yield may reflect limited supplies. The employer cannot read hidden intent, private hunger or an applicant’s true skill from the world record.

For O2 retain the full short journal and compact personal summaries. Keep links to the event behind each significant change. Later, summarize routine repetitions while retaining unresolved promises, consequential changes and facts needed to explain them. Test compaction before discarding evidence.

**Proposed O2 personality subset.** Use [Suspicious–Trusting](simulation.md#trust-disposition) for credibility and judgments under uncertainty, Selfish–Generous for sharing, Dishonest–Honest for exaggeration and Content–Ambitious for willingness to pursue a better opportunity. In O2b.2c, test [Reserved–Outspoken](simulation.md#reserved-and-outspoken) when a person considers voicing a judgment about repayment. Keep actual goals separate from the intensity of pursuit. Hold the other suggested spectrums until there is a decision to test. Avoid a second reward for the same family tie, strength, claim or work record.

## Observer comparison

Use the [configurable observation window](#o2b-playtest-plan). Pause before a contested hire. Show why the job exists, both applicants' reasons, and what the employer knows about each. Reveal the choice and the strongest alternative. Follow the unsuccessful worker through supper.

For the comparison, restore the pre-hire state and omit one specific piece of evidence from that employer's assessment only. Recompute affected judgments once. Preserve past transactions, other people's knowledge, applicants' preferences and the starting random state. Match again, then let real consequences diverge. Restoring the original must reproduce the baseline. If suppressing a memory leaves its bonus in the score, the comparison fails.

**Proposed interpretation check.** Compare the same claim and output under two employer dispositions. Show the evidence behind [the employer’s interpretation](o2.md#interpreting-a-shortfall). Across cases, look for both misplaced suspicion and an overlooked exaggeration. Reveal private intent only in the observer’s diagnostic view. Changing hidden intent alone while keeping all observable evidence identical must leave the employer’s judgment unchanged.

**Proposed [response interpretation](simulation.md#answering-a-question) check.** Alys asks whether Mara passed up a better offer. Keep Mara’s words, manner and all evidence available to Alys identical. Compare a sincere mistake with a deliberate falsehood. The observer can explain the difference. Alys must reach the same judgment in both runs. Separately, vary only what Alys has seen of Mara’s willingness to discuss wages and check whether that history can explain a different response to silence.

**Proposed revelation check.** Compare a sustained change in the worker's observed contribution with a farm-wide yield increase that the worker did not cause. Let the farmer see only the total yield in one comparison. Keep the visible results and prior beliefs identical while changing which producer actually contributed the surplus. With the same random state the farmer should reach the same conclusion in both runs, even if one attribution is mistaken. Show the actual contributions separately in the observer. Then give the farmer direct evidence and check that revision becomes possible. Check that [a change of mind](o2.md#revelations) can affect a later hire without automatically clearing an earlier suspicion. Repeating an already expected result should not create the same turning point again. Evaluate at work settlement using the existing estimate and recent evidence. No extra world scan is needed.

### Revelation triggers

**Provisional.** An event is a discrete outcome already resolved by the simulation, or news of one reaching a character. A shift ending, a promise broken or a trade route closing can all qualify. O2 starts with completed shifts. Later, deliver wider changes through local consequences and reports. Only consider people who learn something relevant to an expectation, relationship, need or goal.

At settlement, compare observed contribution with the range expected before the shift, accounting for known constraints. Without an established expectation, learn a baseline. Keep the last three comparable observations per active work relationship. Test two ways to open a review.

- **Pattern.** At least two of the last three comparable shifts fall outside the expected range in the same direction. Count distinct shifts, even if each has multiple effects.
- **Decisive evidence.** A single credible observation overturns an assumption behind a judgment or plan. For example, discovering that the oven was broken can explain an earlier shortfall.

Record a revelation only if the person reaches a different consequential conclusion that changes a future decision or ambition. Otherwise retain ordinary learning. Reassess against the revised belief and retire the evidence used for that trigger. Keep its history. The same evidence should not repeatedly grant rewards. Show the observer what was expected, what was learned and what changed. The thresholds are tuning proposals, untested in O2.

## Economic check

O1 charges six coins for bread. Two workers buying one loaf each need twelve coins per day. One shift pays five to seven. Even two shifts may fall short. Savings, stored loaves and gifts can bridge gaps. These figures are a stress case, not an O2 result.

Count days with zero, one and two vacancies. Separate no offers, declined work, lost contests and missed meals despite employment. Record repeat hires, longest unemployment and hunger by person. Compare the same seeds with a neutral hiring preference to distinguish favoritism from insufficient demand. Check coins, grain, bread, capacity and time after every settlement.

## Business planning and employment

**Confirmed direction.** In ordinary conditions, steady work should cover basic needs, allow modest savings and leave room for occasional time off. Local circumstances can produce hardship or prosperity. The [closed economy](o2b1-build.md#verification-and-economy-review) remains a stress case.

Owners can build surplus for expected local sales and visiting merchants. A minimum reserve protects against shortages. Reaching it alone should never rule out profitable production. Owners must reason from information available to them. See [merchant forecasts](#merchant-forecasts) for the agreed information model. Merchant prices remain open.

Keep casual shifts alongside continuing jobs. Both parties must agree to the terms. Guaranteed pay continues during downtime until the agreement ends. Under variable work, the worker keeps the position, earns pay for assigned shifts and can take other work on free days. These terms give someone who values security a reason to accept lower pay. Continuing jobs persist between decisions. See [reassessment, notice and wage shortfalls](#o2b13-continuing-employment).

If Rowan accepts a regular farm job, Alys can still offer Mara a shift or work alone. Mara can decline. Track paid days and unmet demand alongside public vacancies, since a filled job can produce a day with no openings.

**Provisional sequence.** First test whether anticipated sales sustain profitable hiring with four residents in O2b.1.2. Test continuing jobs through a slowdown separately in O2b.1.3. Consider a fifth resident and subsistence options separately if the labor market stalls.

### O2b.1.3 continuing employment

**Confirmed offer formation.** Anticipated recurring labor demand creates the opportunity for continuing employment. The employer evaluates the applicant using available skills evidence, familiarity, personality, expected business conditions and risk. Prior successful shifts can lower uncertainty, but no fixed number is required. A sufficiently promising unfamiliar applicant can receive an offer. Both parties independently evaluate and accept the arrangement. Guaranteed and variable work use the same persistent agreement records alongside casual shifts.

**Confirmed terms.** Employers generate offers with pay and agreement type according to projected demand, funds, perceived reliability and the value of retaining a worker. Workers can accept or decline. Guaranteed pay need not be lower than variable pay. Evaluate expected income, reliability, available opportunities, needs, savings, family obligations, interests, ambitions and relationships. Immediate need can favor a dependable income even at a lower rate, but can also make an already-employed worker consider a better offer. Compare credible expected income and risk in the person's actual circumstances. Use existing hunger, savings and security proxies initially; dependents and household support are future extensions. Defer bargaining.

**Confirmed recruiting.** Employers may advertise available positions or approach a particular worker, including someone already employed. Workers may seek alternatives or consider a direct offer while employed. Reuse known local opportunities and existing hiring evidence; consider new offers and significant changes at decision points rather than continually scanning the population. The worker must weigh the alternative against the current agreement.

**Confirmed ending agreements.** Continuing arrangements can specify a notice period for either party. The employer or worker may honor notice, request an early mutual release or break the agreement. A worker considering a new offer must account for any existing notice and the new employer's available start date. Honor wages and duties due under the existing terms. Record agreed ending, completed notice, mutual release or breach with reasons and parties. Later relationships, reputation, laws and memory can interpret these events. For this increment, preserve the records and defer broad social/legal consequences.

**Confirmed reassessment.** Review arrangements at modest periodic intervals and on consequential events such as new offers, sustained changes in demand or performance, urgent needs or inability to pay. An ordinary bad day should not automatically terminate employment. A worker offered another job evaluates its benefits and existing obligations. Thresholds, review cadence and notice defaults are provisional tuning.

**Confirmed wage shortfall.** Record due but unpaid wages as an outstanding obligation between the same parties. Never mint coins or overdraw balances. A shortfall can prompt a worker to stay, seek an alternative or end the arrangement. Either side can propose mutually agreed suspension or replacement terms; earned wages remain owed even after the agreement ends. Record actual repayments and distinguish payment from a promise. Defer general banking, lending and enforcement mechanics.

**O2b.1.3 agreed experiment.** Can stable employment arise, persist through ordinary fluctuations and change for explainable reasons under sustained pressure? Preserve the four residents, the merchant and all previous runnable scenes. Test casual shifts alongside continuing guaranteed and variable arrangements, targeted recruitment, voluntary changes, notice, early release, breach and wage shortfalls. Distinguish a paid idle day, a worked shift, a variable-job idle day, voluntary refusal and failed access to work. Inspect offers and reasons, current agreement terms, expected income, notice, unpaid amounts and agreement history. Compare matched seeds over 7, 30 and 90 days with O2b.1.2. Check employment duration, turnover, pay, hunger, employer losses and outstanding wages, access for newcomers, cash/stock reconciliation and deterministic results. Keep thresholds adjustable. A full household system, additional residents, general debts, wider relationship changes and temporary project contracts remain deferred. [Implemented, tested and accepted for this iteration](o2b13-build.md).

### Allocation between local buyers and merchants

**Confirmed.** Sellers allocate stock by individual judgment. Consider immediate financial returns, desired reserves, expected local and external demand, personal values, relationships and longer-term consequences. Ordinary sellers should generally find dependable local commercial relationships valuable, but can favor exports when their circumstances and priorities warrant it. A reserve is a seller's planning goal; it need not be a hard prohibition on selling. For O2b.1.2 approximate these choices using existing motivations, available demand information and relevant existing traits; do not implement broad moral or relationship dynamics. Show the reasons for any refusal, retained stock or sale.

**Deferred.** Local laws, customs and cultural expectations can shape what sellers consider acceptable, as can richer morality and relationship systems. They may influence incentives, obligations or permitted transactions.

### Merchant forecasts

**Confirmed direction for O2b.1.2.** A recurring merchant has limited funds and cargo capacity, trades against an abstract external market and uses observed prior sales and communicated purchase intentions to estimate future demand. A shopkeeper combines their own history of demand with the merchant's intentions, considering uncertainty and relevant personal traits. Actual demand can change before the next visit. Neither seller nor merchant has privileged knowledge of future conditions. A sincere estimate that proves wrong is different from a broken agreement or deliberate deception.

For the first experiment, represent one visiting trader with a stable identity, limited resources and a recurring short route. **Confirmed:** the trader can purchase grain and bread and occasionally bring either good for local sale. External demand and incoming supplies are limited by market conditions, cash and carrying capacity. Preserve one stock owner per good and account for external inflows and outflows. Food spoilage and additional commodities are deferred. Preserve four local residents and two businesses. Keep forecast, observed information and actual transaction distinguishable in the observer. Record external transfers of money and goods so trade remains auditable. See the [shared knowledge model](simulation.md#experience-and-worldview).

**Deferred.** Formal advance contracts, wider rumor networks, detailed merchant attributes and skills, and fully simulated destination settlements. Eventually distinguish rumor, observation, informal intention and agreed obligation. The abstract market can later be replaced by actual distant economies.

### O2b.1.2 experiment

**Question.** Can expected and realized sales sustain profitable production and access to paid work while preserving explainable choices, including occasional shortages and mistaken forecasts?

**Confirmed scope.** Preserve the four residents and daily hiring rules. Rebalance production, wages and food affordability, then add the forecast, stock allocation and two-way trade rules above. Preserve O2b.1.1 for comparison. Expose provisional numerical settings for tuning. Compare 7-, 30- and 90-day runs on the same seeds; count employment, voluntary refusals, prolonged exclusion, missed meals, reserves, enterprise balances, local and external transactions and forecast errors. Check resource reconciliation and observer-independent determinism. Examine ordinary and adverse cases before expanding. Longer runs are diagnostics; their results are not guaranteed.

**Open tuning.** Visit frequency, purchase quantities, price and wage balance, numerical forecast and allocation weights. A merchant's external transactions must be bounded and logged; no implicit cash creation within the local economy. Numerical defaults may be adjusted through experiments. [Implemented and tested](o2b12-build.md). Continuing employment is a [separate experiment](#o2b13-continuing-employment). Wider knowledge and full morality remain deferred.

## Build sequence

- **O2a · Hiring (implemented; preserved).** [Build and findings](o2a-build.md). Keep O1 accessible. Make IDs and assignments independent of list order. Verify competing offers, fallback hiring, refusal, no double payment and identical outcomes across observer focus and speeds.
- **O2b · Personal history.** [Four main stages](#o2b-playtest-plan), with [three separate tests for O2b.2](#o2b2-relationships-and-memories). Review each before proceeding and check the [expansion criteria](o2.md#scope-decision) before growing the hamlet.
- **O2.5 · Scalability review before O3.** Measure ordinary runs without rendering or journal formatting. Compare many small isolated hamlets with a crowded local hiring pool separately. Replicating four-person worlds alone conceals expensive candidate comparisons. Increase population and history length independently. Track time per simulated day, decisions and applications processed, peak memory, history growth and generation time. Include save size and reload time once persistence exists.

Start with a four-person baseline, then try tens, hundreds and thousands as practical. Stop at device limits. Compare sustained tablet and Steam Deck results with the desired simulation speed before setting budgets. If costs grow unexpectedly, identify whether applications, history or scheduling dominates and retest after changing one factor. No population capacity is promised. Distant simulation and continuity remain the later [O4 experiment](observer.md#later-experiments).


### O2b.1.4 Foundation consolidation

**Implemented maintenance milestone before O2b.2a.** See [verification and archive](o2b14-build.md). Can we maintain one active simulation and observer while reproducing the [accepted O2b.1.3 build](o2b13-build.md)? Before consolidation the observer spanned five generations of scripts and the simulation spanned three. Relationships will affect decisions and displays across those layers. Consolidate now to give each rule one home.

**Implementation order**

1. Preserve and verify the pre-consolidation revision containing all six runnable scenes. Record how to launch each from that revision. Capture baseline results before changing scripts. Preserve earlier comparisons in the archived project.
2. Trace the active overrides and initialization order. Consolidate the simulation by responsibility, retaining hiring, motivations, trade, employment terms and payroll. Preserve random draws, event order, balances and Inspector settings. Verify simulation parity before changing presentation.
3. Consolidate the active observer, keeping the character sheet, decision explanations, journal, jobs, navigation, playback and input behavior. Adapt useful regression tests to the current project. Check the same simulations at different speeds and with different residents selected.
4. Compare seeded runs against the archived baseline. Retire obsolete entry points only after verification. Update paths, run instructions and historical links together. Use verified Git revision references for historical builds going forward. Prefer tags when available.

**Acceptance.** Use the same Godot version, settings, two prior days and seeds 1–500. Compare each seed at days 7, 30 and 90, including generated residents, job decisions, wages, outstanding balances, stocks, cash and meals. Check the [documented scenarios and totals](o2b13-build.md#results). Investigate any divergence even if aggregate totals match. Verify focus, touch, controller and layout on Android and Steam Deck during device playtesting. Keep outstanding device checks visible.

**Boundaries.** Preserve behavior throughout. Leave relationship mechanics and UI for O2b.2a and population benchmarks for [O2.5](#build-sequence). Avoid speculative frameworks or a rewrite.

## O2b playtest plan

**Confirmed scope.** O2b.1 is [implemented and playtested](o2b1-build.md), with the [O2b.1.1 character sheet follow-up](o2b1-build.md#playtest-follow-up--character-sheet) accepted for now. [Foundation consolidation](#o2b14-foundation-consolidation) follows the [employment experiment](o2b13-build.md) before implementing O2b.2. See [general trust and relevant memories](simulation.md#general-trust-and-relevant-memories). Can a person's experiences change a later decision and someone else's life? Keep the same four residents and two workplaces. Each increment must be independently playable. Review the results and cost before moving on.

| Increment | What changes | Playtest question |
| --- | --- | --- |
| O2b.1 · Individual motivations | Use personal values, interests, activity characteristics and relevant traits. Replace fixed family bonuses and skill as a proxy for enjoyment. Show reasons in the inspector. Review food and employment access. | With offers and circumstances held fixed, can the observer explain why Rowan's priorities might lead him to choose either job? |
| [O2b.2 · Relationships and memories](#o2b2-relationships-and-memories) | Build relationships, significant memories and communication in three independently playable increments. | Can a shared experience lead two people to different judgments that affect a later choice? |
| O2b.3 · Learning and perception | Test [numerical skills, tiers, basic aptitude and practice](simulation.md#skill-progression-and-aptitude), self-assessment, employer feedback and reflection. Separate sincere mistakes from exaggeration. | Can Mara improve through work while she and her employer disagree about her ability? |
| O2b.4 · Revelations and ambitions | Test [patterns and decisive evidence](#revelation-triggers), mistaken conclusions and a few attainable local ambitions. Retain motives as goals emerge, change or exchange priority. | Can experience produce a new ambition that changes a later choice? |

**Duration and controls.** Configure prehistory and observation length independently. Retain two prior days and seven visible days for regression tests. Check wages, food supply and prolonged exclusion before relying on longer runs. Keep learning and relationship rates independent of the observation window. Let the observer advance to the next significant event while all intervening phases still run. Exact event filters and longer presets remain open.

**Boundaries.** Keep dated records, separate historical facts from individual beliefs, and reuse activity descriptions and sparse local relationships. Preserve room for attribute modifiers and distinct identity, memory and capabilities. Defer full attribute development, skill rust, aging, death, detailed childhood, marriage, reproduction, institutions, rumor networks, magic, movement, combat and player control. Run O2.5 after O2b.4 before expanding the simulated population or connecting fully simulated settlements. The visiting merchant is an abstract trade connection; an additional local worker remains subject to a separate scope decision.

### O2b.2 Relationships and memories

**Confirmed sequence.** Build on [O2b.1.4](#o2b14-foundation-consolidation) with [O2b.1.3](o2b13-build.md) as the behavioral baseline. Keep the same four residents, two workplaces, merchant and daily phases. Review each increment before adding the next so the observer can isolate what changed a decision. Long-term forgetting, aging and complex personality development remain deferred.

| Increment | Confirmed scope | Proposed playtest question |
| --- | --- | --- |
| [O2b.2a · Relationships](o2b2a-build.md) | Generate [starting ties and shared experiences](simulation.md#relationships-over-time). Track affection, trust and familiarity in both directions. Let ordinary interactions change them with [diminishing gains](simulation.md#relationship-growth-and-lasting-impressions). | Can I explain why two people see each other differently and predict a choice that one of those opinions influences? |
| O2b.2b · Memories and favors | Identify [significant experiences](simulation.md#significance-of-an-experience) and lasting impressions. Apply [favors and repayment](simulation.md#favors-and-repayment) across activities. Add the [single-memory comparison](#observer-comparison). | Can hiding one memory from an employer change a hire and the other worker’s supper or next opportunity? |
| O2b.2c · Communication | Add [voluntary statements, questions and responses](simulation.md#speaking-about-favors) about favors. Include [disclosure, refusal, deception and listener interpretation](simulation.md#answering-a-question). | Can I explain why two people still disagree about repayment after hearing the same exchange? |

#### Employment reviews in O2b.2a

**Confirmed.** Repeated poor performance triggers a review. At each review, both parties independently decide whether the arrangement is still worthwhile using their own evidence, financial circumstances, needs, personality, relationships and known alternatives. Apply the [same tradeoffs as hiring](o2.md#hiring). Preserve the [existing terms, notice and unpaid wages](#o2b13-continuing-employment).

Tobin may knowingly retain Rowan indefinitely despite weak harvests, even at serious cost to the farm. Falling reserves may change his mind. There is no fixed allowance of extra chances or accumulating dissatisfaction score. Weak output alone says nothing about whether Rowan kept his word. Show why each party stayed or sought to leave and what cost they anticipated.

**Confirmed late wages.** A worker may wait indefinitely while willing to bear the cost. Weigh immediate needs, reserves and alternatives against the prospect of payment using observed payment history and known circumstances. Rowan can believe Tobin intends to pay yet leave because he needs supper tonight. A delay can change expectations without proving dishonesty. Count the shortfall once in the decision. Staying, leaving and [personal forgiveness](simulation.md#forgiving-and-resentful) all preserve the outstanding balance.

**Deferred to O2b.2b for design.** Consider an explicit voluntary waiver of earned wages and whether either party sees it as a [favor](simulation.md#favors-and-repayment). No waiver in O2b.2a.

**Proposed check.** Hold work history constant and compare reviews when the farm has ample reserves and when cash is tight. Look for a justified decision to retain Rowan and another to let him go. Verify that reconsidering the same evidence neither counts a poor shift twice nor creates a new incident each morning. Check that Rowan can still decide to leave.

#### Relationship inspector

**Confirmed for O2b.2a.** Keep the Person tab as the character sheet. Add a Relationships tab where the observer selects a person to compare both perspectives side by side. Show affection, trust and familiarity with descriptive labels and numerical values during development. Leave absent relationships visibly distinct from neutral judgments. Show recent changes with dates and causes, and link them to decisions they actually influenced. Keep [unnamed impressions](simulation.md#attention-and-recognition) separate and selectable. The observer can compare both views without changing what either resident knows.

**Confirmed observer direction after playtesting.** Use actual columns for the two perspectives. Provide separate general and character-specific journal views, with the latter showing events relevant to the followed person. Add an overview with useful simulation charts and optional calculation details for selected entries. Keep these read-only and preserve decision-time evidence. The math view should use the inputs recorded when a decision occurred; current values must not be presented as old inputs.

**Confirmed O2b.2a.1 observer pass.** Improve the whole observer for repeated tablet and Steam Deck use. Preserve the existing six phases, simulation behavior, seed outcomes, 10-point text preference and one active scene. The user authorizes reasonable usability improvements throughout the existing views. Maintain readable compact layouts, working controller and touch navigation, and access to existing information.

- Journal: compact rows, no unnecessary blank lines or double spacing. Separate columns for entry number, day (including prior/generated dates), event type and message. Keep alternating text colors and add a subtle horizontal separator between rows. Wrap long messages or open their details instead of dropping facts. Allow selection of the whole row with touch or controller. Preserve world-wide and followed-character views; show the active filter clearly.
- Relationships: actual aligned directional columns for affection, trust and familiarity; use a right-side causes panel where readable or a dedicated subview. Keep anonymous entries selectable.
- Details: reusable selected-entry detail view with original inputs, arithmetic, resulting values and decision explanation when recorded. Use explicit unavailable labels where the original calculation was not saved. Never recompute old decisions using today's character state. Connect relevant cause references to the journal.
- Overview: useful compact graphs of current wages/work, missed meals, cash and/or job access. Use existing recorded facts and only add compact read-only daily summaries if needed. Start with daily values and totals; avoid a separate simulation for statistics.
- Review the dashboard, Person, Decision, Jobs and Market tabs for wasted space, redundant headings, clarity, event navigation, paging, focus and tapping. Keep important actions reachable; do not change mechanics or introduce an art direction.

**Acceptance.** The observer must continue to show the same decisions and economic outcomes for accepted seeds. Verify compact rows remain selectable, columns readable, character filters accurate, event details refer to original facts, graph totals reconcile, and changing the observed person or navigating has no effect on the simulation. Keep gameplay balancing (including affection sensitivity) separate.

**Open.** Exact layout and chart selection are delegated to implementation judgment. Any expansion requiring new simulation mechanics returns to design review. Future player access to private facts and descriptive label thresholds remain open.

#### Proposed checks before moving on

- **2a · Relationship growth.** Compare equal numbers of encounters over the same period. In one case Mara only buys bread from Alys. In another they also work together and share food. Look for [gradual friendship](simulation.md#relationship-growth-and-lasting-impressions) without a pivotal event. Check that each change follows from the experience and each person’s response. Varying activities alone earns no bonus.

- **2a.** Show each person’s starting view and the events behind later changes. Keep a reference to each cause so 2b can revisit it. Inspect [recognition](simulation.md#attention-and-recognition) from both sides of the bakery counter. Check that repeat visits can refresh one impression without revealing a name or creating a relationship. In one run, stop visits early and verify that the impression expires. In another, continue purchases until one person considers the other an acquaintance while the other still has only an impression. Check that neither gains a name from repetition alone. Repeat after a meaningful introduction and verify that the relationship survives. Verify that knowing a person well can coexist with low trust and that ordinary trade alone cannot create a close friendship. Compare a trusting and suspicious character with the same payment or attendance evidence. Check that repeated firsthand evidence can outweigh the baseline disposition and that a known late payer remains a late payer regardless of affection. Check access to first shifts, employer costs and food shortages against the accepted baseline.
- **2b.** Find both a changed decision and one where other considerations prevail. Replaying the original should reproduce the same outcome. Use voluntary food sharing as a second opportunity to return a kindness outside hiring.
- **2c.** Show what was said, what each person believed and which evidence each could access. Check that changing private intent alone leaves the listener’s judgment unchanged when all observable evidence stays the same.

**O2b.2a.** Follow the [first contact rules](simulation.md#first-contact) and distinguish generated ties from encounters during simulated prehistory. Starting tie frequencies remain open. See the [architecture review and proposed acceptance order](o2b2a-review.md) and the [relationship inspector](#relationship-inspector) for both perspectives. Existing job offers, skill claims and merchant forecasts continue throughout all three increments.
