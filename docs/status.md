# Status

P2 • [Map design](map.md) underway. P1 remains available for [playtesting](plan.md). [Run instructions](../README.md)

[Magical aptitude](characters.md#magical-aptitude), [variable magic](factions.md#civilization-depth-and-magic) and [major news](reputation.md#major-news) are confirmed design directions. Physical tracking is deferred. Godot 4.8 and the [merchant route experiment](plan.md) remain proposals.

Known limits include a fixed 5 × 3 road grid with seeded terrain, garrisons and borders, fixed faction identities and opening wars, no upkeep, and one manual browser save. Travel can invalidate jobs. Local file storage depends on browser support.

Next decision is the smallest playable P2 test. Confirmed future mechanics are not all required for P2. Forced March fatigue buildup remains open. Merchant combat avoidance remains open. Initial player feedback was “feels okay.” The P1 playtest threshold and impact of cancellations remain unverified.

Full audit through 6b1c777 plus this aptitude decision covered design consistency, local links, dependencies and P1 simulation tests. The rebuilt P1 HTML matched the committed file. Count from the audit commit with `git rev-list --count "$(git log -1 --format=%H --grep='^Audit:')..HEAD"`. Repeat at 20 commits or the next milestone.

P1 audit at 8ae99b9 checked the design against the browser build, internal links, source dependencies, reproducible HTML and Git integrity. Chromium touch emulation covered seed 53, reserving, marching, fighting, save/load, purchases and history. Width checks passed at 390, 800, 900 and 1280 px. No physical tablet test yet. Across 200 seeded runs of 80 turns, 1,240 of 4,114 reserved travel steps ended in cancellation using the first eligible offer. This measures exposure per step, not player satisfaction or cancellation per job.
