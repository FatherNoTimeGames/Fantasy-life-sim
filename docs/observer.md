# O1 · Who gets the extra pair of hands?

**Confirmed prototype question.** Can an observer explain why a person accepted less pay, see the cost to someone else and predict when that choice would reverse?

[Run the original O1 build](https://github.com/FatherNoTimeGames/Fantasy-life-sim/blob/61430c255e99f3b112240c676ef25a1575667abb/README.md#o1--gift-and-loyalty-preserved) · [Implemented rules and checks](o1-build.md) · [Current build](../README.md)

## A week in one hamlet

**Confirmed scope.** Three adults in a tiny generated hamlet live separately. Use simplified needs, traits, values, ambitions, relationships and obligations. One runs a farm, one runs a bakery and one can work for either. Both owners can work alone. An extra worker can increase one workplace's output per day. The farm produces grain. The bakery buys grain and turns it into bread. Everyone eats. Start with finite stocks and coins, fixed sale prices and two possible wage offers. Allow an owner to share a spare loaf with a hungry neighbor. Skip milling, walking, rent and death.

**Provisional test setup.** Use a repeatable seed for initial stocks, skills, personal priorities and one family tie. Generate enough grain and cash for competing offers to be possible. Run two prior days under the same rules, with their history available. No scheduled disaster or required gift.

**Illustrative outcome.** Yesterday Iven shared his supper with Mara. Today he can afford two coins for help baking. The farmer offers three. Mara has enough to eat and takes Iven's shift out of gratitude. More bread reaches the counter, but the farmer gathers less grain than with help. Tomorrow Iven may lack the grain to hire her again. If Mara needs three coins for food, her choice may reverse. The names, numbers and outcome are examples.

## What to watch

1. Pause at dawn. Follow any resident. See their current intent, food, cash, skill, aim, ties, remembered favors and next commitment. A simple list and two stock counters are enough.
2. Step one decision, resume or fast-forward. Inspect the chosen offer, runner-up and decisive facts. Follow a cause back to the gift or a shortage, then forward to the changed stock and next offer. Group routine meals.
3. Replay the same starting state. For a controlled comparison, change only the remembered favor at the decision point, keeping physical stocks identical. Label this diagnostic replay separately. Also watch fresh seeds without intervention.

**Expand only if** ordinary unattended runs produce at least two different, traceable chains across several seeds. An observer should explain a choice and a consequence for someone else, then predict a reversal before a controlled replay. The same seed must agree across speeds and observer selections. Account for each coin, meal, batch and shift. Flag deadlocks, permanent hunger, repeated identical days or a choice always won by one factor. If only the prepared comparison is interesting, revise O1.

**Confirmed exclusions for O1.** Physical character movement, reproduction and aging, complex crafting, kingdoms and warfare, magic, and playable character control. Observe through a simple interface.

## Later experiments

Each row is a proposal, contingent on reviewing the previous result and cost.

| Stage | One question | Evidence to expand |
| --- | --- | --- |
| [O2 · A past](o2.md) | Generated history and employment | See the [current proposal](o2.md) for scope and evidence. |
| [O2.5 · Scalability](o2-structure.md#build-sequence) | What limits simulation throughput on target devices? | Measure local competition and longer histories before O3. |
| O3 · A road | Can distant trouble change an ordinary plan? | Two settlements and one shipment. Trace a missed delivery to a changed local price or shift before news of the cause arrives. |
| O4 · Distance | Can routine work be batched safely? | Compare the same route in full and reduced detail. Switch focus mid-trip. Preserve named lives, cargo, balances and promises, explain any drift and measure the saving. |
| O5 · A border | Can independent rulers change a civilian's options? | Two small realms choose whether to contest a crossing. Follow a levy or truce into a household without a scripted local penalty. |

**Deferred.** Revisit a first player handoff only after the autonomous stories hold up. Review magic separately. These stages establish no release checklist.
