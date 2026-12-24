# P1 · Browser campaign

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

## References for review

Use Bannerlord for independent party travel and trade, Crusader Kings III for legibility of political change, succession and landless play, and Total War and Tabletop Tavern for future regiment command. Compare specific decisions, controls and feedback. Preserve original content and assess the cost of each idea for a solo developer.

**Reference leads.** Bannerlord [party speed](https://www.taleworlds.com/en/Games/Bannerlord/Blog/102) connects travel to cargo and terrain. Player reports about [trade rumors](https://www.reddit.com/r/Bannerlord/comments/1ekycn4/) and [relationships](https://www.reddit.com/r/Bannerlord/comments/pyvt89/) suggest testing dated information and practical favors. [Roads to Power](https://www.paradoxinteractive.com/games/crusader-kings-iii/add-ons/crusader-kings-iii-roads-to-power) offers a reference for landless adventuring. Keep the focus on a traveling company.
