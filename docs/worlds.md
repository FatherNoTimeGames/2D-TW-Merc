# Worlds, characters and succession

**Confirmed.** A player can start a different life before the current hero dies or choose a new perspective after death. Both the world and its characters persist. When creating another hero, choose a new world or select an existing world and choose Persistent or Branch.

| Choice | What advances while playing the new human | Returning to the dwarf |
| --- | --- | --- |
| New world | An independent generated history. A version of the dwarf may or may not appear there. | The original dwarf and world are untouched. |
| Persistent | The same world. The dwarf lives independently as campaign time passes and can die. | Resume the dwarf in his current state. If dead, choose another character or successor for his file in the current world. |
| Branch | A separate copy starting at the selected moment, including its history and characters. | The original dwarf and world remain exactly as left. Changes in either timeline stay there. |

**Confirmed scope.** Return to any living player commander at any time in the current timeline, with their current company and circumstances. [Shared commander decisions](characters.md) govern them while away. P3 implements [independent checkpoint copies](foundation.md#persistence) for the existing single company. Switching characters, autonomous companies and succession remain future work.

For a [lich](factions.md#lichdom), check for true death before offering a successor.

**Reason.** The player can experience the consequences of a former hero's actions or explore a different outcome while preserving an earlier life. Switching characters in Persistent must never rewind the shared clock.

**Provisional interface.** Show the world, timeline, date and hero together. Before switching, explain whether the former hero will age in the original world. On return, summarize major changes using the [campaign summary](reputation.md). A character entry points to a person in a timeline. A branch needs the full simulation state, including hidden information and active commitments.

When switching heroes, use the new hero’s [map knowledge](map.md). See [character traits and autonomy](characters.md) for how inactive heroes choose work and which decisions remain open.

**Open.** If a former hero is [restored by a master](factions.md#necromancy) after succession, can the player resume that hero and can the hero reclaim property or titles? Which existing characters are eligible, what passes to a successor, and how might a familiar character appear in an unrelated world?

**Future verification.** Switch from a dwarf to a human and advance five campaign years. Verify the shared clock, death and successor selection in Persistent. Repeat with Branch and verify the original date, hero, inventory, wars and secrets are unchanged after saving and reopening both timelines. Check new world isolation separately. P1 has a single manual save only.
