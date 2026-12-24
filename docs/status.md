# Status

**Current phase · Review before resuming development.** [P2.4](exploration.md) is the latest playable map prototype. Tanner reports that parts of play feel strange and wants to know whether early compromises survived changes in direction. The cause and the choice of foundation are open. Preserve both prototypes, assets and Git history. No implementation or restart is approved.

**Next task.** Read the [design index](README.md), distinguish intended behavior from experiments, then inspect both projects. Compare each mechanic with functional references. Weigh continuing, rebuilding selected systems and starting from a clean foundation on equal terms. Estimate rework, test risk and maintenance for a solo developer. Discuss the recommendation with Tanner and wait for approval before planning development. Agree on the smallest playable sequence before coding.

**Latest decisions.** [Steam Deck and input priorities](campaign.md#platform-and-controls) apply throughout development. Keep [replaceable 2.5D art](../godot/art/README.md) and separate simulation from presentation. Keep code simple enough to test and change one system at a time.

## What exists

| Project | Implemented at 3e9ac97 | Limits |
| --- | --- | --- |
| [P1 browser campaign](plan.md) · [Run](../README.md#play-p1) | Seeded 15-holding map, three fixed crowns, autonomous wars, truces, conquest, collapse, border jobs, reservations, company management, automatic battles, standing, history and one local save | One holding per turn. Waiting pays guard money. No upkeep. Direct standing changes. These are historical test rules. |
| [P2.4 Godot 4.8](exploration.md) · [Run](../README.md#explore-p24) | Seeded regions, biome controls, starting affiliations, roads and trails, continuous travel over a hidden grid, route estimates, five expertise profiles, camera tilt and replaceable art | One traveler and a travel clock. No advancing faction simulation, company economy, contracts, battles, settlement services, deliberate waiting or saves. |

**Integration gap.** These are independent programs. P1's campaign is absent from P2.4. Shared ideas do not establish shared code or a migration requirement. Neither demonstrates the intended persistent hero campaign.

## Known gaps and questions

- **Input and layout.** [Chart](../godot/ui/chart.gd) handles pointer, touch and magnification. No dedicated keyboard or gamepad map actions were found. [Project settings](../godot/project.godot) use an expanding 1152 × 720 base. [Screen tests](../godot/tests/screen.gd) cover three logical sizes and simulated input. Complete controller play, Deck readability, live GPU performance and physical touch remain unverified.
- **Travel.** The [P2.0 report](exploration.md#a-3d-landscape-with-pixel-art-scenery) described node-like movement. P2.4 accepts off-road points. Reproduce any remaining friction before attributing it to the grid. Auto is a heuristic. Trail marks can shift beside water while the route still follows the underlying cells. Profile switching stands in for [company expertise](map.md).
- **World.** Starting colors are affiliations. P2 has no territorial borders. The [territory overlay](exploration.md) awaits meaningful ownership. Map knowledge, stances, succession, magic and independent trade remain design work. Their release scope is open.
- **Scope.** The [merchant test](plan.md#proposed-merchant-route-experiment) is a proposal. No next slice, combat implementation, final balance, minimum display size or performance budget has been chosen. [Seed 53 and 199 trials](exploration.md#p24--ranges-and-biomes) remain useful evidence for review.

## Audits

**P2.4 milestone.** Reviewed changes since 194a510 against the design, links, imports, dependencies and P1 rebuild. Godot 4.8 headless tests cover both climate sliders, expertise and road costs, 108 regions, 54 river courses at two detail levels, 44,622 projected points and three screen sizes. Reviewed software previews on seeds 53 and 199. Physical controls, live GPU rendering and Android performance remain unverified.

**P2.3 milestone.** Reviewed the changes since ec3e573 against the design, project references, links, art imports and P1 rebuild. Godot 4.8 headless checks cover 54 river courses at both detail levels, 108 generated worlds, camera projection, input, travel and art overrides. Compared software views of seed 53 and inspected a second region. Live GPU output, physical touch and Android performance remain unverified.

**P2.2 milestone.** Reviewed changes since ca439dd against the design, project references, links, asset imports, P1 rebuild and automated tests. Headless checks covered 44,622 projected points at three pitches, 108 worlds, three viewport sizes and art overrides. Software previews used the mesh and sprite data. Physical touch, GPU output and tablet performance remain unverified.

**P2.1 milestone.** Reviewed the changes since 7949e68 against the design, source dependencies, links, Godot import, P1 rebuild and automated tests. In Godot 4.8 headless, 14,874 projected points on seed 53 returned to the correct ground positions. All 108 sampled worlds passed the travel checks. Three logical screen sizes, mouse input, synthetic touch, changing terrain settings and mid-step redirection were checked. A software preview used the generated mesh and sprites. Live GPU output, Android performance and physical touch remain unverified.

**P2.0 milestone.** Reviewed changes since 403b656 against the design, links, dependencies, P1 build and tests, Godot imports, map generation, path timing and headless scene controls. All 108 generated regions passed. Changing Lowland to Woodland changed the last-town-to-start path on 71 seeds. Checked UI bounds at 1152 × 720, 1152 × 864 and 1520 × 720. Inspected a generated map image. Live graphical UI and physical Android input remain unverified.

The last full audit was 3e9ac97 (P2.4). Use the latest commit headed `Audit:` as the baseline. Run `git log -1 --format=%h --grep='^Audit:'` for its ID and `git rev-list --count "$(git log -1 --format=%H --grep='^Audit:')..HEAD"` for the count. Repeat at 20 commits or the next milestone.

P1 audit at 8ae99b9 checked the design against the browser build, internal links, source dependencies, reproducible HTML and Git integrity. Chromium touch emulation covered seed 53, reserving, marching, fighting, save/load, purchases and history. Width checks passed at 390, 800, 900 and 1280 px. No physical tablet test yet. Across 200 seeded runs of 80 turns, 1,240 of 4,114 reserved travel steps ended in cancellation using the first eligible offer. This measures exposure per step, not player satisfaction or cancellation per job.
