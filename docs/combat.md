# P4 · Regiment combat

**Design discussion only.** The [P3 playtest](foundation.md#playtest) is pending. Agree on the first combat test before implementation. Keep the [battlefield and campaign responsibilities](campaign.md#release-direction) separate.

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

**Provisional P4 test.** Deploy one company per side. This keeps the battle focused on the company the player commands. Revisit deployment after testing whether an independent company can compete with a kingdom whose commanders travel together.

**Deferred.** No reinforcements enter after battle begins. This keeps the forces fixed during the engagement and avoids having to manage arrivals.

**Proposed.** Test a small morale bonus for nearby friendly support. Assess support once at battle start. If tested, compare the same supporting strength in one company and split across several. Dividing a force should give no extra advantage.

**Open.** Which nearby allied commanders count as support for an independent mercenary? Compare the same battle alone and alongside an ally. Possible balancing tools include post-battle rewards and racial or faction passives. Leave these out of the initial formation test.

## Formation and contact

**Confirmed direction.** Drag to set frontage and facing. Ranks become shallower as the line widens. Only after reaching maximum frontage in soldiers does further dragging increase spacing, up to a limit. Keep both adjustments in one gesture.

**Confirmed charge outcomes.** A formation can hold, suffer local displacement or allow a breakthrough. Relative mass, speed, depth and bracing should affect the outcome.

**Provisional simulation.** Regiments handle orders, navigation and morale. Soldiers have positions, collisions, health, attack cooldowns and local targets. This allows local disruption without requiring independent paths or tactical decisions for each soldier.

**Proposed first test.** Can players predict the result of a charge by changing formation depth and bracing? Repeat the same charge against a thin moving line and a deep braced line with placeholder art. Expand if the difference is visible and explainable and dense contact stays responsive on [target devices](campaign.md#platform-and-controls).
