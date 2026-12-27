# Fantasy Life Sim

**Confirmed direction · design phase.** In a generated medieval fantasy world, live one person's life. A baker may keep a family fed, cultivate a patron, pursue magic or enlist as one soldier in somebody else's war. The world continues when they stay home. There is no prescribed career or ending.

## What the simulation must earn

- **A life worth following.** Each person pursues needs and ambitions with the skills, personality, relationships, knowledge and history they have. Establish that their choices produce understandable stories in an autonomous world before adding control or combat. An observer can follow anyone, inspect causes, pause, change speed and read history.
- **A past with consequences.** Generate geography and connected settlements, cultures, kingdoms, economies, families and individuals. Combine [generated life histories and simulated prehistory](simulation.md#generated-life-history-and-simulated-prehistory) before play so a dispute, institution, friendship or missing relative has a cause and a present effect.
- **A world beyond the doorstep.** Realms can trade, negotiate, fight, change rulers and gain or lose territory. Migration, casualties, laws, prices and work carry those changes into ordinary lives. Simulate nearby lives closely and distant activity more cheaply while preserving consequential people, commitments and history across the boundary.
- **One set of rules.** Eventually replace an individual's choices with player decisions. Keep their knowledge, debts, skills, limitations and opportunities. A profession, business, public office or military posting should draw on shared actions and resources. Authority must come from circumstances in the world.
- **Magic with consequences.** Necromancy is one possible pursuit. Preserve the distinctions between restored capability, remembered identity, freedom, dependence on a caster and survival beyond bodily defeat. Explore other disciplines through equally consequential dependencies.

## Engine and platforms

**Confirmed.** Godot 4.8 stable. Prioritize Steam Deck and Android, with development primarily on Tanner's Android tablet. Support controller, touch and keyboard/mouse for the observer interface. Keep the simulation independent of its presentation so it can be inspected and tested across devices.

**O1 implementation.** GDScript, a simple Control-based interface, and the Compatibility renderer for the observer. Godot's [Android editor](https://docs.godotengine.org/en/stable/tutorials/editor/using_the_android_editor.html) has limitations and [does not support C#](https://godotengine.org/download/android/). Reassess the renderer when the game has actual visual requirements.

## Boundaries

These are long-term design goals. The first experiment must answer a much smaller question. The art direction, combat, player interface beyond O1, world size, time scale and 1.0 scope remain open. The [O1 prototype](observer.md) uses the agreed platform direction above.

This project is independent of Brass Standard. Its earlier proposals are reference material. No company command, campaign clock, species list, succession rules or technical stack transfers automatically.
