# Prototype plan

## Roadmap

**Current.** P1 tested the mercenary loop. P2 and the selective rebuild established the map and controls. Tanner played the trip and found movement and interactions felt good. Both [P3 · Campaign foundation](foundation.md) and [P4A · Physical simulation](combat.md#playable-progression) are ready for independent playtests.

**Roadmap direction.** Test regiment combat early to judge its cost and feel before building a full campaign around it. Each milestone needs a separate playable target and decision.

| Phase | Focus |
| --- | --- |
| P4 | Build the [Proving Grounds](combat.md#proving-grounds) sandbox through [three playable combat steps](combat.md#playable-progression) |
| P5–P7 | Company management, autonomous parties and detection, then warfare and territory |
| P8–P9 | Contracts, economy and reputation, then integrated campaign and battles |
| P10 | Persistent characters and former companies |
| P11–P12 | Fantasy factions, content and balance, then release preparation |

The [merchant experiment](#proposed-merchant-route-experiment) remains available for the economy phase. The [release direction](campaign.md#release-direction) is revisable.

## Selective rebuild

**Confirmed direction.** Rebuild the weak parts of P2 in stages, give the interface its own pass and reserve the integrated player test for the final stage. Keep P1, P2.4, their assets, tests and history available. The [review](status.md#review-findings) traced incorrect destinations to target selection. The travel model reached the coordinates it received. This makes a focused rebuild less risky than discarding the travel model or carrying forward every prototype interaction.

**Approved scope.** Tanner approved the trip below on a separate branch, with the [company demonstration](#company-demonstration) limited to sample data. The [1.0 target](campaign.md#release-direction) stays provisional.

## First playable trip

**One question.** Can a player travel to the intended town, inspect the company and return to local actions without losing track of where the hero is or issuing an unintended order?

**Smallest trip.** Start just outside Bellford on seed 53. Select the visible hero to inspect terrain affinity. Select Hawkford's name or building with a single action. Watch the route and estimated arrival. Once inside, close the town menu, inspect the company through the [campaign controls](campaign.md#settlement-and-company-controls), then reopen Hawkford from the map and from the interface. With the town menu open, select a visible patch of reachable ground outside town and watch the hero depart.

| Stage | Work |
| --- | --- |
| 1. Map orders | Apply the [map and settlement rules](map.md#map-orders) across controller, mouse and keyboard, and touch. Keep entering or leaving a settlement separate from opening or closing its menu. |
| 2. Travel | Apply [affinity and route choice](map.md#route-choice). Show the intended destination and estimated arrival. Preserve position through pause and redirection. Canceling or replacing an order clears its arrival action. |
| 3. Interface and camera | Give setup, travel and menus a dedicated layout pass. Include the [company demonstration](#company-demonstration) and local controls. Keep several towns visible, reveal detail on zoom and size the map independently of text. Keep focus, pause, speed, cancel and back easy to find. Move prototype tuning controls out of ordinary play. |
| 4. Integrated playtest | Play the trip and the variations below. Check device behavior and performance, then discuss results and remaining costs before expanding. |

### Company demonstration

**Confirmed scope.** Company management is a visual demonstration only. The player can open, inspect, switch and close the [three panels](campaign.md#company-management) to judge the layout. Use clearly labeled sample regiment cards and inventory. Inspecting these examples cannot recruit troops, deduct wages, equip items, move cargo or change travel costs. Travel, settlement entry and menu navigation are the playable part of this test.

**Placeholders.** Reuse the current geography and sprites. Give the hero a fixed affinity per trial and show that same affinity in Character. A preliminary settlement menu needs only the town name, affiliation and a way back to the map. Use a local information button to demonstrate access from the campaign interface. Keep live wars, contracts, trade, persistent saves, tactical combat and final art outside this test.

### Success criteria for the final stage

- Outside town, selecting the hero or the Character button opens the same panel without issuing an order. Reach Hawkford without coaching, using its name on one trip and its building on another.
- Arrival opens the correct town menu once and pauses time. The hero, ring and selectable hero target disappear. Close the menu, inspect all three company panels and return to town actions using either the settlement or the interface. Verify that browsing preserves location, time and resources.
- In Hawkford, pan, zoom and select an unreachable point. Verify that the hero stays inside and the clock stays paused. Select open ground once. The hero reappears and starts moving to that point, local controls disappear and company controls stay available. Repeat with another town as the destination. Check controller focus after each transition. A hidden hero must never capture input or focus.
- On the way to Hawkford, select an unreachable point and check that the route holds. Redirect to open ground with one selection, then cancel. No abandoned destination opens a menu. Check that a gesture or a press on a menu button never doubles as a map order. Paused time stays fixed.
- Compare a short crossing with a long journey and repeat with a different affinity. Check against routes with independently known travel times. The player can explain the choice and arrival matches the estimate to the displayed minute under unchanged conditions.
- Complete setup through departure with each [input method](campaign.md#platform-and-controls). Check Deck at 1280 × 800, desktop at 1920 × 1080 and an ultrawide aspect, and a 4:3 tablet layout. Check legibility, target overlap, scaling, focus recovery and frame pacing in motion. Record simulated coverage separately from physical device results.

**Rollback.** The `playable/bellford-hawkford` branch starts at [925ebef](https://github.com/FatherNoTimeGames/2D-TW-Merc/commit/925ebef7c7068d1849120522035d8c6aaeb25d63). The stage commits cover [orders](https://github.com/FatherNoTimeGames/2D-TW-Merc/commit/4b6f1d2a2dcc0d5262106b193f71d4bbffaf222f), [travel](https://github.com/FatherNoTimeGames/2D-TW-Merc/commit/7e9d7e9673a6764e814a71b578690e3f6ff0192a), [the interface](https://github.com/FatherNoTimeGames/2D-TW-Merc/commit/0f8e2caabc5b4251a4d1249f61b8d49607b79c9d) and [integrated checks](https://github.com/FatherNoTimeGames/2D-TW-Merc/commit/80010f9d6e0a2a166bf4d00bf0a577b2d79e12e9). To isolate a regression, open the relevant revision in a separate worktree. Stages 1 and 2 still start P2.4. The new trip launches from stage 3 onward. The [preserved builds at 3e9ac97](https://github.com/FatherNoTimeGames/2D-TW-Merc/tree/3e9ac9774d6d475f41f396fee3085b9076346ff6) remain available for comparison.

## P1 · Browser campaign

**Question.** Does a changed front make the player reconsider the next contract even when battles are automatic?

**Historical experiment.** The [browser prototype](../README.md#play-p1) implements the first three parts with 15 holdings and three fixed crowns. The final playtest criterion remains unverified. This sequence describes P1 only. See [status](status.md) before proposing more work.

**Original test sequence**

1. Generate a connected region of 12–20 holdings and three kingdoms. Advance it unattended. Check borders, income, strength, war, peace and elimination across seeds.
2. Show competing offers from real borders. Inspect the stakes, commit a company, settle one encounter and see a changed map and report. Test opposing choices from the same save.
3. Recruit, carry losses and experience forward, and manage funds and standing. Add local saves, seed replay and touch controls. Verify on a tablet-sized viewport.
4. Play ten turns, then replay a turning point. Expand only if the player can explain a consequence and voluntarily pass up better pay at least twice for strategic or company reasons. If every choice follows the largest number, revise contract incentives before adding content.

Use placeholder art and aggregate forces throughout. No tactical engine in this experiment.

## Proposed merchant route experiment

Use the [campaign map and setup](map.md) with a small repeatable preset.

**Question.** Can changing conditions make a merchant reconsider a route without a scripted quest?

Use three settlements, one good and two routes. Show dated prices. Buy grain through the [settlement menu](campaign.md), travel to a buyer and sell through the same interface. Change one destination's demand when a siege lifts. Expand if a player can explain why a previously profitable destination is now a worse bet and choose a different buyer without a prompt. Reuse placeholder art. Defer autonomous trade networks and tactical battles.

**Proposed provisions check.** Once [automatic consumption](campaign.md) is available, compare grain remaining after two routes of different duration. Verify that the player can predict how much will be left to sell and that opening a menu while paused consumes nothing. Carry both contract grain and unlocked grain. Check that only unlocked grain feeds the party, the lock reason is readable by touch and the campaign pauses when available grain runs out.

## Design references

Use Bannerlord for independent party travel and trade, Crusader Kings III for political change, succession and landless play, and Total War and Tabletop Tavern for future regiment command. See [company management](campaign.md#company-management) for the campaign roster and logistics references. Compare specific decisions, controls and feedback. Preserve original content and assess the cost of each idea for a solo developer.

**Reference leads.** Bannerlord [party speed](https://www.taleworlds.com/en/Games/Bannerlord/Blog/102) connects travel to cargo and terrain. Player reports about [trade rumors](https://www.reddit.com/r/Bannerlord/comments/1ekycn4/) and [relationships](https://www.reddit.com/r/Bannerlord/comments/pyvt89/) suggest testing dated information and practical favors. [Roads to Power](https://www.paradoxinteractive.com/games/crusader-kings-iii/add-ons/crusader-kings-iii-roads-to-power) offers a reference for landless adventuring. Keep the focus on a traveling company.
