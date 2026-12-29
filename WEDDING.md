# Chapter 3 · Joota Chupai

**Implemented in Godot 4.8 · Stages 21–30.** [Map](builds/wedding/redesign/map.png) · [Shared design](GAME_SYSTEM.md) · [Handoff](HANDOFF.md)

## Story and play

After the Stage 20 card, swipe up or press Space. Maa invites the boy to his cousin’s wedding after his last train home. His cousin hid the groom’s shoes and forgot one hiding place. Find both before the photograph. Use Next or Skip during the three opening beats. Direct entry is **Chapters → Joota Chupai → 21 Ribbon Cut → Play**.

The ten stages ask for different actions with the same joystick and upward swipe. A/D or arrows and Space also work. Each stage can be cleared on the first attempt. The first miss at one obstacle unlocks one clue and one stable variation there. Tickets are optional. The ten original best scores and banked ticket keys remain valid. Direct selection supplies the shoes the boy would already have at that point in the story.

| Stage | Expected action | Reversal and escape | Changed response |
| --- | --- | --- | --- |
| 21 · Ribbon Cut | Run across the welcome carpet to the arch | The carpet reels away. Jump, then follow the rolling entrance back. | A longer stretch unwinds under the takeoff. |
| 22 · Say Paneer | Cross the portrait mat | Jump for the flash. Climb instant prints before the wet one slips. | Second exposure or earlier slipping print. |
| 23 · Baraat Express | Jump the gap | Step on the dhol, stop steering on the carriage, jump off near the far bank. | A higher bounce or a delayed reversal. |
| 24 · Buffet Queue | Rush past the pots | Time the cooker and choose between an uphill belt or a two-tier buffet shortcut. | A false lull in the steam or a trailing stack of dishes. |
| 25 · Left Jutti | Climb the gifts | One lid sinks. Take the actual shoe and return over newly opened gifts. | Lid gives less time or the cousin moves his box closer. |
| 26 · Musical Statues | Follow the dance lights | Stop still during the silence. Wait out the confetti cannon. | Short opening beat or a second burst. |
| 27 · Phool Jhoola | Run left off the balcony | Ride a suspended swing across open sky. Keep feet down under the garland. | Swing hesitates before switching hooks or a longer garland blocks jumps. |
| 28 · Valet Parking | Outrun the wedding car | Jump the pots, climb the luggage and let the car break the gate. | Car lunges after a delay or the pot stack spreads. |
| 29 · Right Jutti | Race the searchlight | Shelter behind screens, then follow the genuine embroidered shoe through a shuffle. | Beam reverses early. A decoy sends you back without losing an attempt. |
| 30 · One Last Photo | Jump to lift the cousins’ ribbon and take the pair up to the dais | The groom turns out to be a cardboard sign. Return over the canopy to the real groom, then pose. | The cousins fake the first ribbon lift, the step sinks sooner or the return gap grows. |

Design references include [the street chapter](STREET_STORY.md), [Last Local](RAILWAY.md), [shared expectations and counterplay](GAME_SYSTEM.md) and [the wedding custom](https://www.weddingwire.in/wedding-tips/punjabi-wedding--c1038). Avoid a rhythm-only route that relies on music, a random shoe lottery and invisible platforms. Use the lights, embroidery, real collision edges and prop motion.

## Ten reversals

Every stage changes the decision the player makes. These are implementation notes and spoilers. Keep the map and first-attempt HUD free of solutions.

| Stage | Assumption and visible reversal | Counterplay and retry |
| --- | --- | --- |
| [21 · Charge](builds/wedding/tricks/charge.png) | The welcome arch retreats, then a striped axle charges back. | Clear the wheels and turn back when they park. The next charge waits longer, catching the original early jump. |
| [22 · Double](builds/wedding/tricks/echo.png) | Pausing on a print seems safe. A red negative develops and replays the runner’s position and pose. | Keep moving or change height. On retry the double follows more closely. A death clears its history. |
| [23 · Recoil](builds/wedding/tricks/reversal.png) | Approaching the front of the carriage makes the whole deck roll back. | Release the stick and let it recover. The changed carriage hesitates, retreats farther and still gives a full takeoff window. |
| [24 · Queue](builds/wedding/tricks/queue.png) | Cutting the line collides with guests. After they leave, they rush back through the shortcut. | Follow the last guest, clear the gap before the rush or use the lower belt. The opening shifts later. |
| [25 · Escape](builds/wedding/tricks/collapse.png) | Taking the shoe destabilises the shelf, then the two return decks. | Move left immediately. After a miss the shoe stays collected and the timer waits for movement from the checkpoint. |
| [26 · Drift](builds/wedding/tricks/freeze.png) | During the encore, the drum restarts while the sign still says FREEZE. The tiles carry the player 93 px right. | Let go and trust the sign. A missed encore shifts the runner 106 px left on the longer freeze. |
| [27 · Hook](builds/wedding/tricks/hooks.png) | A second coupling catches the swing beyond mid-arc. It travels 64 px farther left and rises 36 px. | Stay aboard through the transfer and jump for the bank. The alternate stalls before the coupling moves. |
| [28 · Landing](builds/wedding/tricks/brakes.png) | The courtyard car brakes, moves forward and reverses through the likely landing. | Clear the boot as the lights go out. On retry it brakes farther away and holds for 0.76 s instead of 0.16 s. The opening chase retains its own key. |
| [29 · Theft](builds/wedding/tricks/thief.png) | The real shoe starts a chase. A cousin doubles back near the final arch. | Jump within 54 px of the cousin with feet above y 525. If missed, the cousin waits 318 px left of the arch. The wrong shoe and missed catch cost no attempt. |
| [30 · Getaway](builds/wedding/tricks/camera.png) | Confetti and a banner suggest success. The photographer takes the camera left. | Chase left and jump to recover it near the stop 450 px back. Return right to the arch and finish the real photo. No score or ticket is banked until the final pose. |

The last two gags change the objective without killing the runner. The catch is untimed and both actors wait after a missed grab. The 29 chase starts at the real shoe. The 30 getaway starts only after the live mat. The last part of that runway stays clear for the return.

## Route reference

Opening area world positions below refer to the runner’s feet, measured from the upper left. The optional tickets bob by four pixels. The [level controller](scripts/wedding.gd) owns geometry, clocks, contacts and retry state. [Moving prop art](scripts/wedding_trap.gd) shares these positions and timers. [Wedding art](scripts/wedding_art.gd) also supplies the intro, guests and portrait. The archived screenshots directly in `builds/wedding/` show the earlier layout. Use the ten reversal captures above for the current tricks. The earlier layout captures below show the surrounding routes.

| Room and capture | Surfaces and route | Safe restart | Ticket centre |
| --- | --- | --- | --- |
| [21](builds/wedding/redesign/moving.png) | Cross the unrolling bridge at y 584. Past x 1330 the arch moves from 1660 to 1772 then charges to 1055. Jump the wheels and go back. | Entrance | 723, 426 |
| [22](builds/wedding/redesign/print.png) | After the booth, climb three prints at y 510, 440 and 378. Keep moving across the middle print. | 979, 584 after the camera | 1510, 337 |
| [23](builds/wedding/redesign/carriage.png) | Full steer onto the drum. Lift your thumb after landing on the carriage. Let the front recoil and recover, then jump to the right bank at x 1790. | Entrance. The carriage returns each cycle. | 1756, 337 |
| [24](builds/wedding/redesign/steam.png) | Clear the cooker, then use the belt at y 584 or climb the counters at y 492 and 404. Plates slide against you below. | 914, 584 | 1580, 337 |
| [25](builds/wedding/redesign/return.png) | Climb boxes at y 521, 437 and 353. Touch the shoe at x 1340. Jump left via y 270 and 215. Falling costs an attempt and preserves the shoe. | 1320, 353 with shoe | 740, 124 |
| [26](builds/wedding/redesign/dance.png) | Cross x 495–1250 in bursts. Watch the shrinking bar and symbols. Get beyond the confetti pit during its quiet phase. | 1360, 584 | 916, 425 |
| [27](builds/wedding/redesign/swing.png) | Start on the right. Jump onto the flower swing at its high point, ride left and jump to the bank ending at x 831. | 744, 380 on the left bank | 895, 269 |
| [28](builds/wedding/redesign/chase.png) | Run from the car and leap onto the luggage from the left. Let the valet hit the barrier. | Entrance. Chase resets. | 1300, 419 |
| [29](builds/wedding/redesign/swap.png) | Grounded runners are safe inside the three curtains. Watch the red and gold shoe trade places with the grey one. The real one settles at x 1820 and starts the chase. | 1540, 584. Decoy sends you to 1560 without dying. | 1580, 426 |
| [30](builds/wedding/redesign/standee.png) | Jump in front of the cousins. Climb y 515, 430 and 350. At the standee, turn left via the canopy at y 268 and 232. Cross the mandap before delivering to the real groom. | 1156, 600 then 2160, 350 | 1094, 86 |

At the [real groom](builds/wedding/redesign/pose.png), the hazards stop. Jump more than 55 px above the deck within 108 px of the camera mat centre at x 540. There is no timeout or penalty. The [portrait](builds/wedding/redesign/portrait.png) resolves the story. Jump after the card to open Chapter 4 (*Lunch Break*, Stage 31).

## Courtyards and pacing

The first arch takes the runner into a second playable area within the same stage. Continue right even after a leftward approach. Take the ticket before crossing. Stage 30 returns from the mandap to the real groom and the untimed pose. Each stage keeps its original record key.

Godot desktop, 60 physics ticks/s, simulated joystick and swipes, all tickets, no deaths. Times include waits and turns through first exit contact. Changed runs seed every trap independently before starting. Counts cover both areas.

| Stage | Encounters | Fresh / changed seconds | Second area and keys in route order |
| --- | ---: | ---: | --- |
| 21 | 5 | 17.1 / 17.1 | Toran. Clear the rolling flowers `petals`, leap off `scissor_gap`, jump the box under `welcome`. |
| 22 | 5 | 18.0 / 18.9 | [Darkroom](builds/wedding/courts/negatives.png). Climb the shifting `negatives` and wait out `exposure`. |
| 23 | 4 | 19.7 / 20.5 | Band Baja. Walk onto `bass` to launch across the gap. Pass under `brass` between drops. |
| 24 | 6 | 23.5 / 25.9 | Mithai. Jump a bouncing `laddoo`, take the high or low route at `tables`, jump `tea` after the steam. |
| 25 | 6 | 21.8 / 21.8 | Shagun. Climb retreating `parcels`, clear a feinting `cousin`, leap from the sinking `envelope`. |
| 26 | 5 | 22.7 / 24.3 | [Encore](builds/wedding/courts/remix.png). The `remix` drum fakes a restart. Keep still on red. Jump the weaving `dancer`. The [false EXIT](builds/wedding/courts/blackout.png) drops with the `blackout` tiles. Jump again on landing. |
| 27 | 6 | 28.1 / 29.0 | Rooftops. Clear `planters`, climb `trellis`, watch the swinging `lantern` lift, cross the falling `awning`. |
| 28 | 7 | 27.5 / 27.6 | Car park. Dodge moving `cones` and the `valet`, choose a `ramp` route, jump the [backing car](builds/wedding/courts/reverse.png) `reverse`, walk under the lifted `boom`. |
| 29 | 6 | 31.2 / 33.4 | Green room. Stop in the [reflection](builds/wedding/courts/mirror.png) `mirror`, use either `wardrobe` route, leap the patrolling `sentry`, wait for the `curtain`, identify the moving guest among `twins`. |
| 30 | 9 | 42.4 / 44.9 | Mandap. Wait out `sparks`, climb shifting `steps`, launch from the `band` drum, pass under the [chandelier](builds/wedding/courts/chandelier.png), cross the falling `aisle`, jump the live `portrait` mat. |

The [stage controller](scripts/wedding.gd) uses `COURTS` to define the distance between encounters and ordered keys. Entry saves at court start +160. Later safe landings save at the previous centre +430, before the next trigger. The 36 courtyard keys extend the 23 opening keys. A fall belongs to the nearest crossing. Direct contact belongs to the moving object or its route. Retry changes only the affected encounter. Moving hazards accelerate or shift, drops happen earlier, overhead props stay down longer, flashes and jets repeat, drums launch higher and the portrait mat widens. The encore light stays red until 2.42 s instead of 1.85 s. The fake beat plays at 1.24 s. All audio cues have visual counterplay.

## Lobbies

Added in cycle 3. A lobby now stands between the arch and each courtyard, with a checkpoint at its far end. `court_door` is the lobby’s left edge and `court_start` still marks the courtyard, so older positions keep their meaning. See [visiting traps](GAME_SYSTEM.md#visiting-traps) for how they share this chapter’s retry memory.

| Stage | In the lobby | After a miss |
| --- | --- | --- |
| 21 | A cold-fire pot sprays as you reach it | It sprays twice |
| 22, 27 | The videographer’s drone dives at your shadow. Keep moving | It aims ahead of you. Pause as it commits |
| 23, 26 | A dance floor. Tiles glow, then burn on the beat | The lit tiles travel the other way, faster |
| 24, 28 | An uncle who leaps when the mood takes him. Pass underneath | He sits longer, on another beat |
| 25 | Cold fire, then the uncle | Each changes by itself |
| 29 | Cold fire, then the drone | Each changes by itself |
| 30 | Dance floor, then the uncle | Each changes by itself |

## Trap memory

`_rule()` registers the marker, text and type. `_miss_trap()` forwards real contact or fall ownership to the shared `_miss()`. `_retry()` derives changes from this run’s clues, restores platform collision and resets clocks. `returning` and `player.spawn` keep the shoe, direction and route unlock. Pause stops the room and its riders together. Reopening the scene discards the run. Markers are hidden on the first approach. A plate indicates a jump and a badge marks a decision.

| Room and instance | Trigger and consequence | Change after a miss and counterplay | Marker x, y |
| --- | --- | --- | --- |
| 21 `carpet` | At x 478 the carpet rolls away from x 665–824. Falling below the stage counts as a miss. | At x 420 it also takes the hem to x 600. Jump earlier. | Plate 566, 584 |
| 21 `charge` | Past x 1330 the return starts at 0.24 s. Within 105 px of the axle keep feet above y 546. | Return at 0.82 s. Jump later. | Plate 1480, 584 |
| 22 `flash` | At x 475 start the lens. Ground-level feet within 122 px of x 690 at 0.71 s lose. | Shots at 0.53 and 0.99 s. Stay off the mat or jump through both. | Plate 553, 584 |
| 22 `prints` | A fall on the print crossing. Landing on the middle print gives 0.62 s before it falls. | Just 0.29 s. Jump again on landing. | Plate 1067, 584 |
| 22 `echo` | From x 1005 to 1800 the negative replays motion 61 physics ticks behind. Contact within 31 px horizontally and 67 vertically. | Delay falls to 38 ticks. Keep climbing. | Badge 1020, 584 |
| 23 `dhol` | Grounded contact x 658–716 launches at 710 px/s. Falls before boarding belong to the drum. | 775 px/s. Steer until over the carriage. | Badge 610, 584 |
| 23 `carriage` | Fall after boarding. The float normally moves 526 px from x 922. | 458 px reach. Recoil waits 0.28 s and pulls back 148 px instead of 111. Wait on board for recovery. | Moving plate 113 px from deck start, y 495 |
| 24 `steam` | x 403 starts the cooker. Steam is live 0.46–1.11 s. The pot itself blocks feet below y 540 within 54 px of x 690. | Second plume 1.43–2.15 s. Wait, then jump. | Badge 536, 584 |
| 24 `plates` | After x 1330, a stack slides from x 1810 at 285 px/s. Feet below y 525 within 44 px get hit. | A second stack follows 137 px back. Jump both or use the shelves. | Plate 976, 584 |
| 24 `queue` | At x 930 guests start leaving after 0.24 s. They rush back 1.84 s after departure starts. | They leave after 0.69 s. Follow the last guest. | Badge 945, 584 |
| 25 `lid` | The lid at x 802–1040 sinks after 0.66 s. Dropping back below y 550 after touching it counts. | 0.32 s before the drop. Leave immediately. | Plate 644, 521 |
| 25 `jack` | Walking left past x 632 releases a cousin at x 408. He rises 69 px from the box. | Trigger x 742, box x 467. Jump sooner. | Plate 604, 215 |
| 25 `collapse` | Shoe shelf drops after 1.44 s. Subsequent decks drop at 1.7 s intervals. | First drop after 0.94 s. On retries the timer starts on movement. | Badge 1290, 353 |
| 26 `dance` | Past x 466, a 2.73 s cycle has 1.4 s green, 0.5 s amber and 0.83 s red. Moving above 10 px/s or airborne on the floor’s red beat costs a try. | The opening cycle starts 0.66 s in. Plant both feet before red. | Badge 459, 584 |
| 26 `confetti` | x 1486 lights the fuse. A 0.48–1.25 s burst covers x 1780 ±60. | Another volley at 1.57–2.28 s. Wait outside. | Badge 1500, 584 |
| 27 `swing` | Passing left of x 2030 starts the swing. Falls into the open gap belong to it. | A 0.55 s stall partway. Watch the seat reach the left bank. | Plate 1940, 380 |
| 27 `garland` | Feet above y 354 within 69 px of x 460 hit flowers. | Clearance zone widens to ±114 px. Stay grounded. | Badge 665, 380 |
| 28 `pots` | Feet below y 531 within 52 px of x 708 hit the pots. | Pots spread to ±93 px. Centre the jump. | Plate 563, 584 |
| 28 `car` | After x 338 the car waits 0.60 s then pursues at 330 px/s. Within 116 px, feet below y 509 are hit. | It holds 1.30 s then lunges at 436 px/s. Jump onto the cases. | Plate 1100, 584 |
| 29 `spot` | The beam sweeps between 494 and 1458. Within 60 px it catches exposed runners. | It briefly reverses after 1.16 s of travel. Stop on the floor within 76 px of x 655, 966 or 1277. | Badge 449, 584 |
| 30 `ribbon` | Jump after x 308. A low ribbon across 688 ±85 catches the runner until lifted. | A false lift drops at 0.68 s. The real opening settles at 1.83 s. | Badge 412, 600 |
| 30 `stair` | Falling on the outward climb. The centre stair sinks 0.72 s after landing. | 0.37 s before it falls. Jump promptly. | Plate 1152, 600 |
| 30 `veil` | At x 1460 the return crossing rolls away at x 1000–1190. Dropping off after the reveal costs a try. | The hem also vanishes to x 1244. Leap from the edge. | Plate 1280, 232 |

## Verification

Godot 4.8 desktop passed 273 [contact and retry checks](tests/check_wedding.gd). The short setups exercise live collisions, pause, repeat misses, marker ownership, retained tickets, shoe collection and a no-ticket ending. [Input routes](tests/play_wedding.gd) cleared all ten stages with all tickets on fresh and seeded changed patterns, using joystick and swipe events at 1386 × 640. Both completed the portrait and replayed 21. [Commands and related checks](HANDOFF.md#verification-and-build). Screenshots are desktop renders at phone aspect. Android export and physical device playtesting are pending.
