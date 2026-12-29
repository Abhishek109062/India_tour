# Chapter 2 · Last Local

[Current build](HANDOFF.md) · [Shared retry rules](GAME_SYSTEM.md#trap-memory) · [Tests](#verification)

Didi made her train at Central Station. Now the boy has to catch the last local home. The railway chapter starts with a climb and ends with a chase. Each chapter has ten stages. Drag the lower-left joystick to steer and swipe up to jump, just as in the streets.

Swipe up or press Space after the Street 10 end card or choose **Chapters → Last Local → 11 Footbridge → Play**. The [night intro](builds/journey/intro-rail.png) opens with Didi thanking the boy. He plans to take a local home, then hears the final boarding call. Next and Skip are available. Use [the map](builds/journey/rail.png) to revisit the streets. After Stage 20, swipe up or press Space to open the [Joota Chupai](WEDDING.md) introduction and start Stage 21. Stages 11–16 retain their original save keys. The original Stage 16 chase is now called Shadow Seat.

## Railway sound

The [shared sound system](GAME_SYSTEM.md#sound-effects) gives platforms a metallic footfall. Timber sleepers sound hollow before they crack. The parcel lift clunks as it restarts, luggage swishes through the bottom of each swing and trolleys clatter with distance travelled. Each active red scan has its own sweep. The guard whistle and wheels mark departure on Stage 20. Open **Railway** to adjust or mute effects.

## Trap study

[Patrick Curry's platformer design examples](https://patrickcurry.com/leveldesign/) separate the difficulty of a jump from what happens if you miss. An 80-pixel climb leaves room below the player's apex. The difficult part can then be reading what the stair does. [Maddy Thorson's notes on forgiveness](https://www.maddymakesgames.com/articles/celeste_and_forgiveness/index.html) support keeping the short grace and jump buffer windows. [Game Maker's Toolkit on four-step design](https://www.youtube.com/watch?v=dBmIkEvEBtA) informed the plan to introduce a movement, complicate it and then give the player a reason to reuse it.

## What changes after a miss

The intro, map and pause card carry the story. Players see the actual moving machinery, A/B state, steering pads, break timer and signal lamps. The first miss reveals one local clue after respawn. A second miss at the same obstacle keeps that version. Loading the stage again clears its memory.

| Stage | First encounter | Retry and reliable response |
| --- | --- | --- |
| 11 · Footbridge | The third step rises as you approach. Wait on step two. | After missing that landing, the step stays low and slides 60 px away. Jump near the edge. Walk down under the fan. |
| 12 · Flip Steps | Every jump swaps the solid bank, even a jump on the spot. | Only the missed step moves 42 px. Its badge and ON/OFF label move with it. Set the bank from a fixed landing. |
| 13 · Parcel Lift | The first bell sounds at a false floor. | Falling into the shaft moves that stop lower. Ride to the top and head left. Each of the two fans remembers its own hits. |
| 14 · Left Luggage | The bags swing out of phase. Jump as a bag swings toward you from the right. | The offending bag starts at a different point in its arc. Only its strip appears. Stand on it and jump forward on green. |
| 15 · Platform Shuffle | Stamp upstairs at PF 5. The board changes to PF 2 and the lower fan wakes up. | A hit moves that fan left on approach. Follow the new jump plate. A missed turnaround brings the end step closer. The stamp survives. |
| 16 · Shadow Seat | Your copy follows 78 physics ticks behind. | It appears later, then briefly takes two recorded steps per tick until 56 ticks behind. Keep moving. Each checkpoint starts a separate chase. |
| 17 · Loose Sleepers | Each timber lasts 0.55 s from contact. | Only the missed sleeper breaks in 0.41 s. Its bar matches the new time. Jump again promptly and rest on gold. |
| 18 · Shunting Yard | Stand on the right-facing arrows. The second car reverses the pads. | A missed car kicks back once halfway across. The wheels flash. Stay on the pad through the jolt and disembark at the end. |
| 19 · Signal Sweep | The first post sweeps once. The next two sweep twice. Moving horizontally through red at foot height is lethal. | Only the missed post waits 1.02 s instead of 0.72 s, then sweeps out and back. The bars show remaining passes. Stop or jump clear. |
| 20 · Last Local | Sleepers, switching steps, a pursuing shadow and a departing train share one course. | Each keeps separate memory. Miss the final gap and the striped landing pulls back 52 px. Jump at the plate. The train resets at the last checkpoint. |

### Visiting traps

Added in cycle 3. Stages 11, 12, 14 and 16–19 have a longer last platform with a checkpoint. Stages 13 and 15 use their lower deck. Stage 20 is unchanged. See [visiting traps](GAME_SYSTEM.md#visiting-traps) for how they share this chapter’s retry memory.

| Stage | First encounter | After a miss |
| --- | --- | --- |
| 11, 15, 17, 19 | Train doors open on a count of three lamps and the crowd pours out. Let them off first. On 15 you meet it running left. | They come at another beat and stay longer. |
| 12, 13, 18 | A suitcase falls from the roof ahead of you. | A second one covers the place you waited. |
| 14, 17 | A porter’s cart rolls in. Jump it. | It stops, then charges. |
| 16 | Platform cricket, with your shadow behind you. No time to stand still. | The ball stays low. |
| 18 | Pigeons under the roof, before the suitcase. | They burst twice. |

The shadow on Stage 16 starts again from the new checkpoint (`shadow_2960`).

### Implementation map

[railway.gd](scripts/railway.gd) builds the route and owns the physics clock. [rail_traps.gd](scripts/rail_traps.gd) handles sleepers, trolleys and scanner drawing and collision. Keys are scoped to one stage scene. Indices start at zero.

- `express` and `lift` identify the stair and shaft. `fan_N`, `bag_N`, `scan_N`, `car_N`, `flip_N` and `timber_N` identify individual objects. A missed fan slides 48 px along the approach. A missed bag shifts its starting angle by 1.65 radians.
- `gap_X` uses the original takeoff edge. `_build_crossings()` pairs consecutive decks. Check the special cases for stacked routes, the lift and trolley shafts before adding a branch. Ordinary missed landings move 42 px away, the luggage and turnaround decks move 30 px closer, and the two long final jumps widen by 52 px.
- `_track_crossings()` remembers the last floor. A collapse underfoot or a fall through an inactive bank takes precedence over horizontal drift. `_reset_crossings()` protects earned checkpoints. `shadow_X` uses the checkpoint spawn X so an earlier chase cannot change the next section.
- `_miss()` records the clue. `_retry()` restores positions and applies just the changed patterns. Pause freezes all of these timers. Keep the pickup, validation stamp and checkpoint through retries. Any visual change to a deck must move its collision and attached cues together.

## Gameplay captures

[Signal on first approach](builds/rail-memory/signal-first.png) · [After the first miss](builds/rail-memory/signal-retry.png) · [Returning sweep](builds/rail-memory/signal-return.png) · [Two missed steps](builds/rail-memory/flip-retry.png) · [One revealed luggage strip](builds/rail-memory/luggage-retry.png) · [Final gap](builds/rail-memory/last-gap.png)

## Verification

The [targeted suite](tests/check_railway_traps.gd) sets up short approaches, then uses physics contacts and the real death and respawn flow. The [route test](tests/play_railway.gd) uses movement inputs throughout. The second route seeds all retry patterns together. Both runs must collect all ten tickets and enter Stage 21 through the wedding intro after the end card. For the full regression suite, see [the handoff](HANDOFF.md#verification-and-build).

```sh
godot --headless --fixed-fps 60 --script tests/check_railway_traps.gd
godot --headless --fixed-fps 60 --script tests/play_railway.gd
godot --headless --fixed-fps 60 --script tests/play_railway.gd -- --rematch
godot --audio-driver Dummy --fixed-fps 60 --script tests/check_railway_traps.gd -- --capture
```
