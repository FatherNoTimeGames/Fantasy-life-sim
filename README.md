# Fantasy Life Sim · The Hamlet

A seven-day observer experiment for Godot 4.8. Follow a farmer, a baker and a laborer. Watch what yesterday's gift costs tomorrow.

## Run on tablet or Steam Deck

Download the repository ZIP from GitHub, extract it into a writable folder such as Documents, then import the root [project.godot](project.godot) in Godot 4.8 Standard. Open the project and press Run Project (F5). No plugins or external assets are required. Use landscape orientation.

1. Start paused on seed 1783. Read the two most recent journal entries. Select any resident to see their goal, family, intent and supplies.
2. Press **Step** to see the offers and predict Mara's choice. Step again to reveal her decision. Compare the two scores and read the reason for the wage multiplier.
3. Choose **Replay without gift** to ignore the remembered favor for this decision alone. The original bread transfer still happened. Step once for harvest, baking and pay. **Restore original** returns to the same time in the original week. Compare both workplaces' stocks.
4. Use **Play** and the speed button for continuous observation. **Older** pauses to browse the journal. **Restart** repeats this seed, **New seed** advances through a reproducible sequence, and **Home** returns to the Inspector's starting seed.

Use taps, clicks, or directional focus and Accept. Keyboard shortcuts include P for play or pause, Shift+Right for a step, N for a new seed and R for restart.

**Try one change.** Stop the game. Open [observer.tscn](observer.tscn), select Observer and lower **Favor Weight** from 4 to 1 in the Inspector. Run again and compare Mara's first shift. Restore 4 for the baseline. Set **Starting Seed** to 279 for a different example on day six.

[Current status](docs/status.md) · [Design index](docs/README.md) · [Rules, tests and limitations](docs/o1-build.md)
