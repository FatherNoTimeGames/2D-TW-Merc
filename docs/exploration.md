# P2.1 · Exploring a generated world

**Confirmed milestone.** Build a separate Godot 4.8 project. Keep [P1](../README.md#play-p1) available to test the mercenary loop. P2 isolates [geography and movement](map.md) so we can evaluate the map before attaching a simulation.

**Question.** Does the landscape make you want to explore and give you a reason to change your route?

1. Generate a repeatable region with coasts, rivers, plains, forests and mountains. Place settlements and connect them by practical roads. Use original placeholder pixel art and banners.
2. Pan and zoom. Select one traveler, preview a trip and follow it across the terrain. Stop or change course. Compare the same destination with different terrain expertise.
3. **Provisional exit test.** On two seeds, name somewhere you want to visit based on the landscape. Predict whether a road or shortcut is faster and explain one change of route after switching expertise. Verify that the clock matches the preview, destinations stay reachable and touch controls feel comfortable. Discuss results before expanding.

**Boundary.** All routes are visible here. Factions are starting markers only. No character simulation, fog, other parties, stances, trading, diplomacy, combat or persistent saves. The [merchant experiment](plan.md#proposed-merchant-route-experiment) remains a proposal.

## P2.1 · A 3D landscape with pixel-art scenery

**Playtest finding.** Travel felt tied to nodes. P2.0 used weighted cells but captured nearby taps for town icons and labels, rounded other targets to cell centers and followed eight headings. The earlier town-to-town tests missed this.

**Confirmed direction.** Build real 3D terrain with pixel-art trees, buildings and travelers. Keep the generator, hidden movement grid, exact off-road destinations and revised generation controls. Replacing the presentation lets us test depth without discarding the campaign work.

**Provisional camera.** Start with a fixed, inclined orthographic view. Build a height field from the generated terrain. Use the mesh surface to place scenery, draw the route and interpret taps on slopes. Keep the campaign clock and travel costs independent of visual exaggeration. Revisit rotation and perspective after testing how clearly passes, roads and settlements read on a tablet.

**Provisional test.** Pick a point in a forest, then an unmarked point in the mountains. Can you reach both exact spots without using a settlement, see the slowdown and redirect partway without snapping? Compare a terrain-aware route with a straight crossing. Change settings from the generation screen and check the preview before starting over. Test this before revisiting patrols or stances.

## Playtest notes

**Implemented.** [Run the map](../README.md#explore-p21). Generator version 1 keeps the seed and configuration in the current region. Three sizes range from 92 × 56 to 136 × 82 travel cells. A dropdown selects the region size. Sliders set realm count and terrain intensity. Mountain and forest settings 1, 5 and 9 match the previous Low, Medium and High. Intermediate levels interpolate the generation thresholds. Two to six starting realms draw from the eligible races. Several realms can share a race. Colors indicate starting affiliation only. The same seed and settings reproduce the region on the tested Godot build.

**Provisional.** Keep one connected mainland. Mountain runoff follows low-cost routes to shore. Rivers can be forded slowly or crossed by road at full speed. Towns favor open ground. Roads penalize slope, mountains, water and long forest crossings. Dotted trails weight directness more heavily. All land is traversable. No boats or hidden trail knowledge in this test.

**Implemented movement.** Pick a point on the actual surface. Town icons and labels no longer capture adjacent taps. The position is continuous, including when changing direction during a step. Auto uses a weighted A* corridor and skips grid centers where an unobstructed straight segment costs no extra time. It is a heuristic. Straight takes the direct line when it stays on land. Each new destination starts on Auto. Compare both before moving.

Both modes charge for the distance inside each terrain cell. A road costs six campaign minutes per cell at the default settings. The speed readout is relative to road speed. A new destination or expertise change pauses travel. The clock starts at 08:00 and stops at arrival. Switchable Lowland, Woodland and Highland profiles remain placeholders for testing expertise.

| Seed 53 defaults, Bellford to Stonewatch center | Road share | Trip | Arrival |
| --- | --- | --- | --- |
| Lowland, Auto | 32% | 5 h 39 min | 13:39 |
| Lowland, Straight | 23% | 6 h 12 min | 14:12 |
| Woodland, Auto | 68% | 4 h 44 min | 12:44 |

Times vary with the exact point tapped. Woodland expertise makes a forest crossing cheap enough to join the southern road earlier. Repeat away from towns before deciding whether to expand.

## Code guide

- [Settings](../godot/world/settings.gd), [generator](../godot/world/generator.gd) and [region](../godot/world/region.gd) remain independent of presentation. [Travel costs](../godot/world/travel_rules.gd) are editable on Expedition. [Terrain path](../godot/world/terrain_path.gd) measures individual crossings. [Journey](../godot/world/journey.gd) owns position, ETA and clock.
- [Landscape](../godot/view/landscape.gd) builds a shaded triangle mesh and maps taps back onto it. [Terrain view](../godot/view/terrain_view.gd) renders the camera, two batches of tree cutouts, town sprites and traveler. [Atlas](../godot/ui/atlas.gd) makes original pixel textures. Terrain shading is baked. Rotation would require updating the projection and tree orientation.
- [Setup](../godot/ui/setup.gd) previews the region. [Chart](../godot/ui/chart.gd) handles map input and overlays. [Main](../godot/main.gd) connects them.
- [World checks](../godot/tests/world.gd) cover seed replay, mesh projection, continuous movement, sea barriers, surface costs, generated roads and timing. [Screen checks](../godot/tests/screen.gd) exercise controls, camera projection, layout and playback.
