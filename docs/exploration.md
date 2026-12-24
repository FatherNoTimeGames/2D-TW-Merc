# P2.4 · Exploring a generated world

**Prototype scope.** This page describes the preserved P2 experiments. See [map orders](map.md#map-orders) for intended interactions and [the new trip](../README.md#play-the-first-trip) for the playable rebuild. P2 is a separate Godot 4.8 project. Keep [P1](../README.md#play-p1) available to test the mercenary loop. P2 isolates [geography and movement](map.md) so we can evaluate the map before attaching a simulation.

**Question.** Does the landscape make you want to explore and give you a reason to change your route?

1. Generate a repeatable region with coasts, rivers, plains, forests and mountains. Place settlements and connect them by practical roads. Use original placeholder pixel art and banners.
2. Pan and zoom. Select one traveler, preview a trip and follow it across the terrain. Stop or change course. Compare the same destination with different terrain expertise.
3. **Provisional exit test.** On two seeds, name somewhere you want to visit based on the landscape. Predict whether a road or shortcut is faster and explain one change of route after switching expertise. Verify that the clock matches the preview, destinations stay reachable and touch controls feel comfortable. Discuss results before expanding.

**Boundary.** All routes are visible here. Factions are starting markers only. No character simulation, fog, other parties, stances, trading, diplomacy, combat or persistent saves. The [merchant experiment](plan.md#proposed-merchant-route-experiment) remains a proposal.

## A 3D landscape with pixel-art scenery

**Playtest finding.** Travel felt tied to nodes. P2.0 used weighted cells but captured nearby taps for town icons and labels, rounded other targets to cell centers and followed eight headings. The earlier town-to-town tests missed this.

**Confirmed direction.** Build real 3D terrain with pixel-art trees, buildings and travelers. Keep the generator, hidden movement grid, exact off-road destinations and revised generation controls. Replacing the presentation lets us test depth without discarding the campaign work.

**P2.2 scope.** Allow the artist to replace map art without changing code, tilt the camera vertically and make the terrain a little finer. Keep the orthographic view. Use the same height field for scenery, paths and taps. Keep campaign time and travel costs independent of visual changes. Horizontal rotation and perspective remain deferred.

**Implemented.** [Art templates and replacement instructions](../godot/art/README.md) cover the PNGs and optional Inspector overrides. The camera tilts from 45° to 70° above the ground, starting at 52°. The range is provisional. Limiting back slopes keeps every point reachable at the lowest pitch. A shared projection drives tap detection, camera movement and labels. The preview keeps its own angle.

**Terrain detail.** At detail 2 the renderer inserts half-cell samples with small seeded variations in relief. This quadruples the surface triangle count. Detail 1 uses one sample per grid point. The generation grid and travel costs are identical in both modes.

**P2.3 visual test.** The seed 53 headwater beside the eastern peak looked square. Neighboring mountains had nearly identical outlines and snow caps. Vary the landforms, carve the stream into the display mesh and make a trail sharing its course visible along the bank. Keep the same travel grid, settlement sites, editable textures and exact ground picking. Compare the two peaks from the same camera position at both pitch limits.

**Implemented in P2.3.** A separate seeded pass shapes pointed summits, curving ridges and broad shelves on the existing heightmap. Elevation and local variation control snow and exposed rock. The riverbed cuts through the mesh from a pool at the source. Each centerline sample stays level or descends toward the coast. Soft bends and varying widths break up the grid in the water texture.

**Provisional.** Where a trail and river shared five cells on seed 53, their markings obscured each other. Draw the trail dots along one bank when they overlap a stream. The offset can reach about one cell near a pool. The trip and terrain cost still use the original cells. Check whether the gold route line and trail are easy to follow together.

**Deferred overlays.** The first requested overlay is faction territory. Revisit after the simulation owns actual borders. Current town affiliations alone cannot establish a border.

**Provisional test.** Replace one tree, change pitch above a mountain pass, and tap the same destination at each angle. The replacement should stay grounded and retain its proportions. Directions, terrain costs and arrival times must agree across views.

**Provisional test.** Pick a point in a forest, then an unmarked point in the mountains. Can you reach both exact spots without using a settlement, see the slowdown and redirect partway without snapping? Compare a terrain-aware route with a straight crossing. Change settings from the generation screen and check the preview before starting over. Test this before revisiting patrols or stances.

## P2.4 · Ranges and biomes

**Confirmed direction.** Extend terrain variety and refine the heightmap together. Build the ridges and drainage first so the same high ground can shape a pass, a river valley and a dry basin. Retain the seed 53 landmarks as a comparison. Keep the underground layer and impassable hazards deferred.

**Provisional test.** Can a player spot a low way through the mountains and a slow stretch of wet or dry ground before asking for a route? Try one short crossing and one detour on two seeds. Expand if the landmarks are distinct at travel zoom, the time differences make sense and the map stays responsive on Steam Deck and other test devices. See [status](status.md) for the review findings.

**Implemented in generator 2.** Retain the coastline, river courses and settlement sites before connecting nearby peaks with curved ridges. Low saddles in sufficiently long ridges become passes. A seeded rainfall field favors wetlands near water and dries out behind ridges to the east. Reserve town sites as open ground. Survey roads and trails after assigning the biomes, so a swamp can move a road while the towns stay put. Regenerating a P2.3 seed can change routes and travel times.

**Controls.** Wetlands and Drylands each run from 0 (off) through 4 (default) to 8. These change the area suited to each group. Local terrain determines which variants appear. The Mountains slider influences ridge formation. Forest cover helps determine whether a wet area is wooded.

**Provisional balance.** These are multipliers on the minutes to cover one unit of road distance. The expertise button lets us test affinities before assigning them to characters. All profiles cross every road at 1× time. On familiar ground the current test uses 1.25× across country and 1.05× on trails. Other trails cost 1.75×. Edit Terrain Costs on Expedition to tune these values.

| New terrain | Ordinary time | Expertise |
| --- | ---: | --- |
| Hills and foothills | 2.10× | Highland |
| Mountain pass | 1.85× | Highland |
| Open marsh | 3.60× | Wetland |
| Wooded swamp | 4.60× | Wetland |
| Desert | 2.50× | Dryland |
| Badlands | 3.25× | Dryland |

**Visual detail.** One downhill runoff pass cuts gullies into the mesh. It runs during generation. Dunes, rock bands and pools are visual cues. Static whitewater marks steep drops in the riverbed. Waterfalls have no separate travel penalty. Mesh detail and camera tilt cannot change a route.

**Seed 53 trials.** From Bellford, plan to Hawkford in the northwest to see a road through the pass. Plan to Valewick in the southeast to compare a Wetland shortcut with Dryland travel. The two profiles take about 5 h 05 min and 5 h 34 min respectively to the town center. On 199, raise Mountains to 8 and inspect the eastern wetland against the high ground.

## Playtest notes

**Implemented.** [Run the map](../README.md#explore-p24). Generator version 2 keeps the seed and configuration in the current region. Three sizes range from 92 × 56 to 136 × 82 travel cells. A dropdown selects the region size. Sliders set realm count and terrain intensity. Mountain and forest settings 1, 5 and 9 match the previous Low, Medium and High. Intermediate levels interpolate the generation thresholds. Two to six starting realms draw from the eligible races. Several realms can share a race. Colors indicate starting affiliation only. The same seed and settings reproduce the region on the tested Godot build.

**Provisional.** Keep one connected mainland. Mountain runoff follows low-cost routes to shore. Rivers can be forded slowly or crossed by road at full speed. Towns favor open ground. Roads penalize slope, mountains, water and long forest crossings. Dotted trails weight directness more heavily. All land is traversable. No boats or hidden trail knowledge in this test.

**Implemented movement.** Pick a point on the actual surface. Town icons and labels no longer capture adjacent taps. The position is continuous, including when changing direction during a step. Auto uses a weighted A* corridor and skips grid centers where an unobstructed straight segment costs no extra time. It is a heuristic. Straight takes the direct line when it stays on land. Each new destination starts on Auto. Compare both before moving.

Both modes charge for the distance inside each terrain cell. A road costs six campaign minutes per cell at the default settings. The speed readout is relative to road speed. A new destination or expertise change pauses travel. The clock starts at 08:00 and stops at arrival. Lowland covers plains and Woodland covers forest. Highland also covers mountains.

| Seed 53 defaults, Bellford to Stonewatch center | Road share | Trip | Arrival |
| --- | --- | --- | --- |
| Lowland, Auto | 74% | 5 h 00 min | 13:00 |
| Lowland, Straight | 26% | 6 h 34 min | 14:34 |
| Woodland, Auto | 73% | 4 h 37 min | 12:37 |

Times vary with the exact point tapped. Woodland expertise saves time in the forest on the way to the southern road. Repeat away from towns before deciding whether to expand.

## Code guide

- [Settings](../godot/world/settings.gd), [generator](../godot/world/generator.gd), [ridges and biomes](../godot/world/biomes.gd) and [region](../godot/world/region.gd) remain independent of presentation. [Travel costs](../godot/world/travel_rules.gd) are editable on Expedition. [Terrain path](../godot/world/terrain_path.gd) measures individual crossings. [Journey](../godot/world/journey.gd) owns position, ETA and clock.
- [Landforms](../godot/view/landforms.gd) shapes the relief. [Landscape](../godot/view/landscape.gd) builds a shaded triangle mesh and maps taps back onto it. [Terrain view](../godot/view/terrain_view.gd) renders the camera, batched vegetation, town sprites and traveler. [Atlas](../godot/ui/atlas.gd) paints the ground using the art tiles. [Waterways](../godot/ui/waterways.gd) draws springs and channels and positions trail markings. Terrain shading is baked. [Pitch](../godot/view/pitch.gd) handles the camera angle. [Map art](../godot/view/map_art.gd) resolves the source PNGs and overrides.
- [Setup](../godot/ui/setup.gd) previews the region. [Chart](../godot/ui/chart.gd) handles map input and overlays. [Main](../godot/main.gd) connects them.
- [World checks](../godot/tests/world.gd) cover seed replay, mesh projection, continuous movement, sea barriers, surface costs, generated roads and timing. [Screen checks](../godot/tests/screen.gd) exercise controls, camera projection, layout and playback. [Art checks](../godot/tests/art.gd) exercise transparent sprites, texture replacement, tree proportions and recoloring. [Landform checks](../godot/tests/landforms.gd) cover relief, road grades, river gradients, slopes, waterfalls and the spring on seed 53.
