# Status

P1 • [Playtesting](plan.md) underway. Next prototype in design. [Run instructions](../README.md)

[Selectable resurrection levels](factions.md#necromancy), covert agents and [lichdom](factions.md#lichdom) are confirmed for future development. Specific undead stat penalties remain provisional. The [map experiment](plan.md) remains a proposal.

Known limits include a fixed 5 × 3 road grid with seeded terrain, garrisons and borders, fixed faction identities and opening wars, no upkeep, and one manual browser save. Travel can invalidate jobs. Local file storage depends on browser support.

Next decision is whether ascending to [lichdom](factions.md#lichdom) breaks the bond to the caster who raised the new lich. Merchant combat avoidance remains open. Initial player feedback was “feels okay.” The P1 playtest threshold and impact of cancellations remain unverified.

Audit baseline 8ae99b9. Count commits with `git rev-list --count 8ae99b9..HEAD`. Repeat at 20 commits or the next milestone.

P1 audit at 8ae99b9 checked the design against the browser build, internal links, source dependencies, reproducible HTML and Git integrity. Chromium touch emulation covered seed 53, reserving, marching, fighting, save/load, purchases and history. Width checks passed at 390, 800, 900 and 1280 px. No physical tablet test yet. Across 200 seeded runs of 80 turns, 1,240 of 4,114 reserved travel steps ended in cancellation using the first eligible offer. This measures exposure per step, not player satisfaction or cancellation per job.
