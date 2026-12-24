# Brass Standard · 2D TW Merc

Lead an independent company in a shifting, procedurally generated fantasy world. [Status and next task](docs/status.md) · [Design index](docs/README.md)

## Play the first trip

On the `playable/bellford-hawkford` branch, open [project.godot](godot/project.godot) in Godot 4.8 and press Play (F5). The [company trip](godot/trip.tscn) is the default scene. P3 adds [waiting and checkpoints](#campaign-checkpoints). P1 and P2.4 remain available below.

1. Leave seed **53** and choose **Begin journey**. Select the hero outside Bellford and check the commander's terrain affinity. Choose Back.
2. Select **Hawkford** to the northwest by its name or main building. Travel starts immediately. Watch the arrival estimate, pause, change speed or redirect by choosing another destination.
3. At the gate, time pauses, the hero disappears and the settlement menu opens. Try **Local info**, **Character**, **Army** and **Inventory**. The company panels show sample data. No goods, troops or wages change.
4. Select the town on the map or use its gold button to reopen the menu. Select open land once to depart. On the next trip, try another commander affinity in setup.

| Action | Mouse or touch | Keyboard | Controller |
| --- | --- | --- | --- |
| Aim and select | Click or tap | Arrows and Enter | Left stick or D-pad and A |
| Cycle towns | Select the name | Q / E | LB / RB |
| Pan | Drag | WASD | Right stick |
| Zoom | Scroll or pinch | − / + | LT / RT |
| Find company | Find | F | Left stick click |
| Map or interface | Select directly | Tab | Y |
| Navigate buttons | Click or tap | Arrows and Enter | D-pad and A |
| Wait when idle, pause or resume | Wait / Pause / Resume | Space on map | X |
| Save or load | Saves during play, Load at launch | F2 during play | Y, navigate to Saves, A |
| Close panel or cancel route | Back or Cancel | Esc | B |
| Open controls | Controls | F1 | View |
| Open world setup | World | Select World in the header | Start |

**On Steam Deck.** Use a gamepad layout. Y moves focus between the map and the buttons. From Character, press Up to reach camera tools. Press B to return to the map. LB and RB focus towns without issuing a travel order. Press A to commit.

**Tune travel.** Select Company in [trip.tscn](godot/trip.tscn). Lower **Travel → Minutes Per Second** from 16 to 8 to double the time you have to watch a trip. The arrival estimate in game time stays the same.

[Trip scope and checks](docs/plan.md#first-playable-trip) · [Device coverage](docs/status.md#known-gaps-and-questions)

## Campaign checkpoints

1. On the way to Hawkford, choose **Saves → Save**. This creates or updates the current campaign’s manual checkpoint. Choose **Back → Resume**.
2. In Hawkford, choose **Wait**. Time advances at the selected speed without leaving town. Pause with the same button, Space or X. To wait during a journey, cancel your route first. Opening a menu pauses time.
3. Choose **Saves → Save As**. The new campaign number is now active. Each campaign has its own manual checkpoint and autosave. Settlement entry and the start of a new day trigger autosaves.
4. Select a listed checkpoint to load it, including from **Load** on the launch screen. Loading replaces your current session, so save any progress you want to keep first. The original manual save should resume toward Hawkford, while the copy should open paused inside town.

Saves are local to Godot’s `user://campaigns` directory. In the editor use **Project → Open User Data Folder**. Calendar lengths in the Company node’s **Calendar** section apply to new campaigns. [Clock, save data and limits](docs/foundation.md).

## Explore P2.4

Open [main.tscn](godot/main.tscn) in Godot 4.8 and use Run Current Scene (F6) to play the original terrain experiment. For the standalone project ZIP, extract it to a writable folder first. Use landscape orientation on a tablet. GDScript and the Compatibility renderer are the only requirements.

1. Keep seed **53** and tap **Explore world**. The camera starts near Bellford. Drag to pan, pinch or scroll to zoom and use the **Tilt** slider in the header. **Fit** shows the full landscape. **Find** centers the traveler.
2. Tap an unmarked spot in the woods southwest of Bellford. The gold line previews travel. **Auto** weighs terrain and roads. Tap the route button to try **Straight** over the same land. The sea blocks straight crossings. Tap the ground at the foot of a town to target its location.
3. Tap **Travel**, watch the current ground and speed, then pause partway. Tap another spot on a hillside to redirect. Switching expertise also pauses and recalculates. The ring at the traveler's feet toggles selection.
4. **New world** shows the size dropdown and sliders for realms, mountains, forest, wetlands and drylands. **Back** keeps the old trip paused. **Start over** replaces it. There is no P2 save yet.

**Check the terrain.** On seed 53, look south of Bellford. Follow the stream from the pool on the right, then compare that rock basin with the snow peak west of the trees. Try both ends of the tilt slider.

**Try a pass and a shortcut.** With seed 53 and default settings, tap **Fit**. Plan a trip from Bellford to Hawkford in the northwest. Look for the road between the ridges. Before traveling, tap Valewick in the southeast. Cycle Terrain Expertise between **Wetland** and **Dryland** and watch where the gold line crosses the marsh. Set Wetlands or Drylands to zero in New world to see the same region without those biomes.

**Replace a sprite.** Edit [oak.png](godot/art/oak.png), let Godot import it and rerun the scene. The [art guide](godot/art/README.md) gives every template size, flag mask and palette swatch.

**Tune the view.** Select Expedition in [main.tscn](godot/main.tscn). Adjust **Camera → Starting Tilt**. For slower tablets, change **Landscape → Terrain Detail** from 2 to 1. [P2.4 test and limits](docs/exploration.md)

## Godot checks

From the repository root, use Godot 4.8 on the path. The first three checks cover P3 and travel. The other four retain the terrain experiment's regression coverage.

```sh
godot --headless --path godot --import
godot --headless --path godot --script tests/campaign.gd
godot --headless --path godot --script tests/trip.gd
godot --headless --path godot --script tests/trip_screen.gd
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
