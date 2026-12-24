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

**Proposed.** A kingdom can assemble a larger army by bringing several companies together. For example, three companies with ten standard infantry regiments each total 30 regiments and 1,440 soldiers. This keeps one set of company rules while allowing larger battles. [Military employment](campaign.md#military-service) leaves the player in command of their own company.

**Open.** When do additional companies enter a battle? Does the commander occupy a regiment slot? The number of companies present at once and the battlefield performance budget need testing.

## Formation and contact

**Confirmed direction.** Drag to set frontage and facing. Ranks become shallower as the line widens. Only after reaching maximum frontage in soldiers does further dragging increase spacing, up to a limit. Keep both adjustments in one gesture.

**Confirmed charge outcomes.** A formation can hold, suffer local displacement or allow a breakthrough. Relative mass, speed, depth and bracing should affect the outcome.

**Provisional simulation.** Regiments handle orders, navigation and morale. Soldiers have positions, collisions, health, attack cooldowns and local targets. This allows local disruption without requiring independent paths or tactical decisions for each soldier.

**Proposed first test.** Can players predict the result of a charge by changing formation depth and bracing? Repeat the same charge against a thin moving line and a deep braced line with placeholder art. Expand if the difference is visible and explainable and dense contact stays responsive on [target devices](campaign.md#platform-and-controls).
