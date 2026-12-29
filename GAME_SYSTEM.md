# India: Hard Mode · Shared game design and systems

[Agent instructions](AGENTS.md) · [Current build and tests](HANDOFF.md) · [New chapter template](CHAPTER_TEMPLATE.md) · [Level & trap template](LEVEL_TEMPLATE.md)

## Stage pacing

Use this baseline for new chapters and major redesigns. Chapters 1 and 2 retain their existing lengths. Treat each row as a design target for a clean route, including required waits, reversals and traversal. Count independent trap encounters, not individual spikes, jumps or decorative props.

| Local stage | Clean seconds | Encounters |
| --- | ---: | ---: |
| 1–3 | 15–20 | 3–4 |
| 4–6 | 20–25 | 4–5 |
| 7–9 | 25–35 | 5–7 |
| 10 | 35–45 | 7–9 |

1. Establish a readable rule through play.
2. Let a familiar object break the player's prediction. Preserve an observable solution even on the first try.
3. Combine that rule with a second decision. Change direction, elevation, route or timing. Avoid empty corridors, repeated identical obstacles and waiting just to reach a time budget.

Checkpoint stable ground after a demanding section. Keep the next trigger ahead of the spawn. Retain earned story progress and tickets. Test each miss separately and verify a later miss keeps its changed version. Time fresh and fully changed routes from control to exit at 60 physics ticks per second. Exclude deaths, loading and end cards. Record ticket collection and input method. Also check the no-ticket path. Use physical playtests for first-time difficulty and touch comfort. [Wedding timings](WEDDING.md#courtyards-and-pacing) give a worked example.

## The player experience

A boy has an ordinary errand. His surroundings seem to understand what he is about to do. The player laughs at the ambush, thinks “I know how to beat that now,” and tries again. The obstacle gets one more chance to fool them. After that, careful observation and skill should win.

**Example from Street 02.** A loose manhole lid hides a water jet. A player who jumps cleanly can continue without seeing a hint. A player who gets soaked returns to a marked spot. They remember the first burst and may start running as it subsides. This time a second burst follows. They can jump the first and keep moving, or wait for both. If they miss again, those same two solutions still work.

This is local, authored behaviour. The game needs no network, model or player profile. The design goal is a funny, fair surprise even when the player understands the controls perfectly.

## Rules for every story

| Keep consistent | Let the chapter invent |
| --- | --- |
| One story, ten stages, one optional gold ticket per stage | A goal, setting, recurring joke and recognisable objects |
| Left, right and jump with two-thumb input | Routes that climb, drop, fold back, branch or change direction |
| First encounter, local clue after failure, one learnable change | What the player expects, what fools them and how to escape |
| Honest collision boundaries, safe respawns and readable operating states | Palette, silhouettes, sound cues, props and character reactions |
| Stable global stage IDs, best attempts and banked tickets | Story objectives, transitions and the final payoff |

Use the small blue-shirted character, dark pixel outlines and clear contrast between scenery and playable surfaces. Refer to the [visual concept](assets/references/gameplay-concept.png). Give each setting its own character through local details, movement and sound. Keep English and Hinglish lines short enough to read while moving. The intro should explain the errand without naming the hidden trick.

### Build difficulty across ten stages

The ten-stage length is agreed. This pacing is a starting point for design.

| Local stages | What changes | Fairness check |
| --- | --- | --- |
| 1–2 | Establish movement and one familiar expectation. Give the first twist a small consequence. | A clean first clear is possible. A miss puts the player close to the lesson. |
| 3–4 | Let similar objects behave differently. Introduce a delayed action or convincing false finish. | The player can see the difference before the last safe decision. |
| 5–6 | Change the route or direction. Use vertical space, a shortcut or a nonlethal setback. | A checkpoint preserves progress through the difficult section. |
| 7–8 | Combine learned mechanics. Let remembered timing or a familiar doorway lead to a mistake. | Each failure has an identifiable cause. The safe response to one trap still leaves a way past the next. |
| 9 | Change one condition such as visibility or timing. | Keep footing, active danger and recovery readable on a phone. |
| 10 | Recombine the best ideas, add one last reversal and resolve the story. | The climax has a safe restart. The story can end without the bonus ticket. |

Before building, explore different trap families and record which idea best fits the setting. Write down what a player will probably do, why it seems reasonable, what happens instead and the escape. A faster version of the same obstacle rarely carries an entire story.

## Designing fair deception

The intended reaction is “I should have seen that coming.” Start with a reasonable player decision. Give the world one visible reason to reconsider it. Make a mistake funny and recoverable. Use [the wedding examples](WEDDING.md#ten-reversals) as references and invent a different interaction for a new setting.

| Local stage | Intended intensity out of 10 | What to challenge |
| --- | ---: | --- |
| 1–2 | 4 | A familiar object changes roles. The player can see the escape. |
| 3–4 | 6 | The obvious shortcut has a cost. A second route or a timing window stays available. |
| 5–6 | 7 | A previously helpful habit becomes risky. Preserve the earned objective and restart on stable footing. |
| 7–8 | 8 | Chain a movement change with a landing decision. Leave enough time to respond on a phone. |
| 9 | 9 | Turn apparent success into a recoverable pursuit. Keep the target visible and catchable. |
| 10 | 10 | Stage a false finish, then resolve the story with a clear final action. Only the real finish writes records. |

These numbers describe design intent. Measure frustration with players separately. For each stage document the tempting action, the commitment point, the visible tell, the safe response, and how the retry counters remembered input. Give adjacent stages different answers. If one tactic such as waiting or jumping at the first motion solves both, reconsider the second trick before increasing speed or length.

- Preserve controls, pause, saves, earned tickets and story progress. Environmental motion must not count as voluntary input in a freeze. Keep an idle checkpoint safe until the runner commits.
- Keep essential operating signals truthful even during a fake sound, sign or celebration. Let the player finish with audio muted. A false finish cannot imitate a purchase, write a record, remove a reward or change scenes.
- Use deterministic movements and bounded response windows. A pursuer or fleeing target must remain recoverable if the player stops. A harmless gag does not need a death key. Every lethal action needs a specific key, cause and stable second version.
- Validate a successful first attempt, a real miss and a repeated miss, changed input, idle respawn, retained pickups, a no-ticket finish and replay. Check one isolated change as well as the combined route. Record automated times separately from first-time player feedback.

## Trap memory

**The unit of memory is one obstacle in one stage run.** A run begins when the scene loads and includes checkpoint retries. A new scene starts a new run. The attempt counter is for scoring and flavour text.

| Event | What the player sees | What the stage retains |
| --- | --- | --- |
| First approach | Normal scenery and any cues required to operate it. No advance takeoff plate, caution badge or tutorial naming the trick. | No entry for this key. |
| First successful pass | Continue immediately. | Passing alone earns no failure clue. |
| First failure | A clear consequence and short death animation. | Record the specific key, a hidden marker and the relevant hint. |
| Respawn | A local marker and a short, playful ragebait reaction (no step-by-step spoiler). The trap can exploit the player's previous timing or route. | Activate the changed behaviour for this key. Other obstacles retain their own states. |
| Further misses | The same changed rule, one marker per failed obstacle and a short reaction. | Reuse the selected timing, position or pattern. Reset transient animations and collisions. |
| Restart a stage from the test grid or load a new scene | Original behaviours and a clean view. | A new scene clears run memory. Saved results survive. |

A changed pattern may react to input. For example, a missed pothole can move toward the next predicted landing, within a safe limit, then lock in place. A second driver can brake instead of charging. A barrier can almost rise before the real opening. Define the moment the new behaviour locks and keep it consistent after that.

### What to hide and what to show

- **Hide advance answers.** A jump arrow on every patch, a warning above an untouched trap or an opening line explaining the trick spoils discovery.
- **Keep functional cues.** A lamp indicating clearance, a trolley's steering pads, a moving platform edge and a switch's current state let players act. Use shape, motion or position alongside colour. A deceptive sign can be part of the joke if the real escape is observable.
- **Make the clue local.** A jump plate belongs on a reachable takeoff surface. A warning badge belongs near a safe decision point. If the pit moves, move the clue with it. Never reveal every hazard after the first death.
- **Keep failure text ragebait, not a tutorial.** Show a single **2–5 word**, playful, non-offensive English or Hinglish quip for **2.2 s** (`GameFX.roast()` and `_show_helper()` do not stack prefixes onto explanations). Do not spell out solutions in retry banners or mid-stage coaching callouts. See [the ragebait writing guide](LEVEL_TEMPLATE.md#4-ragebait-copy--hint-control-rules).
- **Keep recovery fair.** Death, a harmless bounce and a story reversal are different events. A mirror teleport or a missed train step can teach through animation without charging an attempt. Preserve a safe alternate route. Keep touch controls, pause, records and earned rewards dependable.

See the same garage approach [before a miss](builds/trap-memory/street-3-first.png) and [after missing only the second pit](builds/trap-memory/street-3-retry.png).

## Godot architecture

| Responsibility | Current owner | Extension point |
| --- | --- | --- |
| Title, chapter map, pause and intro | [front.tscn](scenes/front.tscn), [front.gd](scripts/front.gd), [journey_art.gd](scripts/journey_art.gd) | Reuse the same browser at startup and while paused. [title_art.gd](scripts/title_art.gd) draws the logo. |
| Chapter order, scene paths, records and story copy | [chapters.gd](scripts/chapters.gd) | Use `BOOK`, `CHAPTER_SIZE`, `STORY_LINES`, `path()`, `play()`, `count()` and `next_stop()`. |
| Stage lifecycle and street layout | [main.tscn](scenes/main.tscn) and [main.gd](scripts/main.gd) | Instance the scene to retain `TouchControls`. Streets 01–04 use the base layout. A different setting can override setup and physics as [railway.gd](scripts/railway.gd) does. |
| Movement, death, door entry and respawn | [player.gd](scripts/player.gd) | Connect `fell`, `died`, `jumped` and `exited`. The player owns motion and animations. The stage owns failure attribution and progression. |
| Input and HUD | [touch_controls.gd](scripts/touch_controls.gd), [game_fx.gd](scripts/game_fx.gd) | Reuse the joystick, swipe detection, pause, feedback and sound. |
| Optional ticket and records | [ticket_punch.gd](scripts/ticket_punch.gd), `_record_clear()` | Keep the ticket through retries. Bank it on clear. A story item such as Didi's red ticket has separate state. |
| Trap behaviour and art | [street_hazard.gd](scripts/street_hazard.gd), [street_challenge.gd](scripts/street_challenge.gd), [rail_traps.gd](scripts/rail_traps.gd), [rail_art.gd](scripts/rail_art.gd) | Keep timing, visible motion and contact checks together. Let the stage supply the retry state and manage checkpoints. |

### Opening and chapter navigation

The title has two main actions. **Play** begins Didi’s call. **Continue** uses the earliest missing `best` key in chapter order. Once every stop is cleared, **Play Again** returns to the first stop. Clearing a later test stage never skips an earlier gap. A saved score records a clear. Checkpoint positions and retry clues stay in the live scene.

**Chapters** lays out ten stops over a skyline. Green marks a clear, gold marks the selection, and ticket icons mark banked bonuses. Tap a stop to read the ticket and then confirm to travel. Keep every stop selectable. Use the ticket and pause card for story, attempts and score details. Leave only pause and brief event feedback on the playfield. Keep essential in-world signals visible.

Entering the first stop from the title or map plays three short beats, each with a speaker, line and sound. A beat advances after 2.9 seconds or on Next. Skip enters gameplay. Later stops load directly. After the end card on Stages 10 and 20, Jump calls `_open_browser()` with the next chapter index. Stage 30 ends with an untimed photo pose, then Jump after the card replays Stage 21 directly.

**Touch controls.** Inherit the `TouchControls` layer in [main.tscn](scenes/main.tscn). [The gesture handler](scripts/touch_controls.gd) anchors a translucent joystick inside the lower-left safe area. Only a contact starting on the joystick can steer. It owns the stick until release, even if dragged outside the ring. The centre ignores 11 canvas pixels of drift. Horizontal motion ramps to full speed at 46 pixels. Keep the normal 300 px/s maximum and apply trap inversions and slide physics after reading the axis. The stick fades near the runner. Pause, focus loss and scene exit clear held input.

Either thumb can swipe up to jump. A mostly vertical rise of 42 pixels queues one jump. Lowering the thumb by 28 pixels rearms it. A swipe outside the stick can jump in place. [The player](scripts/player.gd) reads `wants_jump()` for keyboard and swipe input. Use the same method for chapter endings. Keep the instructions in the intro and on pause. Preserve the existing jump buffer and edge grace.

**Wide screens.** Use canvas item stretch with an expanding aspect. The reference view is 1280 × 720. Use `_follow_camera(target)` for horizontal tracking. It accounts for camera zoom, world width and narrow rooms. Size sky layers, masks and overlays to the viewport. Keep controls and story cards centred or anchored within the safe area. Check [the bazaar](builds/gestures/bazaar.png), [Street 09](builds/gestures/stage-09.png) and [Stage 13](builds/gestures/stage-13.png). [The input tests](tests/check_retries.gd) cover joystick travel, simultaneous gestures and pause. Run all chapters with [touch events](tests/route_input.gd) before shipping.

**Pause** sets `pause_open`, releases held touch actions, stops player physics and silences ongoing effects. Stage physics and independent hazards must respect that flag. The browser gets the same records and keeps the level alive while navigating. Back cancels a preview. Resume restores the active run. Confirming another stage loads a fresh scene. The direct test grid is available only when `OS.is_debug_build()` and `show_test_menu` are both true. It bypasses dialogue and starts fresh, including on the current stage.

The station line draws on [Central Railway’s Mumbai division map](https://rb.indianrailways.gov.in/uploads/directorate/civil_engg/pdf/2022/CR%20CSTM%20Mumbai%20Divn%20Map%202022.pdf). The layout uses [progressive disclosure](https://www.nngroup.com/articles/progressive-disclosure/) to move detail into the selected ticket. The direct start, spaced buttons and optional story sequences follow the [basic](https://gameaccessibilityguidelines.com/basic/) and [intermediate](https://gameaccessibilityguidelines.com/intermediate/) Game Accessibility Guidelines.

### State lifetime

| Lifetime | Examples | Reset rule |
| --- | --- | --- |
| Attempt | Velocity, timers, moving bodies, temporary inversion, collision flags, recent shadow path | Restore a safe starting configuration on death. A changed trap can start with a different timer. |
| Stage run | `retry_clues`, learned positions, current checkpoint, route progress, attempts and `punch.collected` | Survive ordinary retries. Reset when loading a fresh stage. Decide which story switches belong to the checkpoint. |
| Saved locally | `best` and `tickets` in `user://street_records.cfg`, keyed by `str(street_number)` | Update on clear. Keep the fewest attempts and previously banked tickets. Preserve IDs 1–30 when adding content. |

Current movement references are 300 px/s running speed, 980 px/s² gravity and a −470 px/s launch. The jump buffer is 0.10 s and edge grace is 0.067 s. At full speed a level-ground jump travels roughly 285 pixels. Leave a margin for thumb timing, elevation, moving surfaces and landing width. Verify the route in Godot. A change to shared movement affects every chapter.

### Verbs from Chapter 5 on

Each new chapter adds one movement verb to [player.gd](scripts/player.gd). All reuse the swipe-up gesture, so the controls never grow. A verb is off unless its stage turns it on.

| Chapter | Verb | Player state |
| --- | --- | --- |
| Kati Patang | Jump again in the air and hold to glide | `can_glide` |
| Baarish | Swim up with repeated jumps | `water_y`, `afloat()` |
| Mela | Flip gravity, by light or by hat | `set_pull()`, `can_flip`, `flip_spent` |
| Lights, Camera, Panga | Shout CUT in the air to freeze the set | `can_cut`, `cut_spent`; the stage owns `held` |

### Visiting traps

[guests.gd](scripts/guests.gd) lets the hand-built stages of Chapters 1–4 carry stage-kit rigs without rewriting their routes. `_start_street()` adds one `Guests` node per level. It decides where the visitors stand, how much ground is added (`EXTRA`, `LOBBY`) and where the new checkpoints are.

- Every miss goes through the level’s own `_miss()`, with keys that start with `guest_`. Clues, changed forms, Ulta mode and records work as they do for older traps.
- `_tick_extras()` ticks the visitors, so they stop with the stage’s pause and death.
- [guest_rigs.gd](scripts/guest_rigs.gd) holds the traps. Its makers take any host with `add_rig()` and `tag()`, which is how the daily run borrows them.
- Leave 300 px of quiet, flat ground on both sides. In a route test, `route_input.gd` applies each visitor’s `pilot()` on top of the written route.

### Daily run

[daily.gd](scripts/daily.gd) holds one run in `Daily.run`. Any scene that starts something else must leave it empty; `front.gd` does this for launches, Home and Chapters. Starting a run spends the day's counted attempt, so quitting cannot reroll it. A restart is practice. Three of the ten chunks (`Daily.VISITS`) come from `_visits()` in [kit.gd](scripts/kit.gd): street, station, wedding and office trouble dropped into the day’s theme.

### Sound effects

The `GameSound` autoload in [game_sound.gd](scripts/game_sound.gd) owns ten reusable players on the Effects bus. Two slots stay available to important cues when ordinary sounds fill the other eight. Duplicate triggers are throttled by physics time, a limiter caps peaks, and physical sounds vary slightly in pitch. Keep signal pitches consistent. The mixer survives scene changes so a clear can finish ringing. Opening pause stops active effects. The volume and mute preference lives in `user://audio.cfg`, separate from records.

- **Movement** comes from [player.gd](scripts/player.gd). Keep footfalls on grounded stride frames and landings tied to impact speed. The stage sets `floor_sound` in `_start_street()`. Give wooden bodies the `timber` group. For a new material, register matching `_a` and `_b` samples.
- **Hazards** should play when the corresponding object moves, hits or changes state. Use the same timer as its animation and collision. A missed jet may spray twice on retry. Play each splash as it rises. Avoid advance sounds for a hidden pattern, per-frame playback and separate sound timers that keep ticking through pause. Preserve visual cues so a muted player can still win.
- **Progress** uses `_tick_extras()` for checkpoints, `ticket_punch.gd` for the optional pickup, `_begin_retry()` for a retry and `_record_clear()` for victory. An intermediate door gets a tap. A real exit gets one clear sound.
- **Adding a clip** starts with a short, trimmed, non-looping mono WAV in `assets/sounds/`. Preload it in `GameFX.SFX` and add it to `REQUIRED_SFX` in `tests/run_all_levels.gd`. Use `GameFX.play(self, "ticket", -3)` for a direct event or `GameFX.nearby(player, gate.global_position.x, "shutter", -5)` for nearby machinery. Adjust shared levels and retrigger intervals in `TRIM` and `COOLDOWN`. Run [the audio checks](tests/check_audio.gd) and verify a busy sequence by ear.

The [mix preview](builds/sound-preview/India-Hard-Mode-SFX.wav) sequences street, railway and wedding cues with the gain trims from the mixer. The 39 game clips are short 24 kHz, 16-bit mono WAVs edited from ElevenLabs Sound Effects v3 takes. The wedding uses `camera` on exposure and `dhol` on launch. Keep `shutter` for shop doors and `boing` for springy obstacles. The game plays these sounds offline.

**Takeoff and broken road.** The player triggers `leap` on actual takeoff. The separate `jump` clip plays for the appearing steps in Street 09. The first street pit stays silent until its cover disappears. On a retry, use `pothole_shift` when the road slides and `pothole_open` once when the cover disappears. Street 05’s existing gap only scrapes when it moves. The falling player has a separate `fall` effect.

**Audio editing.** [Cue sheet](tools/audio/elevenlabs.tsv) records the 38 source prompts and initial edit settings. [The final edits](tools/audio/foley.py) replace the tonal takeoff with a 192 ms sole push and rising air, separate the 170 ms road scrape from the 525 ms collapse, soften harsh effects and add midrange to the shadow. The source prompts describe the original takes. [Offline mastering](tools/audio/prepare.py) trims silence and shapes the attacks, fades and layers. The original menu take was too faint, so the click combines a pitched wood step and a short stone knock. Keep downloaded takes and backups in the ignored `builds/sound-sources/elevenlabs/` directory. Only the edited sounds in `assets/sounds/` are game assets. Keep OAuth, signed download links and generation logs outside the export.

Run `python3 tools/audio/prepare.py builds/sound-sources/elevenlabs/exports` with NumPy, SciPy and SoundFile installed to produce a local audition reel. Review it before using `--install` to back up and replace the bank. Refresh imports in Godot, run the audio checks and rebuild the example with `python3 tools/audio/preview.py`. The preview is an arranged listening sample and excludes randomized pitch and live limiter behaviour.

### Adding a trap

1. Give each instance a key unique within the stage, such as `"gate_0"` and `"gate_1"`. Capture the responsible obstacle when the feet leave a surface if sideways drift could misidentify a fall.
2. During active physics, read the key to choose behaviour. Freeze trap clocks and collision changes while the menu is open. Skip new hits during death, entry and completion. Preserve `_tick_extras(delta)` for shared feedback and ticket handling.
3. For a lethal trap, call `_miss(key, spot, hint, cause, jump)` on the stage. The final argument selects a jump plate when true and a caution badge otherwise. The current implementation stores marker nodes in `retry_clues`. Use membership for the changed rule. Keep extra state such as a locked landing target separately.
4. `_miss` calls `_start_death`. The player's `died` signal follows the 0.65-second animation. `_complete_death()` calls the stage's `_retry()`, then displays the short ragebait reaction for 2.2 seconds. Call `_begin_retry()` once, reset stage-specific transients and call `player.respawn()`. Keep earned progress and failed keys intact.
5. On a real exit, call `_record_clear()` once and route to the next scene or chapter card. An intermediate door or false finish must never bank a clear.

A minimal example for an indexed gate in a stage that extends `main.gd` follows. The gate would use the delay in its existing motion and collision update.

```gdscript
func gate_delay(index: int) -> float:
    var key := "gate_%d" % index
    return 0.85 if retry_clues.has(key) else 0.35

func caught_by_gate(index: int, waiting_spot: Vector2) -> void:
    _miss("gate_%d" % index, waiting_spot, "Phatak says wait!")
```

The delay changes once. The short reaction teases the miss without spoiling the timing. In the live game, [Street 05](scripts/street_05.gd) gives each shutter its own phase offset. A direct call to `_start_death()` provides a retry and reaction but bypasses marker creation and key-based memory. See [LEVEL_TEMPLATE.md](LEVEL_TEMPLATE.md) for the full blueprint, trap archetypes and copy-paste starter code.

## Implementation status

**Chapter 1 · The Forgotten Ticket** is the reference for per-obstacle failure memory. Inspect the [street guide](STREET_STORY.md), `_on_player_jump_adaptive()` for bounded movement, and the water jet's `rematch` flag for a second burst.

**Chapter 2 · Last Local** uses the same `_miss()` path throughout. See [the railway guide](RAILWAY.md) for each pattern and its key. The scanner on Stage 19 is a useful small example. Only the post that caught the runner changes its yellow interval and sends a second sweep back. A stationary player remains safe. The stage loads each new pattern during `_retry()` and advances it with the same physics clock used for collisions.

**Chapter 3 · Joota Chupai** uses [ten room layouts](WEDDING.md#route-reference) in world coordinates. The stage owns all clocks and moves the carriage, swing, collision surfaces, rider and moving clue together. Carry a shoe only after reaching it. In 25 and 30 preserve the unlocked upper route through death. In 29 a wrong shoe is a harmless setback. See [the 59 independent keys](WEDDING.md#trap-memory) for the difference between a missed obstacle, a route reversal and a story gag. The final pose is untimed.

**For stacked or moving platforms**, remember the last supporting body. If a sleeper breaks underfoot or a disabled step is crossed on descent, capture that specific failure before the player drifts away. Use a stable key based on the original layout or instance index. Move any matching clue and state label with the platform. A chase that restarts after a checkpoint can use a separate key for each section. Test the first miss, another miss on the changed pattern and a clean scene reload.

**Chapter 4 and beyond.** Prototype the first stage directly. Before publishing a chapter in `BOOK`, supply the title, short name, first global ID, scene path format, night flag, footstep material and three intro beats. Add ten `STORY_LINES` entries, ten playable scenes, matching intro art and a bonus position per stage. Wire the player and camera before calling `_start_street(number, bonus_position)`. Give the previous finale a route into the new chapter and define the new ending and replay destination. Extend [the journey checks](tests/check_journey.gd) and run both full routes for the new story. Keep prior save keys stable.

## Acceptance checks

- Run the stage fresh. Check that no bonus or forced death is required and that no upcoming solution appears in the HUD.
- Miss obstacle B after passing A. Confirm only B gets a marker and a changed outcome. Repeat the old action, verify the feint, then demonstrate the safe response. Fail B again and confirm it stays learnable.
- Fail a second trap. Verify both memories coexist, the next untouched trap remains fresh, the ticket survives and the checkpoint is safe for a full hazard cycle.
- Pause during a moving trap. Confirm the clock, collision and player stop together. Resume with no stuck touch input. Reload the stage and verify clean memory alongside saved records.
- Play all ten stages through normal input. Verify every optional ticket is reachable, scorekeeping and end-card routing. Also test the changed patterns together. Seeded tests supplement real deaths.
- Inspect rendered frames at phone size. Check text, lighting, visible collision edges and two-thumb clearance. Report actual device testing separately. Use the [test commands](HANDOFF.md#verification-and-build) and document any gaps.
