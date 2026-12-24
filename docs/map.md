# Campaign map and world setup

## Map orders

**Confirmed single selection.** A single click or tap performs the target's default action. Activating a focused target with a keyboard or controller does the same. Choosing a valid destination starts travel or redirects the company from its current position, even from inside town. The player never needs to press Leave or Travel to confirm a map order.

| Selected target | Action |
| --- | --- |
| Reachable ground, road or trail | Travel continuously over the hidden grid to that exact point, including off-road. Stop there without entering any settlement along the way. |
| Settlement from outside its gates | If reachable, travel there. On arrival, enter, pause the [campaign clock](campaign.md#travel-and-livelihoods), hide the hero and open the [settlement menu](campaign.md#settlement-and-company-controls) once. Only the chosen settlement triggers entry. |
| Current settlement while inside | Reopen its menu. Closing it or inspecting the company leaves the hero in town. |
| Visible hero | Open the same Character panel as the [interface button](campaign.md#settlement-and-company-controls). Inspecting the hero never issues a move. |
| Unreachable destination | Keep the current trip or stay in place. Give feedback without sending the company away. |

**Confirmed automatic departure.** Check that the new destination is reachable before leaving. While inside, hide the hero's selection ring and disable the hero's map target. Once the order is accepted, close the town menu, remove local controls, restore the visible, selectable hero and resume travel. Canceling or replacing a trip clears the old arrival action.

**Input safeguards.** A single input can trigger only one action. A button press must never reach the map beneath it. Panning, zooming, tilting, moving focus and hovering never issue orders.

**First playable targeting.** The visible main building and name select the same settlement. Keep adjacent ground selectable without an invisible attraction radius. Give controller focus, pointer hover and touch feedback the same target name.

## Route choice

**Confirmed goal.** Automatically choose the fastest known route for this company, accounting for [the strongest applicable affinity on each segment](#terrain-and-specialists). Longer journeys should favor roads. Keep the ability to choose an off-road destination. The [P2.4 route planner](exploration.md#playtest-notes) uses a heuristic and may miss a faster path.

**First playable experiment.** Count the time to join and leave a road. Full speed over a long road can repay the detour, while a short trip may be quicker across fields. Prefer more road travel when arrival times tie. The [trip planner](../godot/world/travel_path.gd) checks every forward shortcut along the terrain-weighted A* corridor, including a direct crossing. A fast route outside that corridor can still be missed. A genuinely faster specialist shortcut should still win. Use the same costs for selection, the displayed arrival estimate and actual travel. Compare against known alternatives before considering any further bias.

## Knowledge and sight

**Confirmed visibility.** Show the generated surface geography and major roads from the start so players can orient themselves in an unfamiliar world. Shade areas outside current sight with a translucent shadow that leaves terrain and major roads readable. Show additional details according to the active character’s knowledge. Switching heroes changes the information available on the same map.

**Confirmed detection.** Simulate line of sight across the terrain between observer and target. Larger armies are easier to spot under comparable conditions. Size cannot reveal a party through a blocking ridge. This lets a small company use terrain to evade a larger force even when both know the road.

**Confirmed progressive identification.** Spotting movement gives the player time to decide whether to approach for better information or avoid contact. A large force can be easy to see while its allegiance remains unknown. Reveal what the current distance and sight line support.

| Range | Information available |
| --- | --- |
| Extreme | Movement and broad size category |
| Far | Direction of travel and estimated numbers |
| Medium | Visible faction banners, party type and estimated strength |
| Close | Commander identity and visible regiments |
| Contact | Further details through interaction or battle |

**Confirmed Scout vision.** Scout units extend both detection range and the distances at which parties can be identified. They still require line of sight. Exact distances, bonus percentages, terrain dependence and bonus stacking are open.

**Confirmed last sighting.** When a party leaves sight, leave a fading marker at its last observed position. Show the age of the sighting, direction if observed and only details the hero identified. Keep the marker stationary until another sighting replaces it. This lets the player plan an interception without tracking hidden movement.

**Deferred physical tracking.** Leave footprints, trail reading, weather effects on tracks and Scout tracking bonuses out of P2. Keep last sightings. If an enemy turns after passing behind a ridge, its marker retains the last observed heading.

## Stances and fatigue

**Confirmed stances.** The player selects the company’s stance on the campaign map. This lets the player decide when speed, caution or concealment matters most.

**Confirmed fatigue.** Forced March fatigue only reduces morale for now. At maximum fatigue the player can keep marching with the penalty capped. Fatigue causes no desertion, casualties, detection penalty or extra vulnerability to ambush. Leave separate battlefield stamina out of the current design.

**Proposed balance test.** Compare a safe trade journey and a pursuit likely to end in battle. Check whether the risk of arriving with low morale changes the decision to march or rest. The buildup rate and size of the morale penalty remain open.

**Confirmed recovery.** After Forced March, fatigue and its morale penalty ease gradually during travel. Waiting speeds recovery and encamping is fastest. Forced March and paused time provide no recovery.

**Provisional full recovery times.** Use campaign time and show the remaining duration at the current rate.

| Activity | Time from fully fatigued to rested |
| --- | --- |
| Encamp | 30 minutes |
| Wait | 1 hour |
| Cautious | 2 hours |
| Normal or Stealth | 3 hours |

**Proposed transition test.** Keep progress when changing recovery rates. After 90 minutes of Normal travel a fully fatigued company is halfway recovered. Switching to Encamp leaves 15 minutes. Pausing or toggling stances alone adds no progress.

**Confirmed Stealth constraint.** Switching to Stealth cannot reliably shake an observer who has already spotted the company. Changing stance alone never erases a sighting.

**Proposed test.** A patrol sees a merchant switch to Stealth on an open road. The patrol retains sight until the merchant rounds a ridge. Leave a last-known marker at the bend. The patrol gets no live updates behind cover. Test a short period of heightened alertness if the merchant reappears nearby. A second patrol that never saw the merchant uses ordinary detection rules.

**Proposed controls.** Start with Normal, Forced March, Cautious and Stealth for travel. Treat Encamp and Ambush as explicit ways to wait under the [campaign clock](campaign.md). Stopping to review choices keeps time paused. Selecting a travel stance while paused updates the route estimate without starting movement. Test whether a merchant changes stance after spotting a distant army. Other stance effects, switching costs and the initial set remain open.

**Proposed first test.** Use the same rules for player and AI parties. Compare a small patrol and a large army approaching along the same open road. The army should appear farther away. Repeat behind a ridge and verify that neither appears until the sight line clears, even with Scouts. Keep the road visible. Test forest depth as partial cover. Repeat the open-road approach with and without Scouts. Verify that Scouts spot movement earlier and recognize the banner farther away. Check that labels, colors and tooltips do not reveal allegiance prematurely.

**Proposed route preview.** Plan with known routes. A hidden trail must not leak through an unexplained shortcut or arrival estimate. Show a dated last report for changing conditions such as a siege until [new information](reputation.md) reaches the hero.

## Terrain and specialists

**Confirmed roads.** Every race has road affinity and travels at its full normal speed along roads. Terrain imposes no penalty and expertise adds no further speed. Place roads along practical corridors such as the gentlest saddle between peaks or the narrowest crossing of dense forest or swamp.

**Confirmed trails.** Anyone can use a trail. A matching commander, Guide or Scout reduces travel time substantially under the rules below. Trails can take more direct routes across rough country and vary more between seeds. Specialists change which route is fastest while leaving both routes available.

**Implemented in the [P2 terrain test](exploration.md#p24--ranges-and-biomes).** Generate terrain before routes. For roads, weigh cumulative slope and distance through difficult ground alongside length, so a small reduction in grade does not justify an enormous detour. For trails, favor distance more heavily and add seeded variation among viable paths. Use separate costs for building routes and traveling on them.

**Deferred idea.** Dwarves and ratkin might bypass mountains with a special movement ability. Test trails first to see whether shortcuts suffice without letting armies bypass every defended pass.

**Confirmed terrain direction.** The same terrain can be easier or harder for different races. Dwarves and ratkin (called ratfolk in the working roster) are candidates for lower mountain travel costs. A dwarf can be slow on the battlefield while losing less time crossing a pass. Keep tactical speed separate.

**Confirmed mixed parties.** Commander expertise sets the baseline regardless of troop proportions. The company keeps the commander’s preferred terrain. Guide is exclusive to heroes. Its only benefit is faster movement in the guide’s areas of expertise on matching terrain, at full affinity strength. The trait reveals no routes or locations, immediately or over time. Scout is a unit trait with the same area and terrain restrictions, granting half that advantage. Scouts also give no automatic map knowledge. Both specialists should be rare and expensive so recruiting one can change which routes are worth taking.

**Confirmed stacking rule.** Use the strongest applicable terrain benefit on each segment. Repeated bonuses never add together, so duplicate Scout regiments cannot replace a Guide hero. Different specialists can help on different segments. This preserves the value of rare guides and rewards broad terrain coverage.

**Proposed calculation.** Measure how much time a specialist’s race would save over the commander on that segment. A Scout saves half that difference. Keep the commander’s time if no specialist improves it.

**Example.** A mountain trail takes a human commander 12 hours and a dwarf commander 8. A dwarven Scout unit saves 2 hours and a dwarven Guide hero saves 4. Two dwarven Scout units still take 10 hours. A dwarven Guide with or without scouts takes 8. With a 9-hour valley road, only the guide makes the pass faster for the human commander. With an 11-hour valley road, a Scout also makes the trail the faster choice. Times are illustrative.

## World setup

**Confirmed generation direction.** Before starting a world, let players adjust generation, including faction count, excluded races, terrain and [magical prevalence](factions.md#civilization-depth-and-magic). Extend the menu as new generation systems arrive. Apply the settings to new worlds and preserve the generated state for [persistent and branching play](worlds.md).

**Deferred underground world.** Revisit an optional underground layer accessible only to certain races. Include an option to disable it at world generation. Eligible races, access and visibility rules are undecided.

**Implemented [first setup](exploration.md).** Offer a playable default plus seed, dimensions, faction count, eligible races and terrain coverage. Store the settings and generator version with the world. Validate space for faction starts, at least one eligible race and reachable settlements. Explain impossible combinations before play. Test size limits on a tablet before expanding beyond the three trial sizes. The scope of race exclusions beyond world generation remains open.

**Confirmed P2 implementation.** [P2](exploration.md) runs in [Godot 4.8 stable](https://godotengine.org/download/archive/4.8-stable/) with GDScript and the Compatibility renderer for [browser exports](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_web.html) and [Android editing](https://docs.godotengine.org/en/stable/tutorials/editor/using_the_android_editor.html). See [platform targets](campaign.md#platform-and-controls) for the current device priorities. World settings, generation, movement and rendering have separate scripts. Terrain costs are adjustable. P2 uses [AStarGrid2D](https://docs.godotengine.org/en/stable/classes/class_astargrid2d.html) to find a corridor, then measures the actual time along continuous segments for both the preview and movement.

**Proposed later check with visibility and party composition.** Generate a mountain trail and a longer valley road between two towns. With the trail hidden, try a matching Guide and a Scout separately outside sight range and verify that the trail stays hidden and the road estimate stays unchanged. Reveal the trail separately for the timing comparison. Compare the same human-led company with ordinary dwarven troops, a dwarven Scout unit, a dwarven Guide hero and both specialists. Hold cargo constant, verify identical road times and check that everyone can follow the trail. Test a human advantage on a separate trail through preferred terrain. Inspect road placement across mountain, forest and swamp seeds. Consider the [merchant test](plan.md) if the route choice changes for a reason the player can explain, actual time matches the preview and the seed and settings reproduce the map.
