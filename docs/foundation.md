# P3 · Campaign foundation

**Question.** Can you leave a journey, wait in the world and return to either of two saves with the right date, destination, settlement and company?

## Clock and waiting

**Confirmed.** Start on Year 1, Month 1, Week 1, Day 1 at 08:00. Seven 24-hour days make a week, two weeks a month and twelve months a year. Week counts within the month and day within the week. Keep the [travel rules](map.md#route-choice) and existing 1×, 2× and 4× rates. Waiting deliberately uses the same clock and speeds without moving the company or leaving town. Manual pause, stopping, arrival and browsing halt time. No end date.

**Provisional pacing.** Aim for about half a year per hour of play. With the default 168-day year, uninterrupted travel or waiting takes 252, 126 or 63 real minutes per year at the three speeds. Paused play counts toward the target. Measure before adjusting.

## Persistence

**Confirmed.** Manual saves, autosaves and Save As preserve the current world including settlement ownership. A copy is independent from then on. This supports [future character choices](worlds.md) without requiring character switching yet. Leave the clock paused after loading so the player can inspect the situation. Preserve any route and its arrival action.

**Deferred.** No scripted conquest, news pop-up, wages, supplies or faction simulation. Check an ownership change in a test until actual warfare exists. The [sample panels](plan.md#company-demonstration) stay visual.

## Playtest

Start seed 53 and save partway to Hawkford. Arrive, wait in town through a date change, stop and use Save As. Reload the earlier journey, resume and check the original arrival time. Return to the copy and check location, date and the hidden traveler. Repeat from a fresh launch. Verify pause, independent autosaves, menu focus and no accidental movement with each input method.

**Expand when** both saves are easy to distinguish and resume, waiting never issues a move, and revisiting either timeline leaves the other untouched. The [P4A sandbox](combat.md#first-playable-sandbox) can be tested independently while this playtest is pending.

## Implementation and limits

The [clock](../godot/world/campaign_clock.gd) tracks fractional minutes. The [journey](../godot/world/journey.gd) charges only minutes actually traveled and [waiting](../godot/world/company_trip.gd) advances that same clock. The [trip screen](../godot/trip.gd) displays the time and shows a day offset for an overnight arrival. A paused route keeps its Resume action. Cancel the route to wait instead. [Controls and tuning](../README.md#campaign-checkpoints).

**Current defaults.** One numbered campaign holds a manual checkpoint and a rolling autosave. Autosave on settlement entry and when the displayed day changes during travel or waiting. Save As writes the current state into a new number and switches to it. This keeps subsequent autosaves separate. Loading never starts travel or waiting. The map recenters on the company.

The [snapshot](../godot/world/campaign_save.gd) stores generation settings and version, town owners by site, calendar and clock, commander affinity, movement costs, speed selection, visit, position, pending destination and exact remaining legs. The region is deterministic for a given generator and seed on the tested build. Rebuild immutable terrain and presentation on load. Reject incompatible versions. No cross-version migration or cloud sync is promised. The [local store](../godot/world/save_store.gd) checks file integrity and writes a temporary file before replacing a checkpoint. The [save menu](../godot/ui/save_menu.gd) lists campaign, checkpoint kind, location, seed and date.

[Clock and file checks](../godot/tests/campaign.gd) and [input and layout checks](../godot/tests/trip_screen.gd) use separate test directories.
