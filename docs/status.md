# Status

**O2a · Competitive employment implemented, playtest in progress.** [Run O2a](../README.md#o2a--competitive-hiring-default) · [Build and results](o2a-build.md) · [Design](o2.md) · [Structure](o2-structure.md)

**Confirmed scope.** Four adults, two owners and two laborers. O1 remains accessible by running its root scene. O2a is now the default project scene.

**Verified.** 500-seed model comparisons, reversed resident order, economic invariants, conflict resolution, and both O1 regression suites. O2a observer checks pass headlessly. The [economy results](o2a-build.md#labor-and-economy-findings) reveal demand shortages and repeated selection: 159 of 500 seeds have at least one worker without a shift throughout the visible week; 67 in neutral hiring.

**Design update.** [Skills](simulation.md#skill-progression-and-aptitude) use open-ended scores and named tiers. Broad aptitudes can combine, with optional innate traits for exceptional talents or difficulties. The six example categories remain provisional. Learning and productivity gains diminish at high proficiency. Challenging work and understanding a failure can teach more than routine practice. [Skill rust and relearning](simulation.md#skill-progression-and-aptitude) preserve the previous peak for faster recovery. Tier boundaries, timing and rates remain provisional.

**Character design.** [Reflectiveness](simulation.md#reflectiveness) influences how often people question their assumptions. [Self-perception](simulation.md#self-perception) can remain mistaken indefinitely. O2a still derives claims from actual skill. [Compassion](simulation.md#personal-conscience) is a confirmed universal trait. Moral choices also depend on other traits, values, experience and beliefs. Population balance and labels remain provisional. [Personal values](simulation.md#personal-values) can evolve more slowly than relationships. [Activity interests](simulation.md#activity-interests) range from strong aversion to passion. Most start neutral. General preferences shape initial appeal, and experience can change interest in a specific activity. Repeated experiences can shift interests gradually, while a revelation can change them abruptly. Exact weights and triggers remain open.

**History.** [Starting relationships](simulation.md#relationships-over-time) combine generated experiences with simulated history. [Starting worldviews](simulation.md#experience-and-worldview) draw on upbringing, culture, religion and community. Individuals can disagree. Wider knowledge systems remain deferred beyond O2b.

**Next task.** Continue O2a playtesting; O2b is explicitly on hold until authorized. Review comprehension, vacancy scarcity and access to work first. The [hybrid learning aptitude direction](simulation.md#skill-progression-and-aptitude) is confirmed; a small progression experiment is proposed for O2b. O2b plans include [directional affection, trust and familiarity](simulation.md#relationships-over-time), [revelations](o2.md#revelations) (including mistaken beliefs and new or revised ambitions), and a specific-memory comparison. Numerical triggers and bonuses remain provisional. O2.5 is the scalability review before connecting settlements.

**O1 findings.** Tanner explained individual choices and identified a change in employment availability. The [playtest](o1-build.md#playtest--december-26-2026) and [favor counts](o1-build.md#opportunity-to-act-on-a-favor) support investigating who has a real opportunity to choose. O1 remains runnable through its own scene.

**Decisions.** [Steam Deck and Android tablet workflow](vision.md#engine-and-platforms). [Scheduled decisions](simulation.md#what-makes-a-person-choose), [evolving ambitions](simulation.md#personal-ambitions), [traits](simulation.md#traits) and [competing needs](simulation.md#competing-motivations) remain the design direction. O1 uses a narrow subset.

**Known limits.** O2a uses fixed family preference and skill as a proxy for craft interest rather than individual values and interests; the playtest identified these as explanation gaps. Actual skill does not yet grow through work. The economy is a fixed seven-day experiment. O2a can decline work but prolonged unemployment is present. O1 laborers always take an available shift. The physical tablet and Deck controls and rendered layout still need a device playtest. [Magic](magic.md), distant simulation and release scope remain open.

## Audits

Last full consistency review covered [da3926d](https://github.com/FatherNoTimeGames/Fantasy-life-sim/commit/da3926d2f1798d4d4b03c5f35042997766cf4fd3), 23 commits after 46b9d14. Checked design decisions, milestone status, internal links, Godot dependencies and test coverage. Aligned O2a playtest labels. Count from da3926d using Git history. Review affected links and dependencies every commit and repeat the audit after 20 commits or at the next major milestone.
