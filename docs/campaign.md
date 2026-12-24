# Campaign

**Confirmed player role.** Play as an individual hero who leads the company and appears on the field alongside regiments in future tactical battles. See [character traits and autonomy](characters.md) for behavior when control changes. Personal combat controls, power and injury remain open. The current direction is single-player. Multiplayer is deferred for future consideration. Campaign examples involving different players describe separate playthroughs.

**Confirmed lifetime.** Every skill is open to mastery by the same hero. Time spent developing one skill leaves less of a finite life for others. Even with efficient training, mastering everything should take longer than one mortal lifetime. See [undeath](factions.md#undeath) for the exception. See [learning and population](factions.md) for racial differences and [worlds and succession](worlds.md) for changing heroes during life or after death.

**Open.** Detailed training, aging and mortality rules remain undecided.

**Confirmed world.** Lead an independent company through wars between kingdoms. Each crown can wage war, make peace, take territory or collapse while the company sits out. The map creates work. A lost fort can prompt a reclamation offer while its new owner needs defenders. Both outcomes must affect the next decision. Track money, recruits, equipment, losses, experience and [standing with each employer](reputation.md) so a win can cost more than it pays.

**Generation direction.** Generate competing factions when creating a new world. Apply shared [reputation and reporting rules](reputation.md) to whoever is involved. See [generated factions and rosters](factions.md) for how race and culture shape armies.

**Confirmed presentation.** The [campaign map](map.md) combines real 3D terrain with original, replaceable pixel-art scenery and characters. Use Mega Man X as a reference for sprite fidelity and Octopath Traveler for combining sprites with a 3D setting. Frame several towns and their routes during ordinary travel. Zooming closer should reveal the hero's details. [P2.4 template sizes](../godot/art/README.md) are placeholders. The [battlefield](combat.md) uses a separate 2D simulation with replaceable sprites.

## Player and AI balance

**Confirmed baseline.** Use the same campaign and combat rules for player and AI commanders. Start without advantages tied to who controls a company. This keeps outcomes understandable and lets playtests reveal balance problems. [Changing control](worlds.md) alone should leave a company's strengths and weaknesses intact.

## Platform and controls

**Confirmed target.** Steam Deck is the primary platform. Throughout development the playable game must work with a controller, mouse and keyboard, and touch. Tanner tests on whichever device is convenient. Scale the interface across resolutions and aspect ratios so text stays readable and essential actions remain reachable. Check setup, selection, navigation, orders, pause, cancellation and recovery from menus with each input method. See [current coverage](status.md#known-gaps-and-questions).

**Confirmed combat priority.** Once final tactical combat is implemented, prioritize mouse and keyboard for combat, controller second and touch third. Maintain Steam Deck playability and performance. The campaign retains all three input paths. Specific mappings, layout breakpoints and performance budgets remain open.

**Confirmed development priorities.** Use established games as references for individual interactions. Keep the identity and art original. Favor simple, modular code and independent tests. Keep simulation rules independent of replaceable 2.5D scenery, UI and device input. Add abstractions only where a concrete need warrants them.

## Travel and livelihoods

**Confirmed map and time.** Follow one independent company. Time advances while moving or deliberately waiting. Stopping pauses the world automatically. Allow manual pause and adjustable travel speeds so the player can assess danger without racing the controls. A fortress can still fall en route. [P1](plan.md#p1--browser-campaign) tested one holding per turn. [P2.4](exploration.md) tests continuous movement and a travel clock. The [P3 calendar and waiting](foundation.md#clock-and-waiting) extend travel time into a shared campaign clock.

**Confirmed settlements.** Reach local people and services through the [settlement menu](#settlement-and-company-controls). Browsing keeps time paused. Direct access keeps visits quick without requiring walkable streets and interiors for every town.

**Confirmed livelihood.** A player can make a living as an independent traveling merchant without taking military contracts. Keep one generated world for commerce and warfare. This makes the consequences of a war relevant even to a company that never joins it. The hero always leads a company, even on a trading career. The risk of forced combat and the depth of trade simulation remain open.

**Confirmed contracts.** Contract commitment depends on the job and faction. Combine crown policy, urgency, danger, funds and reputation so the player can build trust while the needs of the war still matter.

**P1 experiment only.** Travel across any border. A fight takes its own turn on the target. Reserve one job for a fixed price or risk the board changing before arrival. A reservation survives changes in staging territory while the same enemies still contest the objective. A truce or invalid front refunds the crown. Voluntary release has no penalty. Alder is flexible (+1), Kest pragmatic (0), Vesper strict (−1). Add reputation and one point each for defense or reclamation, enemy garrison at least as strong as the friendly one, and 35 gold left after payment. Reserve at two points. [Reservation terms](../src/travel.js) use this score. [The board](../src/ui.js) shows distance, which affects exposure to changes during travel. The P1 score has no direct distance term. Review how distance should influence commitment when moving to continuous time.

## Military service

**Confirmed direction.** Long-term employment leaves the commander in charge of their own company. It can unlock discounted faction recruits. Access and price depend on [standing](reputation.md), employer resources and military strength, and the company’s relative contribution. This gives advancement a concrete benefit without loaned regiments. Frontiers bordering wartime enemies can offer higher tiers.

**Confirmed recruitment direction.** Offer line infantry, an anti-large option, ranged troops and cavalry where recruitment is available. Additional offerings vary locally. Artillery, monsters and specialist units start at tier two or above. Regiments replenish automatically to keep management simple. Tier counts, thresholds and recovery rates remain open.

**Proposed.** Use the same objectives for contracts and a choice of military orders. Reputation can earn an appointment, and an employer might tolerate outside work depending on military need. An enemy may offer payment for betrayal. Terms and consequences remain open.

## Settlement and company controls

**Confirmed.** Character, Army and Inventory each have a button on the campaign interface. Keep all three accessible on the road and [inside a settlement](map.md#map-orders), including when the hero is hidden. While in town, also provide buttons for reopening the settlement menu and accessing its local actions. Remove these local controls on departure. Both the town on the map and its interface button open the same menu.

**First playable layout.** Keep the three company buttons in the same positions throughout the trip. Add the settlement name beside them during a visit, with the available local actions alongside it. The name doubles as a way back to the town menu and a reminder of where the company is staying. See the [first playable scope](plan.md#company-demonstration) for what the buttons do in the demonstration.

## Company management

**Confirmed direction.** Manage the hero’s company on the campaign map. See [companies and armies](combat.md#companies-and-armies) for regiment limits and unit sizes. Use [Total War's army panel and unit cards](https://www.feralinteractive.com/en/manuals/medieval2/latest/steam/) as the reference for seeing and managing regiments. Use Bannerlord as the reference for recurring troop wages, equipment and [shared supplies](https://www.taleworlds.com/en/Games/Bannerlord/Blog/109). A player considering another regiment should be able to understand what it adds and what it costs to keep in the field.

**First playable panels.** Character shows the commander and terrain affinity. Army shows regiment cards with strength, experience, equipment and upkeep. Inventory shows equipment, provisions and cargo. Keep the map visible when space permits and collapse the panels during ordinary travel.

**Open.** Exact roster actions, wage timing and rates, effects of missed pay, and the first management action after the [visual demonstration](plan.md#company-demonstration) remain open.

**Confirmed provisions.** The company automatically eats unlocked food items from the shared inventory as campaign time passes during travel or deliberate waiting. Paused time consumes nothing. Show estimated days of food remaining for the current company. The same goods can feed troops or be sold, connecting travel decisions to local markets without requiring manual meal orders.

**Confirmed inventory locks.** Keep supplies and merchandise together. Players can lock a stack or an entire item type. Contract cargo locks automatically. Every automatic lock must explain its reason on tap, hover or controller focus. For example, “Reserved for the Harrow relief contract. Deliver 20 sacks of grain.” Inspecting a lock should never release it.

Only unlocked food contributes to the days remaining. When it runs out, pause and offer to release player-reserved food. This protects valuable cargo without requiring separate inventories.

**Confirmed override.** Players may deliberately unlock contract cargo after a warning that using it could leave the delivery short. Running out of food never overrides a lock automatically.

**Open.** Consumption priorities, rates, shortage consequences and undead food requirements remain undecided.

**Historical P1 economy.** Waiting earns guard pay and the company pays no upkeep. Equipment and experience belong to regiments. These shortcuts limited bookkeeping during the browser test. Carrying free guard income into a campaign with wages could make waiting a substitute for taking work.

## Professions

**Deferred.** The player always commands a company. Trade can support the company without combat contracts. Standalone civilian careers, workshop staffing, property management and kingdom administration are outside the current direction. This keeps company autonomy and work rules manageable.

## Release direction

**Provisional 1.0 target.** Support the independent livelihoods above. For players who fight, build a veteran company, choose allegiances, influence a war and personally command regiments in real time. Formation, maneuver, morale, flanking, cavalry and missile support should reward the same roster choices as the campaign. Keep the world open-ended so [other commanders](worlds.md) can live with earlier consequences. Leave kingdom administration and individual AI soldier simulation outside this target. Revisit after playtests and a combat cost estimate.

**Deferred during P3.** Playable tactical battles. Pass forces and terrain to a resolver that returns a result and losses. The campaign alone settles borders, money and reputation. This keeps a future tactical scene independent of the strategic rules.
