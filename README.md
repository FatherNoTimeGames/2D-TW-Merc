# Brass Standard · 2D TW Merc

Lead an independent company in a shifting, procedurally generated fantasy world. [Status and next task](docs/status.md) · [Design index](docs/README.md)

P1 and P2.4 are separate experiments. P1 tests a campaign in the browser. P2.4 tests a traveler in a generated landscape in Godot. The [selective rebuild](docs/plan.md#selective-rebuild) is underway on a [separate branch](docs/plan.md#first-playable-trip). The run instructions below describe the existing builds. See [platform and control targets](docs/campaign.md#platform-and-controls) for the Steam Deck direction and current gaps.

## Explore P2.4

Import [project.godot](godot/project.godot) from the godot folder in Godot 4.8 and press Play. For the standalone project ZIP, extract it to a writable folder first. Use landscape orientation on a tablet. GDScript and the Compatibility renderer are the only requirements.

1. Keep seed **53** and tap **Explore world**. The camera starts near Bellford. Drag to pan, pinch or scroll to zoom and use the **Tilt** slider in the header. **Fit** shows the full landscape. **Find** centers the traveler.
2. Tap an unmarked spot in the woods southwest of Bellford. The gold line previews travel. **Auto** weighs terrain and roads. Tap the route button to try **Straight** over the same land. The sea blocks straight crossings. Tap the ground at the foot of a town to target its location.
3. Tap **Travel**, watch the current ground and speed, then pause partway. Tap another spot on a hillside to redirect. Switching expertise also pauses and recalculates. The ring at the traveler's feet toggles selection.
4. **New world** shows the size dropdown and sliders for realms, mountains, forest, wetlands and drylands. **Back** keeps the old trip paused. **Start over** replaces it. There is no P2 save yet.

**Check the terrain.** On seed 53, look south of Bellford. Follow the stream from the pool on the right, then compare that rock basin with the snow peak west of the trees. Try both ends of the tilt slider.

**Try a pass and a shortcut.** With seed 53 and default settings, tap **Fit**. Plan a trip from Bellford to Hawkford in the northwest. Look for the road between the ridges. Before traveling, tap Valewick in the southeast. Cycle Terrain Expertise between **Wetland** and **Dryland** and watch where the gold line crosses the marsh. Set Wetlands or Drylands to zero in New world to see the same region without those biomes.

**Replace a sprite.** Edit [oak.png](godot/art/oak.png), let Godot import it and restart Play. The [art guide](godot/art/README.md) gives every template size, flag mask and palette swatch.

**Tune the view.** Select Expedition in [main.tscn](godot/main.tscn). Adjust **Camera → Starting Tilt**. For slower tablets, change **Landscape → Terrain Detail** from 2 to 1. [P2.4 test and limits](docs/exploration.md)

Run all four checks from the repository root with Godot 4.8 on the path.

```sh
godot --headless --path godot --script tests/world.gd
godot --headless --path godot --script tests/screen.gd
godot --headless --path godot --script tests/art.gd
godot --headless --path godot --script tests/landforms.gd
```

## Play P1

Download [index.html](index.html) and open it in a browser with JavaScript enabled. No server or installation required. Save and Load share one local browser slot. Keep the same file and browser. Some file viewers and private sessions restrict storage.

Try New → seed 53 → Reserve & route on Take Cairn → Save → March → Fight. Load and try a different employer by releasing the job. Tap a holding to plan a route. Only the next step is taken each turn.

## Develop P1

Edit the files in [src](src) and run `node build.js --test` from the repository root with Node 22 or later. Commit the regenerated HTML alongside source changes. No packages required. Tune reservation scoring in [travel.js](src/travel.js) or terrain advantage in [battle.js](src/battle.js).
