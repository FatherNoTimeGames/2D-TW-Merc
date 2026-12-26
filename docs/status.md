# Status

**Current phase · P3 and P4A awaiting playtest.** On `playable/bellford-hawkford`, F5 starts the [campaign trip](../README.md#play-the-first-trip). Open the [drill scene](../godot/battle.tscn) and use F6 for the [standalone sandbox](../README.md#play-p4a). The campaign and drill share no state.

**Next step.** Review each test when Tanner is ready. In [P4A](combat.md#playable-progression), compare four ranks with two. Can you predict when the line holds, explain a breakthrough and reform for another pass? Review feel, input and performance before P4B adds attacks and casualties.

**P3 test.** [Try two saves](../README.md#campaign-checkpoints). Wait inside Hawkford and return to both checkpoints. Check the date, location, arrival estimate, selected save and pacing.

**Recent decisions.** [Proving Grounds](combat.md#proving-grounds) will grow from the drill into a standalone skirmish game with a developer mode toggle. P4A remains the current build. The [clock](foundation.md#clock-and-waiting) has a 168-day year with no end date. Preserve [company leadership and automatic replenishment](campaign.md#military-service), [simple trait priorities](characters.md) and [returning to living commanders](worlds.md) for later milestones. Character switching is outside P3.

**Current limits.** Local saves only. P3 retains settlement ownership but has no scripted conquest, autonomous war, news, trade or tactical combat. Keep the [company demonstration](plan.md#company-demonstration) visual.

## Preserved experiments

| Project | Implemented at 3e9ac97 | Limits |
| --- | --- | --- |
| [P1 browser campaign](plan.md#p1--browser-campaign) · [Run](../README.md#play-p1) | Seeded 15-holding map, three fixed crowns, autonomous wars, truces, conquest, collapse, border jobs, reservations, Riders, Bows, Pikes, hiring, equipment, automatic battles, standing, history and one local save | One holding per turn. Waiting pays guard money. No upkeep. Direct standing changes. These are historical test rules. |
| [P2.4 Godot 4.8](exploration.md) · [Run](../README.md#explore-p24) | Seeded regions, biome controls, starting affiliations, roads and trails, continuous travel over a hidden grid, route estimates, five expertise profiles, camera tilt and replaceable art | One traveler and a travel clock. No advancing faction simulation, company economy, contracts, battles, settlement services, deliberate waiting or saves. |

**Integration gap.** Only P1 has contracts tied to a playable company. P4A tests regiments in isolation. The Godot campaign supports travel, waiting and independent checkpoints. It shares no campaign state with P1.

## Review findings

These observations describe P2.4 before the selective rebuild. See the [first trip](../README.md#play-the-first-trip) for the new interactions.

- **Selection.** On seed 53 at Fit zoom, [ground picking](../godot/ui/chart.gd) sent clicks on Hawkford's name to a trail and its building center to forest. Only the base selected the town in that comparison. Clicking the middle of the traveler planned a move. [P2.1](https://github.com/FatherNoTimeGames/2D-TW-Merc/commit/ca439dd) removed broad town capture to permit precise off-road selection.
- **Travel.** Across seeds 53 and 199 (Mountains 8 on 199), all 900 route plans across five profiles ended at the requested town centers. Auto never took longer than a legal straight crossing in that sample. This does not prove it finds the fastest route among all detours.
- **Presentation.** In headless layout checks, [the map viewport](../godot/view/terrain_view.gd) stayed at 1280 × 551 from 1080p to 4K at 16:9. The header and footer took 169 of 720 logical pixels. Larger temporary textures stayed anchored at three camera angles. Actual image quality and device performance remain unverified.

## Known gaps and questions

- **P4A.** [Contact and recovery](combat.md#p4a-implementation-and-limits) are provisional. Test physical Deck controls, touch, sprite readability and frame pacing at 2×. No live GPU check was available.
- **P3 input and layout.** Mouse, keyboard, controller buttons and touch were simulated. The five headless window sizes were 1280 × 800, 1920 × 1080, 2560 × 1080, 1600 × 1200 and 3840 × 2160. The 3D view now scales with display size up to the Inspector limit. Check physical Deck controls, sticks and triggers, touch accuracy, text size, frame pacing and GPU performance on hardware.
- **Route cost.** A single slow order can still delay input. The [planner](map.md#route-choice) skips candidates when even full speed cannot beat the current best. On this headless host the slowest of 90 plans took 63 ms in the final run, down from 196 ms in the first. Measure responsiveness again on the Deck.
- **P2.4 input and layout.** [Chart](../godot/ui/chart.gd) handles pointer, touch and magnification. No dedicated keyboard or gamepad map actions were found. [Project settings](../godot/project.godot) use an expanding 1152 × 720 base. [Screen tests](../godot/tests/screen.gd) cover three logical sizes and simulated input. Complete controller play, Deck readability, live GPU performance and physical touch remain unverified.
- **Travel.** [Trail markings](exploration.md#a-3d-landscape-with-pixel-art-scenery) can shift beside water while the route follows the original cells. The five profiles stand in for [company expertise](map.md#terrain-and-specialists). The precise long-distance road preference remains open pending playtesting.
- **World.** Town flags reflect saved owners in P3. The [territory overlay](exploration.md) awaits actual borders. Map knowledge, stances, succession, magic and independent trade remain design work. Their release scope is open.
- **Scope.** When to run the [art trial](combat.md#proving-grounds), the schedule for tactical AI, final balance, minimum display size and performance budget remain open. The [merchant test](plan.md#proposed-merchant-route-experiment) remains a proposal. Retain the [seed 53 and 199 trials](exploration.md#p24--ranges-and-biomes) for travel checks.

## Audits

**P4A milestone.** Audited [6f4c4cb](https://github.com/FatherNoTimeGames/2D-TW-Merc/commit/6f4c4cb68975ea5d5f0462db014f32e8c6aa9081) across 16 commits since the P3 audit marker. Reviewed the playable scope, roadmap, controls, launch paths and limits. Checked 14 Markdown files, 233 local references, 170 resource paths, 45 script IDs, imports and Git integrity. All nine [Godot checks](../README.md#godot-checks) passed headless on 4.8. P4A covered formation changes, held and penetrating charges, withdrawal, recovery, paused orders, speed parity and simulated input across six layouts. P3 restored a checkpoint across engine launches. P1 passed with byte-identical HTML. Live rendering, hardware performance and both player tests remain open.

**P3 milestone.** Audited [974142f](https://github.com/FatherNoTimeGames/2D-TW-Merc/commit/974142f5c376506f5a3b542f09308480566cc14f) one commit after [ffc4fe9](https://github.com/FatherNoTimeGames/2D-TW-Merc/commit/ffc4fe9afcc540b3e30c534ae222b97950968900). Checked all 13 Markdown files, local links and anchors, resource references, script IDs, imports and Git integrity. All seven [Godot checks](../README.md#godot-checks) passed headless on 4.8, including 90 routes, calendar rollovers, saved ownership, damaged file rejection, independent manual and automatic saves and simulated inputs. A separate engine launch restored a mid-route checkpoint with the same position and ETA. P1 passed and the rebuilt HTML matched byte for byte. Physical input, visual quality, device performance and P3 pacing still need a player test.

**First playable milestone.** Audited [80010f9](https://github.com/FatherNoTimeGames/2D-TW-Merc/commit/80010f9d6e0a2a166bf4d00bf0a577b2d79e12e9) across eight commits since [3e9ac97](https://github.com/FatherNoTimeGames/2D-TW-Merc/commit/3e9ac9774d6d475f41f396fee3085b9076346ff6). Checked all 12 Markdown files, local links, anchors, Godot references, script IDs, art imports and the original test files. All six [Godot checks](../README.md#godot-checks) passed headless. The route fixtures and 90 generated trips passed. Wider, higher-resolution traveler and keep replacements remained selectable at three zoom levels. P1 passed and its regenerated HTML matched byte for byte. Tanner subsequently approved movement and interactions. [Device checks](#known-gaps-and-questions) remain open.

**P2.4 milestone.** Reviewed changes since 194a510 against the design, links, imports, dependencies and P1 rebuild. Godot 4.8 headless tests cover both climate sliders, expertise and road costs, 108 regions, 54 river courses at two detail levels, 44,622 projected points and three screen sizes. Reviewed software previews on seeds 53 and 199. Physical controls, live GPU rendering and Android performance remain unverified.

**P2.3 milestone.** Reviewed the changes since ec3e573 against the design, project references, links, art imports and P1 rebuild. Godot 4.8 headless checks cover 54 river courses at both detail levels, 108 generated worlds, camera projection, input, travel and art overrides. Compared software views of seed 53 and inspected a second region. Live GPU output, physical touch and Android performance remain unverified.

**P2.2 milestone.** Reviewed changes since ca439dd against the design, project references, links, asset imports, P1 rebuild and automated tests. Headless checks covered 44,622 projected points at three pitches, 108 worlds, three viewport sizes and art overrides. Software previews used the mesh and sprite data. Physical touch, GPU output and tablet performance remain unverified.

**P2.1 milestone.** Reviewed the changes since 7949e68 against the design, source dependencies, links, Godot import, P1 rebuild and automated tests. In Godot 4.8 headless, 14,874 projected points on seed 53 returned to the correct ground positions. All 108 sampled worlds passed the travel checks. Three logical screen sizes, mouse input, synthetic touch, changing terrain settings and mid-step redirection were checked. A software preview used the generated mesh and sprites. Live GPU output, Android performance and physical touch remain unverified.

**P2.0 milestone.** Reviewed changes since 403b656 against the design, links, dependencies, P1 build and tests, Godot imports, map generation, path timing and headless scene controls. All 108 generated regions passed. Changing Lowland to Woodland changed the last-town-to-start path on 71 seeds. Checked UI bounds at 1152 × 720, 1152 × 864 and 1520 × 720. Inspected a generated map image. Live graphical UI and physical Android input remain unverified.

The latest full audit covers [6f4c4cb](https://github.com/FatherNoTimeGames/2D-TW-Merc/commit/6f4c4cb68975ea5d5f0462db014f32e8c6aa9081). Count new work from the commit headed `Audit: Verify P4A formation sandbox`. Run `git log -1 --format=%h --grep='^Audit:'` for the latest marker and `git rev-list --count "$(git log -1 --format=%H --grep='^Audit:')..HEAD"` for the count. Repeat at 20 commits or the next milestone.

P1 audit at 8ae99b9 checked the design against the browser build, internal links, source dependencies, reproducible HTML and Git integrity. Chromium touch emulation covered seed 53, reserving, marching, fighting, save/load, purchases and history. Width checks passed at 390, 800, 900 and 1280 px. No physical tablet test yet. Across 200 seeded runs of 80 turns, 1,240 of 4,114 reserved travel steps ended in cancellation using the first eligible offer. This measures exposure per step, not player satisfaction or cancellation per job.
