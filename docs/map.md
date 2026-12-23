# Campaign map and world setup

**Confirmed movement.** Tap any reachable destination. The company moves smoothly across a hidden grid with the [campaign clock](campaign.md). Roads influence route choice while off-road travel lets a company evade danger or take a shortcut.

**Confirmed terrain direction.** The same terrain can be easier or harder for different races. Dwarves and ratkin (called ratfolk in the working roster) are candidates for lower mountain travel costs. A dwarf can be slow on the battlefield while losing less time crossing a pass. Keep tactical speed separate. How mixed parties combine these affinities is open.

**Confirmed generation direction.** Before starting a world, let players adjust generation, including faction count, excluded races and terrain. Extend the menu as new generation systems arrive. Apply the settings to new worlds and preserve the generated state for [persistent and branching play](worlds.md).

**Proposed first setup.** Offer a playable default plus seed, dimensions, faction count, eligible races and terrain coverage. Store the settings and generator version with the world. Validate space for faction starts, at least one eligible race and reachable settlements. Explain impossible combinations before play. Test size limits on a tablet before offering large presets. The scope of race exclusions beyond world generation remains open.

**Proposed implementation.** Start P2 in [Godot 4.8 stable](https://godotengine.org/download/archive/4.8-stable/) using GDScript and the Compatibility renderer for [browser exports](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_web.html) and [Android editing](https://docs.godotengine.org/en/stable/tutorials/editor/using_the_android_editor.html). Preserve the browser P1. Isolate world settings, generation, movement and rendering. Use adjustable data for terrain rules. Test [AStarGrid2D](https://docs.godotengine.org/en/stable/classes/class_astargrid2d.html) with the same travel costs for pathfinding, arrival estimates and actual motion.

**Proposed first check.** Generate a mountain pass and a longer valley road between two towns. Compare the fastest route for two different companies with identical cargo. Proceed to the [merchant test](plan.md) if the route choice changes for a reason the player can explain, actual time matches the preview and the seed and settings reproduce the map.
