# P4 · Regiment combat

**Design discussion only.** The [P3 playtest](foundation.md#playtest) is pending. Keep the [battlefield and campaign responsibilities](campaign.md#release-direction) separate.

## First playable sandbox

**Confirmed.** Command both opposing regiments on flat ground, with 48 standard infantry against 12 cavalry. Free control lets one person repeat a charge, change the angle or try a flank without building tactical AI. Keep the sandbox independent of the campaign so it can serve as a test scene for future units.

**Test question.** Can players predict how [formation depth and automatic bracing](#formation-and-contact) affect a charge?

**Proposed trial.** Set the infantry line, select the cavalry and order a charge. Reset and repeat from the same position against a deeper line. Keep both lines braced. Then hold depth and facing constant and compare impacts just before and after the line settles. Use replaceable placeholders and a visible bracing indicator. Expand if players can explain the results and dense contact stays responsive with [each input method on target devices](campaign.md#platform-and-controls).

**Open.** Should the first build cover impact and displacement alone or continue into sustained melee?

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

**Confirmed charge outcomes.** A formation can hold, suffer local displacement or allow a breakthrough. Relative mass, speed, depth and bracing should affect the outcome.

**Provisional simulation.** Regiments handle orders, navigation and morale. Soldiers have positions, collisions, health, attack cooldowns and local targets. This allows local disruption without requiring independent paths or tactical decisions for each soldier.
