# Fantasy Life Sim · The Hamlet

A simulation-first medieval fantasy life sim, currently a four-resident trade and employment observer in Godot 4.8.

## Run on tablet or Steam Deck

Download the repository ZIP from GitHub, extract it in a writable folder such as Documents, then import the root [project.godot](project.godot) in Godot 4.8 Standard. Press Run Project (F5). No plugins or external assets are required. Use landscape orientation.

### O2b.1.3 · Continuing employment (default)

1. Start on seed 2. Select Mara and open **Jobs**. She already works for Tobin. Compare day 2 after work with day 4 after dawn. What changed about her pay?
2. Choose **Seed…** and enter **37**. Follow Bren, open **Decision** and press **Step** twice. Compare Nell’s offer with his existing farm job. Step again, then open **Jobs** to see when he can start. Follow him through day 3.
3. Try **119** on day 6 for a different response to notice. **Next event** pauses on agreement changes and opens the Journal. The [playtest guide and results](docs/o2b13-build.md) explain the choices.
4. To see a longer run, stop, open [the employment scene](o2b13/observer.tscn), select **EmploymentObserver** and set **Observation Days** to 14. On seed 2 check Mara’s pay after work on day 8. For a comparison, expand **Employment** and change **Max Notice** from 2 to 0. Restart seed 37. Restore 2 for the examples.

### O2b.1.2 · Business planning and trade (preserved)

Open [the trade scene](o2b12/observer.tscn) and press F6 to run the daily hiring comparison.

1. On seed 2 choose **Next visit**. The simulation pauses after the first market, before supper. Open the second Market page with **Next**. Compare Alys’s local requests with Linn’s bread offer. Step once and check the Journal for who missed supper.
2. Choose **Next visit** again. On day 4 compare what Linn said, what Alys expected and what changed hands. Follow a laborer under **Person** to see paid work, days without openings, refusals and lost competitions.
3. Try seed 1 on day 3. After dawn check **Decision** and **Market**. Could Oren have met the local target without hiring? See [the experiment and stress tests](docs/o2b12-build.md).
4. To change visit frequency, stop, open [the trade scene](o2b12/observer.tscn), select **TradeObserver** and expand **Economy** in the Inspector. Change **Interval** from 3 to 5, then run again. Two prior days count toward the first trip. Restore 3 for the examples.

### O2b.1.1 · Character sheet (preserved)

Open [the original character sheet scene](o2b1/refined_observer.tscn) and press F6 for the closed economy.

1. Start on seed 2. Follow Rowan and open **Person** to see his complete character sheet. Neutral traits have category labels; preferences, specific interest contributions and overall interests are distinguished.
2. **Step** twice. Under **Decision**, compare his reasons for the farm and bakery. His interest in physical work and farming can outweigh a higher wage.
3. Step again to reveal which employer gets which worker. Continue through the remaining phases or choose **Next event** to jump to a significant journal entry.
4. Try another seed with **Seed…**. For duration, stop and select CharacterSheetObserver in [o2b1/refined_observer.tscn](o2b1/refined_observer.tscn). Adjust **History Days**, **Observation Days** or **Text Pixels** in the Inspector. Text defaults to 14 Godot pixels (roughly 10.5 pt at 96 DPI). The closed economy struggles in long runs.

The previous O2b.1 presentation is preserved: open [o2b1/observer.tscn](o2b1/observer.tscn) and press F6. Both use the same simulation.

[O2b.1 implementation and results](docs/o2b1-build.md)

### O2a · Competitive hiring (preserved)

Open [o2/observer.tscn](o2/observer.tscn) and run the current scene (F6). Its motivation toggle is disabled.

1. Start paused on seed 2. Select a resident's card; **Person** shows goals, traits, skills and known work history.
2. Step once to post openings. Step again to see applications and employer rankings under **Decision**. Select both employers and laborers to predict the match. Use **Next** to see additional detail.
3. Step again to reveal hiring. Follow who was accepted or turned down; on day 2 both owners prefer Rowan, but Rowan chooses the farm and the baker tries Mara.
4. Step through work, trade and supper. **Journal** shows numbered events, including the prior two days. Look for a consequence of a missed shift.
5. **Play** and speed advance without altering decisions. **Restart** repeats the seed; **Seed…** accepts a specific seed, and **New seed** advances deterministically.

Use taps, clicks, or directional focus and Accept. Keyboard shortcuts: P play/pause, Shift+Right step, N new seed, R restart.

**Try one change.** Stop the game. Open [o2/observer.tscn](o2/observer.tscn), select HiringObserver and enable **Neutral Hiring** in the Inspector. Re-run the same seed to compare rotating employer ranks against normal hiring, then disable the option. This changes the whole run including prehistory; it is not a single-decision replay.

### O1 · Gift and loyalty (preserved)

Open the root [observer.tscn](observer.tscn) in the editor and run the current scene (F6), instead of F5. Seed 1783 is still Mara's original example.

Step twice, then **Replay without gift**. Compare Mara's decision without undoing the bread transfer. Step to see changes in stocks, then **Restore original**. The root Observer's **Favor Weight** is adjustable in the Inspector.

[Current status](docs/status.md) · [Design index](docs/README.md) · [O2a build, results and limitations](docs/o2a-build.md) · [O1 field test](docs/o1-build.md)
