# Status

P1 • [Playtesting](plan.md) underway. Next prototype in design. [Run instructions](../README.md)

[Campaign direction](campaign.md) includes lifetime limits on mastery and player-chosen succession after death. Both are planned for future development. Supporting professions first is the preferred sequence. The [map experiment](plan.md) is a proposal. P1 still uses turns and has no goods market.

Known limits include a fixed 5 × 3 road grid with seeded terrain, garrisons and borders, fixed faction identities and opening wars, no upkeep, and one manual browser save. Travel can invalidate jobs. Local file storage depends on browser support.

Next decision is who qualifies as a [successor](campaign.md), including when the hero dies early. Merchant combat avoidance remains open. Initial player feedback was “feels okay.” The P1 playtest threshold and impact of cancellations remain unverified.

Audit baseline 8ae99b9. Count commits with `git rev-list --count 8ae99b9..HEAD`. Repeat at 20 commits or the next milestone.

P1 audit at 8ae99b9 checked the design against the browser build, internal links, source dependencies, reproducible HTML and Git integrity. Chromium touch emulation covered seed 53, reserving, marching, fighting, save/load, purchases and history. Width checks passed at 390, 800, 900 and 1280 px. No physical tablet test yet. Across 200 seeded runs of 80 turns, 1,240 of 4,114 reserved travel steps ended in cancellation using the first eligible offer. This measures exposure per step, not player satisfaction or cancellation per job.
