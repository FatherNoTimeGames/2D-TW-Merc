# P2.0 · Exploring a generated world

**Confirmed milestone.** Build a separate Godot 4.8 project. Keep [P1](../README.md#play-p1) available to test the mercenary loop. P2.0 isolates [geography and movement](map.md) so we can evaluate the map before attaching a simulation.

**Question.** Does the landscape make you want to explore and give you a reason to change your route?

1. Generate a repeatable region with coasts, rivers, plains, forests and mountains. Place settlements and connect them by practical roads. Use original placeholder pixel art and banners.
2. Pan and zoom. Select one traveler, preview a trip and follow it across the terrain. Stop or change course. Compare the same destination with different terrain expertise.
3. **Provisional exit test.** On two seeds, name somewhere you want to visit based on the landscape. Predict whether a road or shortcut is faster and explain one change of route after switching expertise. Verify that the clock matches the preview, destinations stay reachable and touch controls feel comfortable. Discuss results before expanding.

**Boundary.** All routes are visible here. Factions are starting markers only. No character simulation, fog, other parties, stances, trading, diplomacy, combat or persistent saves. The [merchant experiment](plan.md#proposed-merchant-route-experiment) remains a proposal.

## Playtest notes

**Implemented.** [Run the map](../README.md#explore-p20). Generator version 1 keeps the seed and configuration in the current region. Three sizes range from 92 × 56 to 136 × 82 travel cells. Two to six starting realms draw from the eligible races. Several realms can share a race. Colors indicate starting affiliation only. The same seed and settings reproduce the region on the tested Godot build.

**Provisional.** Keep one connected mainland. Mountain runoff follows low-cost routes to shore. Rivers can be forded slowly or crossed by road at full speed. Towns favor open ground. Roads penalize slope, mountains, water and long forest crossings. Dotted trails weight directness more heavily. All land is traversable. No boats or hidden trail knowledge in this test.

**Provisional travel.** Use switchable Lowland, Woodland and Highland expertise to test affinities without deciding racial balance. Changing expertise or destination pauses travel. Finish any partial step before changing direction. The preview reports distance shares by surface. A single weighted grid drives the fastest path, ETA and clock. Travel starts at 08:00. Manual pause and arrival freeze time.

| Seed 53 with defaults, Bellford to Stonewatch | Road share | Trip | Arrival |
| --- | --- | --- | --- |
| Lowland | 42% | 5 h 40 min | 13:40 |
| Woodland | 70% | 4 h 44 min | 12:44 |

Woodland expertise makes a forest crossing cheap enough to join the southern road earlier. Check whether the change makes sense from the map alone. Repeat on a fresh seed before deciding whether to add the next system.

## Code guide

- [Settings](../godot/world/settings.gd), [generator](../godot/world/generator.gd) and [region](../godot/world/region.gd) contain no UI. [Travel costs](../godot/world/travel_rules.gd) are editable on Expedition. [Journey](../godot/world/journey.gd) owns path and clock state.
- [Setup](../godot/ui/setup.gd) previews the region. [Atlas](../godot/ui/atlas.gd) paints a cached texture from original pixel patterns. [Chart](../godot/ui/chart.gd) handles map input and overlays. [Main](../godot/main.gd) connects them.
- [World checks](../godot/tests/world.gd) cover reproducibility, roads, exclusion rules, settings, path changes and exact arrival. [Screen checks](../godot/tests/screen.gd) exercise scene layout, pointer input and playback.
