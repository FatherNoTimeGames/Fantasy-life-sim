# O2b.1.4 · Foundation consolidation

**Historical build.** To reproduce its original parity checks, use the [preserved O2b.1.4 revision](https://github.com/FatherNoTimeGames/Fantasy-life-sim/tree/c313455c1868b704455fd0e425526e4f367df690). The active project now uses O2b.2a, which intentionally changes decisions and has its own [results](o2b2a-build.md).

**Implemented and verified headlessly.** [Run](../README.md) · [Design](o2-structure.md#o2b14-foundation-consolidation) · [Status](status.md)

This milestone asks whether we can work on one active project while preserving the behavior of O2b.1.3. No relationship mechanics were added. The accepted employment and economy scenarios still apply.

## Active project

| Responsibility | File |
| --- | --- |
| World creation, clock, local scheduling, production, needs and dated events | [Hamlet](../simulation/hamlet.gd) |
| Personal values and interests | [Motivations](../simulation/characters/motivations.gd) |
| Applicant and employer choices | [Hiring](../simulation/employment/hiring.gd) |
| Offers, agreement terms and review settings | [Terms](../simulation/employment/terms.gd) |
| Outstanding wages and repayments | [Payroll](../simulation/employment/payroll.gd) |
| Economy settings and merchant route | [Settings](../simulation/economy/settings.gd), [Route](../simulation/economy/route.gd) |
| Observer controls, inspector, jobs, market and journal | [Observer](../observer/observer.gd), [Scene](../observer/observer.tscn) |

The hamlet and observer each have one implementation. Named helper methods retain the order of operations from the accepted build. Existing small modules remain independent. The hamlet still coordinates state changes and events in one script, grouped by responsibility. Extract further modules when a concrete system benefits. The consolidation reduces production scripts from 15 to 8 and production code from 2,582 to 1,894 lines. One scene replaces the six historical entry points.

## Archived builds

The [archive/o2b1.3 branch](https://github.com/FatherNoTimeGames/Fantasy-life-sim/tree/archive/o2b1.3) points to the verified [pre-consolidation revision](https://github.com/FatherNoTimeGames/Fantasy-life-sim/tree/61430c255e99f3b112240c676ef25a1575667abb). It contains all six scenes and their tests. Download that revision into a separate folder and follow its [original README](https://github.com/FatherNoTimeGames/Fantasy-life-sim/blob/61430c255e99f3b112240c676ef25a1575667abb/README.md) to run earlier experiments. The available GitHub connection supports archive branches but does not expose Git tag creation. The commit hash provides a fixed reference. Keep the archive branch unchanged.

## Verification

Godot 4.8 stable (6b1d9928d), headless on Linux. Capture the baseline before editing the simulation. [Reference hashes](../tests/o2b13_reference.tsv) contain five SHA-256 fingerprints per seed for seeds 1–500. They cover generation without prehistory, generation with two prior days, and completed days 7, 30 and 90 of the same 90-day run. Each fingerprint includes all scripted world data, event records, random state, route and ledger. Day 7, 30 and 90 snapshots also include formatted journal text. Sorting outer property names keeps comparison independent of field declaration order. Inner collection order is preserved. All 2,500 fingerprints match.

The [metrics report](../tests/metrics.gd) also reproduced every aggregate row of the O2b.1.3 employment comparison. Selected values are shown below.

| Metric | Day 7 | Day 30 | Day 90 |
| --- | ---: | ---: | ---: |
| Worked shifts | 4,772 | 20,355 | 60,239 |
| Worker-days with current pay | 4,862 | 23,158 | 71,722 |
| Missed meals across residents | 527 | 1,575 | 4,023 |
| Runs with a week without current pay | 12 | 77 | 180 |
| First shifts between previously unfamiliar employer-worker pairs | 233 | 312 | 380 |

The full [O2b.1.3 results](o2b13-build.md#results) retain the comparison against daily hiring.

To run the checks from the active project root:

~~~sh
godot --headless -s tests/parity.gd
godot --headless -s tests/decisions.gd
godot --headless -s tests/economy.gd
godot --headless -s tests/employment.gd
godot --headless -s tests/observer.gd
godot --headless -s tests/ui_parity.gd
godot --headless -s tests/metrics.gd
~~~

The decision tests retain controlled hiring and motivation checks. Economy tests retain forecast isolation, allocation, merchant limits, varied prehistory, reconciliation and event jump equivalence. Employment tests retain guaranteed and variable arrangements, switching, notice, partial pay, repayment after separation and distress scenarios. Observer tests cover focus, pointer interaction, layout, 200 generated character sheets, navigation, seed entry, speed and long observation.

The UI fingerprint compares visible text, visibility, positions, sizes, font sizes and button states at the first and last page of each relevant view throughout seven days for seeds 2, 37 and 119. Only the displayed version string is normalized. It matches the original headless observer. This check is tied to the reference engine and layout. It does not measure physical device input or actual rendered pixels.

**Future comparisons.** The full original test suites and cross-version scripts remain in the archive. The active parity fixture verifies the maintenance milestone. O2b.2a will intentionally change outcomes, so use the reference for comparison and retain tests of unaffected behavior without enforcing identical outcomes for new relationship decisions.

**Playtest accepted.** The user reported that the build feels unchanged and approved continuing design. The tested device and input coverage were not specified. Touch, controller feel and physical readability on Android and Steam Deck remain unverified. Continue O2b.2a with relationships, starting history and employment choices. No scalability work or additional features were introduced.
