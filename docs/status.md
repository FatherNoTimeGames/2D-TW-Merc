# Status

**Current milestone.** [P2.4 ranges and biomes](exploration.md) is ready for a tablet check. [Run instructions](../README.md) · [Art guide](../godot/art/README.md) · [P1 campaign](plan.md)

**Confirmed.** Extend the landscape with more biomes, connected ranges, passes, erosion and waterfalls. Keep replaceable PNGs and universal road speed. The [faction overlay](exploration.md) is deferred until the simulation has borders.

**Next task.** Try [the two seed 53 trips](exploration.md#p24--ranges-and-biomes) and compare with seed 199. Can you spot the pass and predict a shortcut before planning? Check generation latency, frame rate and trail visibility on tablet.

**Open.** Biome coverage, travel costs, pitch limits and expertise profiles remain provisional. The next experiment is undecided. The [merchant test](plan.md#proposed-merchant-route-experiment) remains a proposal.

## Audits

**P2.4 milestone.** Reviewed changes since 194a510 against the design, links, imports, dependencies and P1 rebuild. Godot 4.8 headless tests cover both climate sliders, expertise and road costs, 108 regions, 54 river courses at two detail levels, 44,622 projected points and three screen sizes. Reviewed software previews on seeds 53 and 199. Physical controls, live GPU rendering and Android performance remain unverified.

**P2.3 milestone.** Reviewed the changes since ec3e573 against the design, project references, links, art imports and P1 rebuild. Godot 4.8 headless checks cover 54 river courses at both detail levels, 108 generated worlds, camera projection, input, travel and art overrides. Compared software views of seed 53 and inspected a second region. Live GPU output, physical touch and Android performance remain unverified.

**P2.2 milestone.** Reviewed changes since ca439dd against the design, project references, links, asset imports, P1 rebuild and automated tests. Headless checks covered 44,622 projected points at three pitches, 108 worlds, three viewport sizes and art overrides. Software previews used the mesh and sprite data. Physical touch, GPU output and tablet performance remain unverified.

**P2.1 milestone.** Reviewed the changes since 7949e68 against the design, source dependencies, links, Godot import, P1 rebuild and automated tests. In Godot 4.8 headless, 14,874 projected points on seed 53 returned to the correct ground positions. All 108 sampled worlds passed the travel checks. Three logical screen sizes, mouse input, synthetic touch, changing terrain settings and mid-step redirection were checked. A software preview used the generated mesh and sprites. Live GPU output, Android performance and physical touch remain unverified.

**P2.0 milestone.** Reviewed changes since 403b656 against the design, links, dependencies, P1 build and tests, Godot imports, map generation, path timing and headless scene controls. All 108 generated regions passed. Changing Lowland to Woodland changed the last-town-to-start path on 71 seeds. Checked UI bounds at 1152 × 720, 1152 × 864 and 1520 × 720. Inspected a generated map image. Live graphical UI and physical Android input remain unverified.

The latest commit headed `Audit:` is the baseline, including this milestone. Run `git log -1 --format=%h --grep='^Audit:'` for its ID and `git rev-list --count "$(git log -1 --format=%H --grep='^Audit:')..HEAD"` for the count. Repeat at 20 commits or the next milestone.

P1 audit at 8ae99b9 checked the design against the browser build, internal links, source dependencies, reproducible HTML and Git integrity. Chromium touch emulation covered seed 53, reserving, marching, fighting, save/load, purchases and history. Width checks passed at 390, 800, 900 and 1280 px. No physical tablet test yet. Across 200 seeded runs of 80 turns, 1,240 of 4,114 reserved travel steps ended in cancellation using the first eligible offer. This measures exposure per step, not player satisfaction or cancellation per job.
