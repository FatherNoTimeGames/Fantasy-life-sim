# Design references

These are observations and design inferences. No code, assets, library or engine adopted.

## Brass Standard · read-only comparison

The earlier [campaign](https://github.com/FatherNoTimeGames/2D-TW-Merc/blob/403b65645132aae852aa43c0fb7666dc673a4ced/docs/campaign.md) proposed one forge order with either personal labor or paid staff and left broad civilian scope open. The [smith example](https://github.com/FatherNoTimeGames/2D-TW-Merc/blob/403b65645132aae852aa43c0fb7666dc673a4ced/docs/characters.md) let a siege outweigh ambition. The [later campaign](https://github.com/FatherNoTimeGames/2D-TW-Merc/blob/playable/bellford-hawkford/docs/campaign.md#professions) keeps the company central and sets civilian careers aside. Here, start with the worker choosing between employers.

Draw on [persistent lives](https://github.com/FatherNoTimeGames/2D-TW-Merc/blob/403b65645132aae852aa43c0fb7666dc673a4ced/docs/worlds.md), [witnesses and secrets](https://github.com/FatherNoTimeGames/2D-TW-Merc/blob/403b65645132aae852aa43c0fb7666dc673a4ced/docs/reputation.md), and [cultural dependence on magic](https://github.com/FatherNoTimeGames/2D-TW-Merc/blob/403b65645132aae852aa43c0fb7666dc673a4ced/docs/factions.md#civilization-depth-and-magic). A life continues offscreen, testimony can outlast memory and losing a specialist can change a settlement. See [magic](magic.md) for restoration and survival.

## What to borrow and where to stop

| Reference | Observed design | Application here |
| --- | --- | --- |
| [The Guild II Renaissance manual](https://shared.fastly.steamstatic.com/store_item_assets/steam/apps/39680/manuals/Gilde2RenManual_English.pdf?t=1754079349), sections 3–5, titles and reputation | Millers process grain. Rank affects access to office. Guild standing can affect construction. | Start with producers who need each other. Later let officeholders change who can bid on scarce public work. Leave classes and dynastic management open. |
| [Stardew Valley](https://www.stardewvalley.net/about/) and [watering](https://stardewvalleywiki.com/Watering_Cans) | People have recognizable schedules. Missing a watering day can delay growth. | Give each day a familiar rhythm and missed work a visible cost. Allow circumstances to break the routine. |
| [Kenshi](https://store.steampowered.com/app/233860/Kenshi/), [developer FAQ](https://lofigames.com/about/faq/) and [world states](https://lofigames.com/patch-notes/) | Ordinary starting power and collisions among factions coexist with explicit changes to towns and patrols after leaders fall. | Aim for equal rules. Verify that a specific loss changes local options through resources or authority. A changed town alone says little about offscreen simulation. |

## Approaches to evaluate

[Game AI Pro on utility considerations](https://www.gameaipro.com/GameAIPro3/GameAIPro3_Chapter13_Choosing_Effective_Utility-Based_Considerations.pdf) informs the short list of reasons for a choice. [SimPy's scheduling explanation](https://simpy.readthedocs.io/en/stable/topical_guides/time_and_scheduling.html) illustrates why simultaneous actions need a defined order. Neither requires adopting a framework.

[Dwarf Fortress](https://bay12games.com/dwarves/features.html) and its [community account of historical figures](https://dwarffortresswiki.org/index.php/Historical_figure) illustrate the tradeoff between extensive world history and individual records. Here, losing an ordinary relative's identity could break a player's story. Test cheaper updates before reducing people to counts.

## Historical trade and employment

[Christopher Dyer, Standards of Living in the Later Middle Ages, “The wage-earners”](https://www.cambridge.org/core/books/abs/standards-of-living-in-the-later-middle-ages/wageearners/FD4F413E2C27CE55E7B911D0B02DD6A9) distinguishes annual service from short-term labor. [Feeding the City: Medieval London and its Agrarian Hinterland](https://www.tandfonline.com/doi/pdf/10.1179/ldn.1991.16.1.3) describes direct trade between estates and merchants. [The English Wool Market, c.1230–1327, “Advance contracts for the sale of wool”](https://www.cambridge.org/core/books/abs/english-wool-market-c12301327/advance-contracts-for-the-sale-of-wool/8AC3F7C28DA9B8DD47BAE28220ADFC2D) documents contractual purchases of future wool. These support recurring employment, commercial relationships and advance agreements as possible institutions. They do not establish that ordinary traveling grain merchants made precise forecasts. See [merchant forecasts](o2-structure.md#merchant-forecasts) for the proposed abstraction.

## Emotion and personal memory

[Kensinger’s review](https://pubmed.ncbi.nlm.nih.gov/19421427/) describes an advantage for some details at the focus of a negative experience. [Pereira and colleagues](https://pubmed.ncbi.nlm.nih.gov/36480404/) found similar accuracy for remembering the source of positive and negative material across 85 experiments. [Research on personal recollections](https://pmc.ncbi.nlm.nih.gov/articles/PMC3260653/) also finds positive events often come to mind more frequently.

[Ritchie and colleagues’ study across ten cultures](https://pubmed.ncbi.nlm.nih.gov/24524255/) found that participants generally reported greater fading of unpleasant feelings than pleasant ones. [Separate work on personal importance and rehearsal](https://doi.org/10.1080/15298860600591222) found a smaller difference for personally important or unresolved experiences.

These studies address different aspects of remembering. The [slight retention preference](simulation.md#recalling-past-experiences) is a simulation design choice. The studies supply no universal multiplier or rule for how long someone holds a grudge.
