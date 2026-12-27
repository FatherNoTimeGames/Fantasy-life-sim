# O1 field test

**Historical build.** These instructions, scene paths and test commands refer to the [archived prototype project](https://github.com/FatherNoTimeGames/Fantasy-life-sim/tree/archive/o2b1.3). For current development see [O2b.1.4](o2b14-build.md).

**Provisional implementation choices.** Try the [observer question](observer.md) over seven days after two simulated days of history. Run one deterministic sequence of offers, choice, work, trade and supper. Keep the day's choice and reasons visible after settlement. Show a diagnostic comparison that removes only the remembered favor from that choice. Keep observation and clock speed outside world state.

Use a short, closed economy with a single grain per loaf. The two owners can work without help. Their stocks and cash inform offers. A shift ties up one worker and one wage until work settles. Hunger, aims, aptitude, family and remembered help can change the choice. Track inventory, production, consumption, payments and missed meals. Check for shortages and repeatable changes of preference across seeds before expanding scope.

## Current build

[Run and compare the two weeks](https://github.com/FatherNoTimeGames/Fantasy-life-sim/blob/61430c255e99f3b112240c676ef25a1575667abb/README.md). The root [observer scene](https://github.com/FatherNoTimeGames/Fantasy-life-sim/blob/61430c255e99f3b112240c676ef25a1575667abb/observer.tscn) runs a [GDScript interface](https://github.com/FatherNoTimeGames/Fantasy-life-sim/blob/61430c255e99f3b112240c676ef25a1575667abb/observer.gd) over an independent [hamlet model](https://github.com/FatherNoTimeGames/Fantasy-life-sim/blob/61430c255e99f3b112240c676ef25a1575667abb/hamlet.gd). The seed generates a name, household stocks, aptitudes, one sibling link, generosity, loyalty and goals. Each resident has a fixed role. Geography and movement are deferred.

- Offers depend on the owner's reserve goal, cash and available inputs. The worker takes the highest scoring available shift. Cash below the savings goal adds one to the wage multiplier and each consecutive missed meal adds two. Family loyalty, preferred craft and a remembered loaf add points. Exact ties alternate by day. Work settles before any other transaction, so the shift and pay cannot be spent twice.
- Work converts grain into bread and produces new grain. Two consecutive missed meals reduce output. The bakery buys up to five grain in stock, then sells surplus bread in rotating order. The farmer can stock a spare loaf. Owners may share before anyone eats. A gift to the laborer influences up to three decisions or until the laborer helps the giver. A new gift replaces the previous favor.
- Day numbers before observation are labeled Prior 1 and Prior 2. The Test view recreates the seed to the same point, omitting only the selected favor's score on the chosen day. Its later decisions may diverge. Restart returns to baseline. The test uses the same Inspector settings throughout.
- This slice uses hunger, one reserve or savings goal per person, a craft preference, one shift commitment and a single active favor. Traits influence choices at three strengths. Trait progression, separate trait stat modifiers, changing ambition hierarchies, interruptions, voluntary refusal of all paid work and general witness memory remain outside this build.

## Checks

Run from the project root with Godot 4.8 Standard.

```sh
godot --headless -s tests/week.gd
godot --headless -s tests/ui.gd
```

[Economy checks](https://github.com/FatherNoTimeGames/Fantasy-life-sim/blob/61430c255e99f3b112240c676ef25a1575667abb/tests/week.gd) compare duplicate runs for seeds 1 through 500, including 3,500 visible days. Lower wages won 291 times, including two choices that reversed when the remembered gift was omitted (seed 19 and seed 279, both day six). There were 308 days without a shift and 81 missed meals including prehistory. No resident finished with three consecutive missed meals. This leaves a question for observation about whether generosity matters often enough. Other seeds and longer runs may behave differently.

[Observer checks](https://github.com/FatherNoTimeGames/Fantasy-life-sim/blob/61430c255e99f3b112240c676ef25a1575667abb/tests/ui.gd) cover the first decision in seed 1783, changed output after the diagnostic replay, restoration, observation without interference, speed, default label fit, focus activation, pointer selection and seed controls. Headless checks cannot judge device ergonomics or visual finish.

## Playtest · December 26, 2026

Tanner explained Mara's preference for Iven in seed 1783, identifying family loyalty, financial urgency and gratitude. He correctly explained the reversal when her remembered gift was omitted. In fresh seed 9702, he also reported that Edra's choices were understandable. The journal phrase "Oven used" looked like a misspelling of Iven. Tanner clarified that the equipment should be called the oven. The journal now says "The oven used" to distinguish it from Iven. The regression check covers all nine production days including prehistory in seed 9702.

Tanner noticed Oren did not offer Mara work in seed 25540. Oren starts day one with six grain, equal to his reserve goal. He skips hiring, then sells grain to Nell. At dawn on day two he has three grain and offers six coins for help. The same reserve rule also applies to the bakery. This provides a concrete example of how trade changes tomorrow's employment opportunities.

Choice explanation is supported by this playtest and the earlier automated tests. The reserve example above connects an observed hiring decision to a trade in a fresh seed.


## Opportunity to act on a favor

The same 500-seed check counts visible decision points with an active favor. Of 194 such days, 112 offered no work, 69 offered one shift and 13 offered both. A favor reversed the worker’s preference in three of those 13 comparisons, including the two lower-wage reversals reported above. An active favor may last several days. These counts measure decisions, not unique gifts. The small sample gives little reason to increase the weight yet.
