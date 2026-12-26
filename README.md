# Fantasy Life Sim · The Hamlet

A simulation-first medieval fantasy life sim, currently a four-person employment observer in Godot 4.8.

## Run on tablet or Steam Deck

Download the repository ZIP from GitHub, extract it in a writable folder such as Documents, then import the root [project.godot](project.godot) in Godot 4.8 Standard. Press Run Project (F5). No plugins or external assets are required. Use landscape orientation.

### O2a · Competitive hiring (default)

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
