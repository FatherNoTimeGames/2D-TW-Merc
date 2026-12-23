# Status

P1 • [Playtesting](plan.md) underway. Next prototype in design. [Run instructions](../README.md)

[Limited command during regeneration](factions.md#lichdom) is confirmed. Possession is optional pending balance tests. Specific undead stat penalties remain provisional. The [map experiment](plan.md) remains a proposal.

Known limits include a fixed 5 × 3 road grid with seeded terrain, garrisons and borders, fixed faction identities and opening wars, no upkeep, and one manual browser save. Travel can invalidate jobs. Local file storage depends on browser support.

Next task is to review the proposed merchant route test before expanding P1. Merchant combat avoidance remains open. Initial player feedback was “feels okay.” The P1 playtest threshold and impact of cancellations remain unverified.

Full audit through 7cb4c66 plus the possession clarification reviewed all design pages, internal links, the unchanged P1 build and simulation tests. Count commits with `git rev-list --count 7cb4c66..HEAD`. Repeat at 20 commits or the next milestone.

P1 audit at 8ae99b9 checked the design against the browser build, internal links, source dependencies, reproducible HTML and Git integrity. Chromium touch emulation covered seed 53, reserving, marching, fighting, save/load, purchases and history. Width checks passed at 390, 800, 900 and 1280 px. No physical tablet test yet. Across 200 seeded runs of 80 turns, 1,240 of 4,114 reserved travel steps ended in cancellation using the first eligible offer. This measures exposure per step, not player satisfaction or cancellation per job.
