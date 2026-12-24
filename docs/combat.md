# P4 · Regiment combat

**Design discussion only.** The [P3 playtest](foundation.md#playtest) is pending. Keep the [battlefield and campaign responsibilities](campaign.md#release-direction) separate.

## First playable sandbox

**Confirmed.** Command both opposing regiments on flat ground, with 48 standard infantry against 12 cavalry. Free control lets one person repeat a charge, change the angle or try a flank without building tactical AI. Keep the sandbox independent of the campaign so it can serve as a test scene for future units.

## Playable progression

**Confirmed sequence.** Build each step on the same sandbox. Test movement and contact in isolation so damage and morale cannot obscure problems with collisions or regrouping.

| Step | Playable scope | Proposed playtest question | Proposed reason to advance |
| --- | --- | --- | --- |
| P4A · Physical simulation | Movement, formations, collisions, charges, displacement and regrouping. No damage. | Can players predict how [depth and bracing](#formation-and-contact) affect a charge? | Players can explain the impact, issue orders during contact and regroup for another pass without resetting. |
| P4B · Basic combat | Add individual attacks, health and casualties. | Can players tell why soldiers take losses during sustained contact? | Players can trace losses to exposed positions and adjust the next engagement. |
| P4C · Complete engagement | Add morale, routing and victory conditions. | Can players explain why a regiment broke and the battle ended? | A battle reaches a clear result that players can connect to their orders and the state of the regiments. |

**Proposed P4A trial.** Charge a braced line, withdraw the cavalry and watch the infantry regroup. Repeat from the same position against a deeper braced line. Then hold depth and facing constant and compare impacts just before and after the line settles. Use replaceable placeholders and a visible bracing indicator. Check responsiveness during dense contact with [each input method on target devices](campaign.md#platform-and-controls).

**Proposed recovery check.** Try a cavalry withdrawal back the way it came and a breakthrough that clears the far side. In both cases, watch [who stays engaged and who returns to the line](#formation-and-contact). Check that the infantry can reform and brace for another pass without a new order.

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

**Confirmed engagement and recovery.** Infantry engage cavalry within reach. Displacement leaves the original position order in effect. Once the cavalry disengage by pulling back or passing through, displaced infantry try to regain the original line as space allows. This lets a charge disrupt the line without requiring the player to repeat the order. [P4A](#playable-progression) tests physical contact and recovery. Attacks begin in P4B.

**Open.** When only part of the regiment remains engaged, should free soldiers begin reforming immediately or wait for the whole regiment to disengage?

**Provisional simulation.** Regiments handle orders, navigation and morale. Soldiers have positions, collisions, health, attack cooldowns and local targets. This allows local disruption without requiring independent paths or tactical decisions for each soldier.
