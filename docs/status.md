# Status

P1 • [Playtesting](plan.md) underway. Next prototype in design. [Run instructions](../README.md)

Recent decisions include [generated cultures and army composition](factions.md), [single-band map travel](campaign.md) and [player challenges, independent discovery and short campaign summaries](reputation.md). The working title, crown names, costs and balance are placeholders. No tactical battles.

Known limits include a fixed 5 × 3 road grid with seeded terrain, garrisons and borders, fixed faction identities and opening wars, no upkeep, and one manual browser save. Travel can invalidate jobs. Local file storage depends on browser support.

Next decision is how to control movement and time on the campaign map. Initial player feedback was “feels okay.” The P1 playtest threshold and impact of cancellations remain unverified.

Audit baseline 8ae99b9. Count commits with `git rev-list --count 8ae99b9..HEAD`. Repeat at 20 commits or the next milestone.

P1 audit at 8ae99b9 checked the design against the browser build, internal links, source dependencies, reproducible HTML and Git integrity. Chromium touch emulation covered seed 53, reserving, marching, fighting, save/load, purchases and history. Width checks passed at 390, 800, 900 and 1280 px. No physical tablet test yet. Across 200 seeded runs of 80 turns, 1,240 of 4,114 reserved travel steps ended in cancellation using the first eligible offer. This measures exposure per step, not player satisfaction or cancellation per job.
