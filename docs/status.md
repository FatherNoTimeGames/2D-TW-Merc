# Status

**Current phase · Player test.** [Bellford to Hawkford](plan.md#first-playable-trip) is playable on `playable/bellford-hawkford`. [Run the trip](../README.md#play-the-first-trip) or launch the [old P2.4 scene](../README.md#explore-p24) separately.

**Stage 1.** [Map targets](../godot/ui/travel_map.gd) distinguish settlements, the hero and open ground. The [trip](../godot/world/company_trip.gd) keeps visits separate from passing through town.

**Stage 2.** The new [route comparison](map.md#route-choice) measures travel time across each surface and uses road distance to break ties. The five affinities are stand-ins, with one chosen per trip.

**Stage 3.** [Run the new trip](../README.md#play-the-first-trip). It has [shared map controls](../godot/ui/map_cursor.gd), a separate [town and company panel](../godot/ui/visit_panel.gd) and a commander affinity in setup. Local controls appear during a visit. P2.4 remains playable via Run Current Scene.

**Stage 4.** The [route checks](../godot/tests/trip.gd) and [interface checks](../godot/tests/trip_screen.gd) pass in Godot 4.8 headless. They cover travel time, input, arrival, inspection and automatic departure. See the [remaining device checks](#known-gaps-and-questions).

**Next task.** Play the [trip](plan.md#success-criteria-for-the-final-stage) on a real device. Where, if anywhere, did the company do something other than what the player intended? Discuss the result and remaining costs before expanding. Keep the [release target](campaign.md#release-direction) revisable.

**Recent decisions.** [One selection starts or redirects travel](map.md#map-orders), including automatic departure from town. The hero disappears during visits. [Company and town buttons](campaign.md#settlement-and-company-controls) keep actions accessible. The first rebuild uses a [visual company demonstration](plan.md#company-demonstration). [Steam Deck and input priorities](campaign.md#platform-and-controls) apply throughout development.

## Preserved experiments

| Project | Implemented at 3e9ac97 | Limits |
| --- | --- | --- |
| [P1 browser campaign](plan.md#p1--browser-campaign) · [Run](../README.md#play-p1) | Seeded 15-holding map, three fixed crowns, autonomous wars, truces, conquest, collapse, border jobs, reservations, Riders, Bows, Pikes, hiring, equipment, automatic battles, standing, history and one local save | One holding per turn. Waiting pays guard money. No upkeep. Direct standing changes. These are historical test rules. |
| [P2.4 Godot 4.8](exploration.md) · [Run](../README.md#explore-p24) | Seeded regions, biome controls, starting affiliations, roads and trails, continuous travel over a hidden grid, route estimates, five expertise profiles, camera tilt and replaceable art | One traveler and a travel clock. No advancing faction simulation, company economy, contracts, battles, settlement services, deliberate waiting or saves. |

**Integration gap.** Only P1 has functional contracts and regiments. The new Godot trip demonstrates menus and travel. It shares no campaign state with P1.

## Review findings

These observations describe P2.4 before the selective rebuild. See the [first trip](../README.md#play-the-first-trip) for the new interactions.

- **Selection.** On seed 53 at Fit zoom, [ground picking](../godot/ui/chart.gd) sent clicks on Hawkford's name to a trail and its building center to forest. Only the base selected the town in that comparison. Clicking the middle of the traveler planned a move. [P2.1](https://github.com/FatherNoTimeGames/2D-TW-Merc/commit/ca439dd) removed broad town capture to permit precise off-road selection.
- **Travel.** Across seeds 53 and 199 (Mountains 8 on 199), all 900 route plans across five profiles ended at the requested town centers. Auto never took longer than a legal straight crossing in that sample. This does not prove it finds the fastest route among all detours.
- **Presentation.** In headless layout checks, [the map viewport](../godot/view/terrain_view.gd) stayed at 1280 × 551 from 1080p to 4K at 16:9. The header and footer took 169 of 720 logical pixels. Larger temporary textures stayed anchored at three camera angles. Actual image quality and device performance remain unverified.

## Known gaps and questions

- **First playable input and layout.** Mouse, keyboard, controller buttons and touch were simulated. The five headless window sizes were 1280 × 800, 1920 × 1080, 2560 × 1080, 1600 × 1200 and 3840 × 2160. The 3D view now scales with display size up to the Inspector limit. Check physical Deck controls, sticks and triggers, touch accuracy, text size, frame pacing and GPU performance on hardware.
- **Route cost.** A single slow order can still delay input. The [planner](map.md#route-choice) skips candidates when even full speed cannot beat the current best. On this headless host the slowest of 90 plans took 63 ms in the final run, down from 196 ms in the first. Measure responsiveness again on the Deck.
- **P2.4 input and layout.** [Chart](../godot/ui/chart.gd) handles pointer, touch and magnification. No dedicated keyboard or gamepad map actions were found. [Project settings](../godot/project.godot) use an expanding 1152 × 720 base. [Screen tests](../godot/tests/screen.gd) cover three logical sizes and simulated input. Complete controller play, Deck readability, live GPU performance and physical touch remain unverified.
- **Travel.** [Trail markings](exploration.md#a-3d-landscape-with-pixel-art-scenery) can shift beside water while the route follows the original cells. The five profiles stand in for [company expertise](map.md#terrain-and-specialists). The precise long-distance road preference remains open pending playtesting.
- **World.** Starting colors are affiliations. P2 has no territorial borders. The [territory overlay](exploration.md) awaits meaningful ownership. Map knowledge, stances, succession, magic and independent trade remain design work. Their release scope is open.
- **Scope.** Combat implementation, final balance, minimum display size and performance budget remain open. The [merchant test](plan.md#proposed-merchant-route-experiment) remains a proposal. Retain the [seed 53 and 199 trials](exploration.md#p24--ranges-and-biomes) for travel checks.

## Audits

**First playable milestone.** Audited [80010f9](https://github.com/FatherNoTimeGames/2D-TW-Merc/commit/80010f9d6e0a2a166bf4d00bf0a577b2d79e12e9) across eight commits since [3e9ac97](https://github.com/FatherNoTimeGames/2D-TW-Merc/commit/3e9ac9774d6d475f41f396fee3085b9076346ff6). Checked all 12 Markdown files, local links, anchors, Godot references, script IDs, art imports and the original test files. All six [Godot checks](../README.md#godot-checks) passed headless. The route fixtures and 90 generated trips passed. Wider, higher-resolution traveler and keep replacements remained selectable at three zoom levels. P1 passed and its regenerated HTML matched byte for byte. The [device checks](#known-gaps-and-questions) and Tanner's verdict on the trip remain open.

**P2.4 milestone.** Reviewed changes since 194a510 against the design, links, imports, dependencies and P1 rebuild. Godot 4.8 headless tests cover both climate sliders, expertise and road costs, 108 regions, 54 river courses at two detail levels, 44,622 projected points and three screen sizes. Reviewed software previews on seeds 53 and 199. Physical controls, live GPU rendering and Android performance remain unverified.

**P2.3 milestone.** Reviewed the changes since ec3e573 against the design, project references, links, art imports and P1 rebuild. Godot 4.8 headless checks cover 54 river courses at both detail levels, 108 generated worlds, camera projection, input, travel and art overrides. Compared software views of seed 53 and inspected a second region. Live GPU output, physical touch and Android performance remain unverified.

**P2.2 milestone.** Reviewed changes since ca439dd against the design, project references, links, asset imports, P1 rebuild and automated tests. Headless checks covered 44,622 projected points at three pitches, 108 worlds, three viewport sizes and art overrides. Software previews used the mesh and sprite data. Physical touch, GPU output and tablet performance remain unverified.

**P2.1 milestone.** Reviewed the changes since 7949e68 against the design, source dependencies, links, Godot import, P1 rebuild and automated tests. In Godot 4.8 headless, 14,874 projected points on seed 53 returned to the correct ground positions. All 108 sampled worlds passed the travel checks. Three logical screen sizes, mouse input, synthetic touch, changing terrain settings and mid-step redirection were checked. A software preview used the generated mesh and sprites. Live GPU output, Android performance and physical touch remain unverified.

**P2.0 milestone.** Reviewed changes since 403b656 against the design, links, dependencies, P1 build and tests, Godot imports, map generation, path timing and headless scene controls. All 108 generated regions passed. Changing Lowland to Woodland changed the last-town-to-start path on 71 seeds. Checked UI bounds at 1152 × 720, 1152 × 864 and 1520 × 720. Inspected a generated map image. Live graphical UI and physical Android input remain unverified.

The latest full audit covers [80010f9](https://github.com/FatherNoTimeGames/2D-TW-Merc/commit/80010f9d6e0a2a166bf4d00bf0a577b2d79e12e9). Count new work from the commit headed `Audit: Verify the first playable trip`. Run `git log -1 --format=%h --grep='^Audit:'` for the latest marker and `git rev-list --count "$(git log -1 --format=%H --grep='^Audit:')..HEAD"` for the count. Repeat at 20 commits or the next milestone.

P1 audit at 8ae99b9 checked the design against the browser build, internal links, source dependencies, reproducible HTML and Git integrity. Chromium touch emulation covered seed 53, reserving, marching, fighting, save/load, purchases and history. Width checks passed at 390, 800, 900 and 1280 px. No physical tablet test yet. Across 200 seeded runs of 80 turns, 1,240 of 4,114 reserved travel steps ended in cancellation using the first eligible offer. This measures exposure per step, not player satisfaction or cancellation per job.
