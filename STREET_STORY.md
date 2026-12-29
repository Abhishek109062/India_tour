# The forgotten ticket — street chapter

**Reference chapter for adaptive traps.** See [the shared game system](GAME_SYSTEM.md) for the design rules, state lifetime and Godot integration that other chapters should reuse.

The boy is carrying his sister's forgotten train ticket across **ten streets** to reach **Central Station**. In the [skippable opening](builds/gestures/intro.png), Didi calls about the red ticket at the chai stall. The boy finds it and starts running. The ten minutes in the dialogue give him a reason to hurry. There is no gameplay timer. Each street’s story appears on the chapter map and pause card. Hinglish and English reactions appear briefly after a miss.

| Street | Place | Difficulty | Road Style | Story & Ragebait Beats |
|---|---|---|---|---|
| 01 | Home Lane | 1/10 | Asphalt & Curb (`200px`) | *"Didi left her train ticket!"* — Chai stall intro, a pothole that shifts once after a miss, parked auto. |
| 02 | Bus Stop | 2/10 | Asphalt & Curb (`200px`) | *"Bus cancelled again."* — Bus shelter, honking auto that turns back but stops short, an unmarked pit and a water jet under a loose manhole lid. |
| 03 | Garage Lane | 3/10 | Asphalt & Curb (`200px`) | *"Shortcuts in India?"* — Auto garage, two independent adaptive potholes, reversing loaded auto and a loose tyre. |
| 04 | Market Lane | 4/10 | Asphalt & Curb (`200px`) | *"Road under repair... since 2019."* — Market stall with bunting, step-crack pothole, folding bridge with a false amber lift before green, a loaded auto that fakes its departure and turns back, then a double water burst. |
| 05 | Two-Level Crossing | 5/10 | Flyover Concrete (`96px`) + Asphalt (`200px`) | *"Halfway to the station."* — Predictive moving pothole, a pop-up toll barrier under the ticket, then two alternating shutters with a false lift and a tyre rolling the other way on the return trip. |
| 06 | Stairway Lane | 6/10 | Interlocking Pavers (`96px`/`200px`) | *"Didi just called. Where have you reached?"* — Rolling thela cart, 7 steps, falling billboard, exit disguise over warp mirror + unlocked `SHOP` shortcut, growing auto, alternating bazaar shutters. |
| 07 | Flyover Approach | 7/10 | Asphalt (`200px`) → Flyover Concrete (`104px`) | *"The station is just past the flyover."* — Painted pit under a reactive beam, inverted `GREEN` signal auto, sliding flyover slab, U-turn control-swap zone, runaway `EXIT` gate. |
| 08 | Old Bazaar | 8/10 | Interlocking Pavers (`200px`) | *"One last walk through the bazaar."* — Slippery oil spill, charging/yawning cow, fake `SHORTCUT` trapdoor + safe awning, bounce awning into tangled wire, cracking pothole, two doors that swap roles, jump back across the drain. |
| 09 | Station Road | 9/10 | Tiled Colonial (`200px`) | *“Power cut! The station is so close.”* — Single overhead spotlight, collapsing middle tile, PF 2 → PF 5 switch, alternating `PHATAK` boom gates, Ticket Checker signals on the lamp and road strip, rolling luggage, jumping `PF 9¾` exit and a step that drops once. |
| 10 | Central Station | 10/10 | Colonial (`200px`) → Flyover Concrete (`104px`) | *"Didi is waiting at the gate."* — Fake/real pothole pair, slippery traffic light, TT spotlight + gap, U-turn elevated ramp, collapsing `WELCOME!` carpet, a suitcase that backs up before charging, `WAIT!` shutter and a chase to recover Didi’s red ticket → **Chapter 1 Cleared!** |

Difficulty ratings describe the intended progression. They are not player statistics.

## How the surprises build

Each trap remembers its own failures for the current run. A fresh street has no yellow jump plates or caution badges. The scenery, traffic lights, barrier lamps and sounds still carry information. Only an obstacle that catches the player earns a marker on respawn.

| Street | First encounter | After a miss |
| --- | --- | --- |
| 01–02 | [Unmarked road](builds/trap-memory/street-1-first.png) | A [jump marker](builds/trap-memory/street-1-retry.png) appears. A repeat jump can move the pit by up to 32 or 55 pixels. The marker follows the new edge. A failed water jet adds a second burst. |
| 03–04 | [Two unmarked garage pits](builds/trap-memory/street-3-first.png), reversing drivers and roadworks | [Only the missed pit](builds/trap-memory/street-3-retry.png) gets a marker. Drivers can pretend to leave or extend the feint. A failed bridge starts its repair later. |
| 05–06 | A predictive gap, toll, shutters, mirror and growing auto | The missed gap settles farther along. Each shutter can change its own timing. The auto turns away, inches back, then leaves. |
| 07 | A [painted hole](builds/trap-memory/street-7-first.png) invites a jump into a beam | The [sign changes](builds/trap-memory/street-7-retry.png) and the beam falls on approach. Walk underneath. |
| 08 | The cow blocks the way. Bazaar doors swap roles. | A premature yawn tests patience. If the return jump fails, the drain looks repaired until the player approaches. The far checkpoint stays active. |
| 09–10 | The blackout and station combine gates, signals, luggage and unreliable flooring. | The missed gate or inspection changes phase. The bag can roll away or delay its return. The beam changes its trigger. Didi's red ticket stays separate from the optional gold bonus. |

Keep the changed pattern consistent on further attempts. Hole shifts lock once triggered. A marker shows the hazard or takeoff area, and the player still has to read its movement. Selecting the stage anew clears these clues.

## Visiting traps

Everyday trouble added in cycle 3. Streets 01–04 gained a new stretch with houses and its own checkpoint before the exit. Streets 05–09 use quiet corners. Street 10 is full already. See [visiting traps](GAME_SYSTEM.md#visiting-traps) for how they share this chapter’s retry memory.

| Street | First encounter | After a miss |
| --- | --- | --- |
| 01 | Gully cricket. The ball rolls at your feet, then leaps at the height of a jump. Run under it. | It stays low and comes faster. Now jump. |
| 02 | An aunty upstairs drops a bucket where you were about to be. Stop short. | A second bucket lands where you waited. Stop earlier. |
| 03 | A gas cylinder rolls in. Jump it. | It stops for a think, then charges. |
| 04 | A lemon and chillies on the road. Step on the charm and a flower pot finds you. Then another balcony. | A second charm lies where the usual jump lands. Jump early, then again. |
| 05, 07 | A goat stands in the lane, then hops higher than you can. Pass underneath. | It stands longer, on another beat. |
| 06 | The cricketers again, after the auto. | The low, fast ball. |
| 08, 09 | Pigeons burst up when you come close. Let them go first. | They burst twice. |

## Replays

Each street has one optional golden ticket. Pick it up and clear that street to bank it. A death retains the current punch and restarts from the latest checkpoint. Selecting another street starts a fresh run there. Returning to the active stop resumes play. The [chapter map](builds/gestures/route.png) shows the fewest attempts per clear and tickets already banked. All ten streets remain selectable. Records live in `user://street_records.cfg`.

## Art and verification

The bazaar and railway backgrounds are documented in [Backdrops](assets/environments/street/BACKDROPS.md). The animated water jet, tyre, suitcase, ticket and station facade use Godot drawing commands in `scripts/street_hazard.gd`, `scripts/ticket_punch.gd` and `scripts/station_front.gd`.

All ten streets are built with upgraded pixel-art props (`assets/environments/street/props/`), zone-matched road/pothole art (`assets/environments/street/roads/`), and the shared [39-effect library](GAME_SYSTEM.md#sound-effects). A moving pothole scrapes before the cover breaks. The open gap in Street 05 scrapes without a second collapse. Listen for the rickshaw horn, the loose lid followed by each splash, the brief false shutter lift in Street 05 and the gate bells in the Street 09 blackout. The bonus ticket has a separate punch and jingle. Timing follows the current attempt.

Run these tests from the project directory in Godot 4.8.

```sh
godot --headless --fixed-fps 60 --script tests/run_all_levels.gd
godot --headless --fixed-fps 60 --script tests/check_retries.gd
godot --headless --fixed-fps 60 --script tests/check_street_tricks.gd
godot --headless --fixed-fps 60 --script tests/play_chapter.gd
godot --headless --fixed-fps 60 --script tests/play_chapter.gd -- --rematch
```

The first suite checks scenes and sound assets. The second checks two-finger input, pause, collisions, checkpoint retries and records. The third checks the deceptive cues and recovery paths. The final two runs use movement inputs and in-memory records to collect every bonus and reach Chapter 2. The second run seeds the changed trap patterns together before play. The dedicated retry tests exercise the actual deaths that unlock them.


## Designing the new traps

[Game Maker’s Toolkit on four-step level design](https://www.youtube.com/watch?v=dBmIkEvEBtA) describes establishing a mechanic before twisting it. Street 03 teaches the loaded auto’s U-turn. In Street 04 the driver says “BYE!”, moves away, then honks and returns once. Retreat past the auto's stopping point and watch the second departure.

[Maddy Thorson on input forgiveness](https://www.maddymakesgames.com/articles/celeste_and_forgiveness/index.html) explains why grace periods around jumps help players recover from near misses. The game retains its short jump buffer and ledge grace period. In Street 05 the toll barrier rises beneath the bonus ticket. The second shutter feints in amber and then lifts fully. Green is reliable. A checkpoint before the toll and another after the shutters limit repetition.
