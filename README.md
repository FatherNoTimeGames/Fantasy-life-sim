# Fantasy Life Sim · The Hamlet

A simulation-first medieval fantasy life sim, currently a four-resident trade and employment observer in Godot 4.8.

## Run on tablet or Steam Deck

Download the repository ZIP from GitHub, extract it in a writable folder such as Documents, then import the root [project.godot](project.godot) in Godot 4.8 Standard. Press Run Project (F5). No plugins or external assets are required. Use landscape orientation.

### O2b.1.4 · Foundation consolidation (default)

This is the same simulation as O2b.1.3, with one active scene and scripts organized by responsibility. Try the accepted scenarios.

1. Start on seed 2. Select Mara and open **Jobs**. She already works for Tobin. Compare day 2 after work with day 4 after dawn. What changed about her pay?
2. Choose **Seed…** and enter **37**. Follow Bren, open **Decision** and press **Step** twice. Compare Nell’s offer with his existing farm job. Step again, then open **Jobs** to see when he can start. Follow him through day 3.
3. Try **119** on day 6 for a different response to notice. **Next event** pauses on agreement changes and opens the Journal. **Next visit** advances to trade. The [accepted playtest guide](docs/o2b13-build.md) explains the choices.
4. Use taps, clicks or directional focus and Accept. Keyboard shortcuts are P (play/pause), Shift+Right (step), N (new seed) and R (restart).

To test a longer run, stop and open [the active observer scene](observer/observer.tscn). Select **HamletObserver** and set **Observation Days** to 14. On seed 2 check Mara’s pay after work on day 8. Expand **Employment** and try **Max Notice** of 0, then restart seed 37. Restore 2 for the original examples. **Text Pixels**, **History Days**, **Economy** and **Neutral Hiring** are also adjustable.

## Development

[Consolidation results and tests](docs/o2b14-build.md) · [Current status](docs/status.md) · [Design index](docs/README.md)

The active project has a single observer. Earlier builds are available in the [archive/o2b1.3 branch](https://github.com/FatherNoTimeGames/Fantasy-life-sim/tree/archive/o2b1.3) and the [exact preserved revision](https://github.com/FatherNoTimeGames/Fantasy-life-sim/tree/61430c255e99f3b112240c676ef25a1575667abb). Download that revision into a separate folder to run former scenes with F6. The [archived README](https://github.com/FatherNoTimeGames/Fantasy-life-sim/blob/61430c255e99f3b112240c676ef25a1575667abb/README.md) has the original instructions for O1 through O2b.1.3.

Keep new features in the active project. The archive remains unchanged.
