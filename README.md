# Fantasy Life Sim · The Hamlet

A simulation-first medieval fantasy life sim, currently a four-resident trade and employment observer in Godot 4.8.

## Run on tablet or Steam Deck

Download the repository ZIP from GitHub, extract it in a writable folder such as Documents, then import the root [project.godot](project.godot) in Godot 4.8 Standard. Press Run Project (F5). No plugins or external assets are required. Use landscape orientation.

### O2b.2a · Relationships (default)

1. Select **Seed…**, enter **16**, then follow Alys. Advance to day 4. Open **Relationships** and select Rowan or Mara. Use **Decision** after applications to see the employer and worker evaluations. Step through Hiring to see the choice.
2. Try seed **1** on day 1 for a contested offer where removing affection leaves the same match. Set **Observation Days** to 14 and try seed **73** on day 9 for a review in which Fen keeps Sera despite a predicted cost. See [playtest instructions and results](docs/o2b2a-build.md).
3. Select a Known or Noticed entry, inspect the two perspectives and recent causes, or tap **Follow person**. The observer can follow an unnamed entry without granting knowledge to the character. **Jobs** shows terms, reviews and wages. **Next event** stops on significant changes; **Next visit** advances to trade.
4. Use taps, clicks or directional focus and Accept. Keyboard shortcuts are P (play/pause), Shift+Right (step), N (new seed) and R (restart).

To tune the experiment, stop the project and select **HamletObserver** in [the active scene](observer/observer.tscn). Expand **Relationship Settings** and adjust **Affection Weight**. Set it to 0 for comparison, then restore 6. The settings also include impression duration, acquaintance threshold and prior contact chance. **Text Pixels**, **History Days**, **Observation Days**, **Economy** and **Employment** remain adjustable.

## Development

[Relationship results and tests](docs/o2b2a-build.md) · [Consolidation results](docs/o2b14-build.md) · [Current status](docs/status.md) · [Design index](docs/README.md)

The active project has a single observer. The [O2b.1.4 baseline](https://github.com/FatherNoTimeGames/Fantasy-life-sim/tree/c313455c1868b704455fd0e425526e4f367df690) is available at its exact revision. Earlier builds are available in the [archive/o2b1.3 branch](https://github.com/FatherNoTimeGames/Fantasy-life-sim/tree/archive/o2b1.3) and the [exact preserved revision](https://github.com/FatherNoTimeGames/Fantasy-life-sim/tree/61430c255e99f3b112240c676ef25a1575667abb). Download that revision into a separate folder to run former scenes with F6. The [archived README](https://github.com/FatherNoTimeGames/Fantasy-life-sim/blob/61430c255e99f3b112240c676ef25a1575667abb/README.md) has the original instructions for O1 through O2b.1.3.

Keep new features in the active project. The archive remains unchanged.
