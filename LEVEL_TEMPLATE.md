# Level & Trap Generation Template

[Shared game system](GAME_SYSTEM.md) · [Chapter plan template](CHAPTER_TEMPLATE.md) · [Agent instructions](AGENTS.md) · [Current handoff](HANDOFF.md)

Use this template to design and build **any new stage (31+)**, **new hurdle or trap**, or **ragebait reaction** so new levels stay consistent with Chapters 1–3 (*The Forgotten Ticket*, *Last Local*, *Joota Chupai*).

---

## 1. Movement & Reachability Budget

Design every gap, step, timing window and chase against the shared player constants (do not alter `player.gd` for one stage).

| Constant | Value | Practical design limit |
| --- | ---: | --- |
| Run speed | `300 px/s` | Leave slack for touch-joystick ramps (`11 px` deadzone, full speed at `46 px`). |
| Gravity | `980 px/s²` | Verify falling arcs at `--fixed-fps 60`. |
| Jump launch | `-470 px/s` | Peak height is **~112 px**; comfortable vertical step is **70–88 px**. |
| Flat jump reach | **~285 px** | Cap ordinary gaps at **≤ 220 px** (wider only with a bounce/drum/dhol). |
| Jump buffer / edge grace | `0.10 s` / `0.067 s` | Keep landings readable before the next trigger starts. |
| Hitbox | `32 × 76 px` | Feet sit at `position.y`; head is at `position.y - 76`. |
| Death delay | `0.65 s` | `died` fires after the animation, then `_retry()` runs. |
| Retry banner | `2.2 s` | One short ragebait line only; auto-clears on respawn or timeout. |
| Reference canvas | `1280 × 720` | Aspect expands horizontally — wide phones (`1386 × 640`+) see further ahead. |
| Optional ticket | `1` per stage | Must remain optional; keep the no-ticket clear intact. |

**Pacing targets** (clean route at 60 fps, including required waits and turns; exclude deaths and end cards):

| Local stage | Clean seconds | Independent encounters |
| --- | ---: | ---: |
| 1–3 | 15–20 | 3–4 |
| 4–6 | 20–25 | 4–5 |
| 7–9 | 25–35 | 5–7 |
| 10 | 35–45 | 7–9 |

---

## 2. Core Hurdle & Trap Archetypes

Pick from distinct families so **adjacent stages (and adjacent cells) never reward the same player habit**. Combine at most two rules per climax encounter.

| # | Archetype | First-try expectation | Twist / betrayal | One change after a miss (`retry_clues.has(key)`) | Code references |
| --- | --- | --- | --- | --- | --- |
| 1 | **Adaptive Landing Shift** | Jump over a fixed gap/hole | Pit or ledge moves toward the predicted landing once, then locks | Moves slightly farther or starts shifted, with the yellow plate synced to its real takeoff edge | `main.gd` (`pit_0`), `street_05.gd` (`hole`), `wedding.gd` (`steps`/`negatives`) |
| 2 | **Fake Departure / Recoil** | Vehicle/prop leaves the lane | Stops, honks/brakes, and backs into the lane | Delays the brake/turn or retreats farther before recovering | `street_challenge.gd`, `wedding.gd` (`carriage`, `reverse`) |
| 3 | **False Lift / Inverted Signal** | First motion or green means go | Amber twitch, fake first lift, or green triggers danger while red is safe | Phase shifts, or adds a false first lift before the real opening | `street_05.gd` (`shutter_2`), `street_07.gd` (`traffic`), `wedding.gd` (`ribbon`) |
| 4 | **Sinking / Collapsing Deck** | Platforms stay solid | Deck drops shortly after landing | Drop delay tightens (e.g. `0.72 s → 0.37 s`, never below `0.25 s` on touch) | `street_09.gd` (`tile_b`), `rail_traps.gd` (`Sleeper`), `wedding.gd` (`aisle`, `lid`) |
| 5 | **Triggered Burst / Double Tap** | One splash/burst ends the danger | Fires right as the player approaches | Adds a **second burst/volley** after a short lull | `street_hazard.gd` (`WATER_JET`), `wedding.gd` (`steam`, `sparks`, `flash`, `confetti`) |
| 6 | **Freeze / Red-Light Check** | Keep running past the booth | Must stop completely on red; tile drift pushes you passively | Shortens the opening beat or reverses the environmental drift | `street_09.gd` (`tt`), `wedding.gd` (`dance`, `remix`, `mirror`) |
| 7 | **Reactive Overhead / Painted Decoy** | Jump the pit / walk freely under decor | Painted hole hides an overhead beam; hanging prop swings down | Widens the clearance zone, drops earlier, or stays down longer | `street_07.gd` (`beam`), `wedding.gd` (`garland`, `chandelier`) |
| 8 | **Control Flip / Route Reversal** | Right moves right; exit ends the room | Horizontal controls swap, or an arch/platform sends you back across the room | Trigger pulls forward slightly or return gap widens; keep the sign honest once active | `street_07.gd` (`uturn`), `railway.gd` (`flip`), `wedding.gd` (`veil`, `cardboard`) |
| 9 | **Delayed Pursuer / Echo** | Pausing on a platform is safe | Shadow/negative replays your past path or a vehicle lunges | Shorter delay, faster catch-up, or longer hold before the lunge | `railway.gd` (`shadow`), `wedding.gd` (`echo`, `car`, `queue`) |
| 10 | **Non-Lethal Gag / Fake Finish** | Touching the exit or prize ends it | Celebration is fake, decoy bounces you back, or target flees with the goal | Never writes a record or costs an attempt; target stops and stays catchable | `street_06.gd` (`mirror`), `street_08.gd` (doors), `wedding.gd` (`29` shoe, `30` camera) |

**Rule of thumb for fresh ideas:** Write down:
1. *What normal habit the player brings in.*
2. *How the familiar everyday object breaks it.*
3. *One visible, mute-playable cue that tells the truth.*
4. *How the player escapes on Attempt 1.*
5. *One stable variation if they still miss.*

---

## 3. Multi-Area Layout Pattern (Opening + Courtyard)

When a stage needs higher density without endless backtracking (see `wedding.gd`'s `COURTS`), split it into two linked zones sharing the same stage ID and record key:

- **Opening zone** (`aisle` width, e.g. `1520–2580 px`): introduces the stage's signature gag + optional gold ticket (or places the ticket on the return path).
- **Arch transition**: entering the opening arch calls `_enter_court()` — does **not** call `_record_clear()`.
- **Courtyard cells**: fixed `pitch` (`990–1450 px` per cell) with safe entry deck (`+300 px`) and safe exit deck (`+400 px`):
  - **Safe seam rule:** checkpoint at `court_start + 160` on entry and at `cell_centre + 430` after clearing each cell, **before** the next trigger starts.
  - **Idle checkpoint safety:** standing completely still at any checkpoint for one full hazard cycle must never kill the runner.
  - **Independent keys:** every cell owns its own key in `retry_clues` and `rematch`.
  - **Exit:** only the real final arch/objective calls `_record_clear()`.

---

## 4. Ragebait Copy & Hint-Control Rules

The game is **ragebait, not a tutorial**. Keep players laughing and retrying — never lecturing them, spoiling the trick, or sounding mean.

| Rule | Do | Don't |
| --- | --- | --- |
| **Length** | **2–5 words** max, single line | Full sentences or multi-clause instructions |
| **Tone** | Playful, teasing, Indian everyday humor (English / light Hinglish) | Insulting, abusive, overly aggressive, or discouraging |
| **No prefix stacking** | Show one crisp line via `GameFX.roast(attempt, line)` or `_show_helper(line)` directly | Prepend `"Arre yaar! "` / `"Band baj gaya! "` onto a second sentence |
| **No solution spoilers** | Mock what happened (`"Free shower!"`, `"Brake check!"`, `"Road tax refunded!"`) | Explain the solution (`"Wait for both bursts, then jump from the yellow mark."`) |
| **Display duration** | **`2.2 s`** (clears on timeout or next respawn) | `4.5 s+` lingering banners blocking the view |
| **Mid-stage notices** | Ultra-short 1–3 word tags only where story/objective direction requires it (`"PF 5 FIRST!"`, `"Door 1 open!  ←"`, `"CARDBOARD?!  ←"`, `"Photo time!  →"`) | Coaching nudges (`"Jump to catch the red one!"`, `"JUMP FOR IT!"`) |
| **First encounter** | Hide all caution badges, takeoff plates, and solution signs | Advance warning markers or tutorial captions |
| **After a miss** | Reveal **only** that trap's local pixel marker (`retry_clues[key]`: yellow plate for jump, caution badge for timing) + minimal 1-word functional cues when survival requires them (`STOP`/`GO`/`FREEZE`) | Spoil the twist in advance on unrelated banners (e.g. keep `FLYOVER` until triggered) |

**Copy examples:**

| Situation | Too wordy / spoils trick | Too harsh | Just right (ragebait) |
| --- | --- | --- | --- |
| Pothole shifted | `"The hole moved. Its new edge is fixed now."` | `"Are you blind?"` | `"Moved it. Sike!"` |
| Water jet hit | `"Wait for both bursts or jump the first."` | `"Idiot, move faster"` | `"Free shower!"` |
| Fake goodbye auto | `"That goodbye was fake! Stay back until the second U-turn."` | `"Uninstall already"` | `"Fake bye! Gotcha!"` |
| Inverted signal | `"On this road, green means autos charge. Cross on red."` | `"Learn to read lights"` | `"Plot twist signal!"` |
| Sinking deck | `"This sleeper breaks sooner. Jump again as you land."` | `"Way too slow, loser"` | `"Crack! Too slow!"` |
| Fake celebration | `"Chase left and jump above y 527 to grab the camera."` | `"Haha fooled, dummy"` | `"SHAADI DONE?"` → `"CAMERA!  ←"` |

---

## 5. Stage Generation Blueprint (Copy-Paste)

Fill this out for each new stage **before** writing code. Mark status as `proposed` / `implemented` / `verified`.

```markdown
### Stage [GLOBAL_ID] · [SHORT TITLE] (Chapter [N], Local [01–10]) — [proposed]
- **Story beat (1 line for `STORY_LINES`):** "[Short playful line]"
- **Setting / floor sound:** [place, palette tint, `walk` / `metal` / `wood` / new `_a`+`_b`]
- **Target pacing:** [e.g. 20–25 s, 4–5 encounters]
- **Optional gold ticket:** `(x, y)` — [optional? verified reachable without death?]
- **Opening route (`x = start → end`, direction `→`/`←`):**
  1. `[key]` · Archetype [#] · Trigger `x = ...` · Fresh: [...] · Retry (1 change): [...] · Safe cue (mute): [...] · Marker: `plate`/`badge` at `(x, y)` · Ragebait (2–5 w): `"[line]"`
- **Courtyard / second area (if used):**
  - Name: `[SIGN]` · Pitch: `[px]` · Cells: `[key_1, key_2, ...]`
  1. `[key_1]` · Archetype [#] · Fresh: [...] · Retry: [...] · Ragebait: `"[line]"`
- **Non-lethal gag / fake finish (if any):**
  - Trigger: [...] · Why it awards nothing (no `_record_clear()`): [...] · How target stays recoverable: [...]
- **Checkpoints (idle-safe for 1 full cycle?):**
  - Spawn: `(x, y)` · CP1: `(x, y)` · CP2: `(x, y)`
- **Habit break check:** Previous stage taught `[habit]`. This stage breaks it by `[reversal]`. Next stage cannot be beaten by simply repeating this stage's answer.
```

---

## 6. Trap & Hurdle Specification Sheet (Per Instance)

Repeat for each independently remembered lethal obstacle (non-lethal gags omit `retry_clues` keys unless a separate fall is lethal).

| Field | Value |
| --- | --- |
| Stage, unique key (`"gate_0"`), script | |
| Archetype (#1–#10) & expected player move | |
| Trigger condition & commitment point | |
| Truthful visible cue (works with audio muted) | |
| Exact collision / fall attribution rule (capture `last_floor` before drift!) | |
| Escape on Attempt 1 | |
| Single retry change (`retry_clues.has(key)`) & lock moment | |
| Repeat-miss stability (Attempt 3+ matches Attempt 2?) | |
| Local marker type (`jump=true` plate vs `false` badge) & world `(x, y)` | |
| Ragebait line (2–5 words, non-offensive, no solution spoiler) | |
| Audio cue tied to state edge (not idle timer; respects `pause_open`) | |
| Reset on death vs preserved by checkpoint | |

---

## 7. GDScript Integration Pattern

Extend `res://scripts/main.gd` (or share a chapter controller like `railway.gd` / `wedding.gd`). Reuse `player`, `TouchControls`, `GameFX`, `retry_clues`, `_miss()`, `_begin_retry()`, and `_record_clear()`.

```gdscript
# Register each obstacle once in setup:
# rules[key] = [marker_pos, "Short quip!", is_jump_plate]

func _clock(key: String, start: bool, delta: float) -> float:
	if not timers.has(key):
		if not start:
			return -1.0
		timers[key] = 0.0
	timers[key] += delta
	return timers[key]

func _update_my_gate(index: int, gate: Node2D, delta: float) -> void:
	if pause_open or player.dying or player.entering or player.finished:
		return
	var key := "gate_%d" % index
	var alt := retry_clues.has(key)
	var delay := 0.85 if alt else 0.35
	var t := _clock(key, player.position.x >= gate.position.x - 240.0, delta)
	if t < 0.0:
		return
	# Drive motion, visual tell, sound edge, and hitbox from the SAME `t` and `delay`.
	var closed := t < delay
	if closed and gate_hits_player(gate):
		_miss(key, Vector2(gate.position.x - 95.0, ground_y), "Closed for lunch!", "auto", false)

func _retry() -> void:
	_begin_retry() # increments attempt, clears message, shows only earned retry_clues markers
	timers.clear()
	# Reset transient prop positions/colliders; keep retry_clues, checkpoint, and punch.collected
	player.respawn()
```

**Integration checklist:**
1. Freeze trap timers and collisions when `pause_open` is true.
2. Skip hit checks while `player.dying`, `player.entering`, or `player.finished`.
3. Capture `last_floor` / broken platform index while grounded or on descent so sideways drift never blames the wrong key.
4. Move any matching `retry_clues[key]` node whenever its platform or pit shifts.
5. Call `_record_clear()` **only** on the genuine exit.
6. Register the stage in `chapters.gd` (`BOOK`, `STORY_LINES`) without modifying existing IDs `1–30`.

---

## 8. Acceptance & Verification Gates

Test every new stage and trap across all four layers and **report each separately**:

- **Fresh run:** clearable on Attempt 1 with zero advance warning markers and no forced death.
- **Isolated trap memory:** pass A, fail B → only B shows a marker and changes behaviour; A and C stay fresh.
- **Repeat-miss stability:** fail B again → Attempt 3 matches Attempt 2 (no infinite escalation).
- **Ragebait check:** every failure line is 2–5 words, non-offensive, unstacked, displays `~2.2 s`, and reveals no step-by-step answer.
- **Checkpoint & rewards:** idle checkpoint survives one full cycle; death preserves earned checkpoint, story item, and `punch.collected`; no-ticket clear works.
- **Pause & reload:** pausing freezes clocks/audio/movement with no stuck touch input; reloading the stage clears `retry_clues` while keeping saved `best` and `tickets`.
- **Fake finish / gag safety:** decoy exits and fake celebrations never write to `user://street_records.cfg`.
- **Automated commands (desktop headless, Godot 4.8):**

```sh
GODOT="$HOME/Downloads/Godot.app/Contents/MacOS/Godot"
"$GODOT" --headless --fixed-fps 60 --script tests/run_all_levels.gd
"$GODOT" --headless --fixed-fps 60 --script tests/check_journey.gd
"$GODOT" --headless --fixed-fps 60 --script tests/check_audio.gd
# Add your chapter's trap + route suites (fresh, --rematch, and --gestures at 1386x640):
"$GODOT" --headless --resolution 1386x640 --fixed-fps 60 --script tests/play_<chapter>.gd -- --gestures
"$GODOT" --headless --resolution 1386x640 --fixed-fps 60 --script tests/play_<chapter>.gd -- --gestures --rematch
```

- **Rendered visual check:** capture `1386 × 640` frames confirming wide-screen sky coverage, crisp collision edges, joystick/pause clearance, and readable text.
- **Android APK & physical phone:** export a test build and check touch feel, latency, speaker/headphone balance, Back button, and save persistence separately.
