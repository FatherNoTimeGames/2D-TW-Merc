# Status

**Current milestone.** [P2.0 exploration](exploration.md) is ready for a landscape tablet playtest. [Run instructions](../README.md) · [P1 campaign test](plan.md)

**Confirmed.** Use [Godot 4.8 and GDScript](map.md) for the new map. Keep the browser campaign separate so we can test travel before combining systems. [Major news](reputation.md#major-news), [magical aptitude](characters.md#magical-aptitude) and [variable magic](factions.md#civilization-depth-and-magic) are confirmed for later work.

**Next task.** Try Bellford to Stonewatch, then a second seed. Can you predict the faster route and find another destination worth exploring? Check label readability and gesture comfort. Discuss the results before choosing the next phase. The [merchant experiment](plan.md#proposed-merchant-route-experiment) is provisional.

**Open and deferred.** The profiles and terrain costs are provisional. See [P2 limits](exploration.md). Physical tracking is deferred. Fatigue buildup and merchant combat avoidance remain open. P1 feedback was “feels okay.” Its playtest threshold remains unverified. P1 uses a fixed 5 × 3 grid, fixed kingdoms, no upkeep and one browser save.

## Audits

**P2.0 milestone.** Reviewed changes since 403b656 against the design, links, dependencies, P1 build and tests, Godot imports, map generation, path timing and headless scene controls. All 108 generated regions passed. Changing Lowland to Woodland changed the last-town-to-start path on 71 seeds. Checked UI bounds at 1152 × 720, 1152 × 864 and 1520 × 720. Inspected a generated map image. Live graphical UI and physical Android input remain unverified.

The latest commit headed `Audit:` is the baseline, including this milestone. Run `git log -1 --format=%h --grep='^Audit:'` for its ID and `git rev-list --count "$(git log -1 --format=%H --grep='^Audit:')..HEAD"` for the count. Repeat at 20 commits or the next milestone.

P1 audit at 8ae99b9 checked the design against the browser build, internal links, source dependencies, reproducible HTML and Git integrity. Chromium touch emulation covered seed 53, reserving, marching, fighting, save/load, purchases and history. Width checks passed at 390, 800, 900 and 1280 px. No physical tablet test yet. Across 200 seeded runs of 80 turns, 1,240 of 4,114 reserved travel steps ended in cancellation using the first eligible offer. This measures exposure per step, not player satisfaction or cancellation per job.
