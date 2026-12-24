# Status

**Current milestone.** [P2.1 landscape and movement](exploration.md) is ready for a tablet playtest. [Run instructions](../README.md) · [P1 campaign test](plan.md)

**Confirmed.** Keep the seeded world and [campaign grid](map.md). Render full 3D terrain with pixel-art scenery. P2.0 felt tied to nodes. P2.1 accepts precise ground taps, follows arbitrary headings and offers a terrain-weighted route and a straight crossing. Sliders and a dropdown replace cycling through generation values.

**Next task.** On seed 53, zoom into the forest near Bellford. Pick a hillside, compare routes and redirect halfway. Check for missed taps, buildings hidden behind ridges and stutter on tablet. Discuss scale and readability before expanding. The [merchant test](plan.md#proposed-merchant-route-experiment) is provisional.

**Open and deferred.** Fixed camera angle, relief, terrain costs and expertise profiles are provisional. No other parties, tracking, stances or saves in this build. P1 remains a separate browser prototype with a single save. Its playtest threshold remains unverified.

## Audits

**P2.1 milestone.** Reviewed the changes since 7949e68 against the design, source dependencies, links, Godot import, P1 rebuild and automated tests. In Godot 4.8 headless, 14,874 projected points on seed 53 returned to the correct ground positions. All 108 sampled worlds passed the travel checks. Three logical screen sizes, mouse input, synthetic touch, changing terrain settings and mid-step redirection were checked. A software preview used the generated mesh and sprites. Live GPU output, Android performance and physical touch remain unverified.

**P2.0 milestone.** Reviewed changes since 403b656 against the design, links, dependencies, P1 build and tests, Godot imports, map generation, path timing and headless scene controls. All 108 generated regions passed. Changing Lowland to Woodland changed the last-town-to-start path on 71 seeds. Checked UI bounds at 1152 × 720, 1152 × 864 and 1520 × 720. Inspected a generated map image. Live graphical UI and physical Android input remain unverified.

The latest commit headed `Audit:` is the baseline, including this milestone. Run `git log -1 --format=%h --grep='^Audit:'` for its ID and `git rev-list --count "$(git log -1 --format=%H --grep='^Audit:')..HEAD"` for the count. Repeat at 20 commits or the next milestone.

P1 audit at 8ae99b9 checked the design against the browser build, internal links, source dependencies, reproducible HTML and Git integrity. Chromium touch emulation covered seed 53, reserving, marching, fighting, save/load, purchases and history. Width checks passed at 390, 800, 900 and 1280 px. No physical tablet test yet. Across 200 seeded runs of 80 turns, 1,240 of 4,114 reserved travel steps ended in cancellation using the first eligible offer. This measures exposure per step, not player satisfaction or cancellation per job.
