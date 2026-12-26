# P4 · Regiment combat

**P4A playable.** [Run the sandbox](../README.md#play-p4a) independently of the pending [P3 playtest](foundation.md#playtest). P4B and P4C remain design work. Keep the [battlefield and campaign responsibilities](campaign.md#release-direction) separate.

## Proving Grounds

**Confirmed direction.** Grow the existing drill into a standalone skirmish game with a developer mode that can be toggled on the same battlefield. Start with the sandbox. A designer can repeat a charge with different art or formation settings, then hide the tools to judge what a player can see. Using the same combat rules and assets keeps these tests useful for [campaign battles](campaign.md#release-direction).

- **Skirmish goal.** Choose forces, deploy, command one side against an AI opponent and fight to a clear result without starting a campaign.
- **Developer goal.** Control both sides, repeat a setup and inspect how orders, unit settings and art affect the fight. Keep experiments independent of campaign saves.

**Provisional implementation.** Keep one Godot project with an independent battle entry point. The [current drill](#p4a-implementation-and-limits) provides the first test. Army selection, tactical AI and the mode toggle are future work. The [P4 sequence](#playable-progression) still governs combat development. A separate executable and inclusion as a custom battle mode in the campaign release remain open.

**Proposed art trial.** Can a player tell whether the line held or broke through observation alone? Repeat the same four-rank and two-rank charges with placeholders and one replacement spearman at normal battle zoom. Hide the impact report during each pass, then check it against the player's reading. Expand the art set only if the player can identify both outcomes and follow the infantry as they reform on Steam Deck. The timing of this trial relative to P4B is open.

## First playable sandbox

**Confirmed.** Command both opposing regiments on flat ground, with 48 standard infantry against 12 cavalry. Free control lets one person repeat a charge, change the angle or try a flank without building tactical AI. Keep the sandbox independent of the campaign so it can serve as a test scene for future units.

## Free deployment

**Confirmed for P4A.** Before battle, freely place both regiments on the flat field. Reuse the [formation controls](#formation-and-contact) to adjust facing, frontage and spacing. This makes it easy to vary charge distance and angle without marching into place.

**Implemented, provisional.** Start with time stopped in deployment. Placement takes effect immediately. After Start Battle, the same controls issue movement orders, including during [tactical pause](#battle-time-controls). Reset returns to deployment with the positions and formations chosen at the last battle start. This lets the player repeat a charge or change one variable.

## Battle time controls

**Confirmed from P4A onward.** Include pause, slow motion, normal speed and fast-forward in the first sandbox. Players can issue and revise orders while paused. Units act on those orders when play resumes. Keep paused orders in the finished game so players can plan with [any supported input method](campaign.md#platform-and-controls). Slow motion helps inspect impacts, and fast-forward shortens the wait between passes.

**Implemented, provisional.** At 0.25×, 1× and 2× the simulation advances in fixed 1/60-second steps. Each step checks for collisions.

**Proposed check.** Pause, order both regiments and revise one order. Verify that movement and bracing stay frozen until play resumes. Repeat the same charge at each speed and switch speeds just before impact. Compare contact, displacement and recovery at equal battle times. Check input responsiveness on Steam Deck during fast-forward.

## Playable progression

**Confirmed sequence.** Build each step on the same sandbox. Test movement and contact in isolation so damage and morale cannot obscure problems with collisions or regrouping.

| Step | Playable scope | Proposed playtest question | Proposed reason to advance |
| --- | --- | --- | --- |
| P4A · Physical simulation | Movement, formations, collisions, charges, displacement and regrouping. No damage. | Can players predict how [depth and bracing](#formation-and-contact) affect a charge? | Players can explain the impact, issue orders during contact and regroup for another pass without resetting. |
| P4B · Basic combat | Add individual attacks, health and casualties. | Can players tell why soldiers take losses during sustained contact? | Players can trace losses to exposed positions and adjust the next engagement. |
| P4C · Complete engagement | Add morale, routing and victory conditions. | Can players explain why a regiment broke and the battle ended? | A battle reaches a clear result that players can connect to their orders and the state of the regiments. |

**Proposed P4A trial.** Charge a braced line, withdraw the cavalry and watch the infantry regroup. Repeat from the same position against a deeper braced line. Then hold depth and facing constant and compare impacts just before and after the line settles. Use replaceable placeholders and a visible bracing indicator. Check responsiveness during dense contact with [each input method on target devices](campaign.md#platform-and-controls).

**Proposed order check.** Repeat a charge at the same speed and angle against a shallow line. First target the regiment, then target ground directly beyond it. Compare the impact and [what the riders do after clearing the line](#cavalry-orders). Compare speed at the next impact after an automatic turn and after a longer player-ordered withdrawal. Repeat against a deep, braced line to check that either order can result in a stopped charge.

**Proposed recovery check.** Charge only the left flank. Check that the [whole infantry regiment stays engaged](#formation-and-contact) and the right flank never starts a separate recovery. Test both a withdrawal and a breakthrough. Leave one rider behind and check that the infantry can reform and brace again without a new order.

**Proposed P4B check.** In a separate test, place an attacking regiment on each flank. Check that both can take damage, then withdraw them one at a time and verify when recovery begins. Keep the [first sandbox](#first-playable-sandbox) at two regiments.

## P4A implementation and limits

The [sandbox controls](../godot/battle/sandbox.gd) pass orders to the [fixed-step drill](../godot/battle/drill.gd). Each [regiment](../godot/battle/regiment.gd) carries a [formation](../godot/battle/formation.gd) and individual model positions. The [field view](../godot/battle/field.gd) projects those positions onto a flat practice ground. Replace the [placeholder miniatures](../godot/battle/miniatures.gd) or adjust the [rules](../godot/battle/rules.gd) from the scene Inspector.

**Provisional approximation.** Nearby bodies collide in a spatial grid. First contact compares cavalry mass and approach speed against the infantry depth along the approach and any frontal brace. That comparison sets resistance for the pass. Individual models can move aside or overlap briefly while crossing ranks. Regiment footprints determine separation so a lone straggler cannot prevent recovery. The impact report shows the initial result and relative speed in field units per battle second.

**Limits.** This test has one opposing pair, a fixed field and no campaign effects. Verify the readability of flank hits, tight turns near boundaries and recovery on hardware before expanding. The two-regiment test cannot validate company-scale performance or simultaneous engagements. [Simulation](../godot/tests/drill.gd) and [input checks](../godot/tests/drill_screen.gd) run separately.

## Companies and armies

**Confirmed direction.** Mercenary and kingdom companies follow the same size rules. Keep the scale small enough for a mercenary band and give each regiment a distinct role.

**Provisional.** A company can field up to **15 regiments**. This is a ceiling per company. The number of soldiers depends on composition and casualties. Use these full-strength counts when testing [military rosters](factions.md#military-rosters).

| Regiment | Models at full strength |
| --- | ---: |
| Expendable infantry | 60–84 |
| Standard infantry | 48 |
| Elite infantry | 24–36 |
| Ranged infantry | 24–48 |
| Cavalry | 12–24 |
| Monstrous infantry | 6–12 |
| Artillery | 2–4 |
| Large monsters | 1–3 |
| Heroes | 1 |

**Open.** Does the commander occupy a regiment slot? The battlefield performance budget needs testing.

## Nearby companies

**Confirmed direction.** Companies march independently on the campaign map. A kingdom can coordinate several companies without merging them into one traveling army. [Military employment](campaign.md#military-service) leaves the player in command of their own company.

**Provisional company battles.** When expanding beyond the [sandbox](#first-playable-sandbox), deploy one company per side. This keeps the battle focused on the company the player commands. Revisit deployment after testing whether an independent company can compete with a kingdom whose commanders travel together.

**Deferred.** No reinforcements enter after battle begins. This keeps the forces fixed during the engagement and avoids having to manage arrivals.

**Confirmed eligibility.** Formal allegiance through employment or an active contract guarantees support from the relevant nearby allies. An independent commander can also earn support through high [reputation](reputation.md) with the nearby faction. Both routes let a player with one company benefit from allies.

**Proposed effect.** Test a small morale bonus at battle start. Compare the same battle alone and alongside an ally. Dividing the same supporting force into several companies should give no extra advantage. Post-battle rewards for beating a supported opponent remain an option. Leave these and [broader passives](factions.md#racial-and-faction-passives) out of the initial formation test.

**Open.** Support range, standing threshold and how to handle conflicting allegiances.

## Formation and contact

**Confirmed direction.** Drag to set frontage and facing. Ranks become shallower as the line widens. Only after reaching maximum frontage in soldiers does further dragging increase spacing, up to a limit. Keep both adjustments in one gesture.

**Confirmed automatic bracing.** Stationary infantry facing an incoming charge brace automatically once their formation settles. [Player and AI regiments](campaign.md#player-and-ai-balance) follow the same rule. Timing and positioning matter without a separate brace order.

**Confirmed charge outcomes.** Infantry can hold, suffer local disruption, be pushed back as a regiment or allow a breakthrough. Relative mass, speed, depth and bracing should affect the outcome.

**Confirmed engagement.** An attack on either flank engages the whole regiment. A regiment can engage several enemy regiments at once while following one set of orders. In [P4B](#playable-progression), each model’s only combat decision is which enemy model within reach to attack. Soldiers on opposite flanks can therefore damage different attackers at the same time.

**Confirmed disengagement.** Each pair of regiments disengages when their main formations separate, whether the cavalry pull back or break through. A trapped rider remains vulnerable while trying to rejoin. That rider alone cannot keep the regiments engaged.

**Confirmed recovery.** Displacement leaves the original position order in effect. If one attacker withdraws while another remains engaged, the whole defending regiment stays engaged. After the last engagement ends, the regiment tries to regain its original line as space allows. Individual models can reach their places at different times.

**Provisional simulation.** Regiments handle orders, navigation and morale. Model positions and collisions allow local disruption during P4A. P4B adds model health and attack cooldowns.

## Cavalry orders

**Confirmed.** Both orders use the same [charge and contact rules](#formation-and-contact). Sufficient mass and momentum can carry cavalry through the line under either order. The target tells the regiment what to do next.

- **Enemy regiment.** Charge and engage. If the riders break through, the attack order survives the separation. The regiment circles back to engage the same enemy automatically.
- **Ground beyond the line.** Attempt to ride through and continue to the chosen destination if the line gives way. The cavalry have no order to circle back.

**Confirmed return after breakthrough.** Once clear of the line on an attack order, cavalry turn back toward the target using their normal turning radius and acceleration. They can deliver another strong charge if they have room to regain speed. The player can order a longer withdrawal before attacking again to set up a stronger return.
