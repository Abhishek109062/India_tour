# Chapter 4 · Lunch Break

> [!NOTE]
> **Playable & desktop-verified (Stages 31–40, strictly escalating):** All ten stages now combine **unique unlock-the-gate mysteries** with a **strictly escalating roster of live tactile ragebait traps (`3 → 4 → 5 → 6 → 7 → 8 → 9 → 10 → 11 → 13`, 76 total live encounters)** and **strictly expanding room lengths (`4,720 px → 9,900 px`)**. Global IDs **31–40**; Stages `01–30` remain untouched.

## Implemented Escalating Stages (31–40)

Every stage is playable using only **Left, Right, and Jump** (plus an optional Pause → `SFX OFF` shortcut on 36) and solvable with audio muted. Every live trap (`trap_tile`, `staple_trap`, `fan_drop`, `press`, `chair`, `fake_ticket` + dropping cabinet, `sarcasm_brick`, `file_topple`, `decoy_cp`, `type_zap`, `poison_chai`) has its own independent `retry_clues` key, local marker, and rematch twist:

| Stage | Traps | Total length | Live trap lineup + signature new hazard | Core puzzle & annex twist | Fresh / Rematch (`gestures`) |
| --- | --- | --- | --- | --- | --- |
| **31 · Token Queue** | **3** | `4,720 px` | `tile1`, `staple`, sliding `shred_gap` | `+1` token mat (`SERVING: 3`) + `COUNTER 2` (`4 → 2` via `−1` mat) | `15.5 s` / `16.5 s` |
| **32 · Xerox Corner** | **4** | `4,980 px` | `staple`, `?` `sarcasm_brick`+press, `tile1`, `chair` (+ wheeled fleeing door) | Trailing B&W `COPY` clone (`A + B`) + `DUPLEX` mirror clone | `12.7 s` / `12.7 s` |
| **33 · Counter Four** | **5** | `5,180 px` | `staple`, `fan_drop`, **`fake_ticket`+cabinet**, `tile2`, `chair` | Headbutt `L-U-N-C-H` & `O-P-E-N` sign bridges | `16.2 s` / `16.3 s` |
| **34 · Server Down** | **6** | `5,380 px` | `staple_l` (behind spawn!), `tile1`, **`file_topple` (2014 stack)**, `fan`, `press`, `chair` | Behind-spawn `UPS` switch + timed `7.5 s` `START → LINK` relay | `20.3 s` / `20.6 s` |
| **35 · File Mountain** | **7** | `5,540 px` | `tile1`, **`decoy_cp` (`SAVED!` bell)**, `staple`, `fan`, `topple`, `press`, `chair` | File-weight scale + red `DROP −1` bin (`2` / `1`) | `19.6 s` / `20.4 s` |
| **36 · Silence Please** | **8** | `5,680 px` | `staple`, `tile1`, **`type_zap`**, `fake_tkt`, `tile2`, `fan`, `press`, `chair` | Live `dB` meter + Pause-Mute bypass + squeaky tiles | `29.8 s` / `30.1 s` |
| **37 · Chai Window** | **9** | `5,860 px` | `staple`, **`poison_chai` spill**, `tile1`, `fan`, `fake_tkt`, `type_zap`, `tile2`, `press`, `chair` | Kettle steam posters + 3 bells + `← REVERSE` canteen | `24.8 s` / `25.2 s` |
| **38 · Stairwell B** | **10** | `6,060 px` | `staple`, `tile1`, `?` brick+press, `fan`, `topple`, `chair`, upper `staple2` / `type` / `press2` / `decoy_cp` | `1:59 PM` clock rewind (`10.5 s`) + moonwalk lift (`y=350`) | `23.9 s` / `24.1 s` |
| **39 · Boss's Cabin** | **11** | `6,280 px` | `staple`, `tile1`, `chai`, `fan`, `fake_tkt`, `press`, `topple`, `type`, `staple2`, `press2`, `chair` | Wall-folder order (`BLUE → RED → GREEN`) + `👁` Shy Door | `30.4 s` / `40.1 s` |
| **40 · 1:59 PM** | **13** | `9,900 px` | `staple`, `fan`, `fake_tkt`, `tile1`, `topple`, `press`, `fan2`, `type`, `staple2`, `tile2`, `press2`, `chair`, `chai` | Token → `O-P-E-N` → `clock_40` (`11.5 s`) → `duplex_40` → `shy_40` → fake `APPROVED!` stamp chase → balcony slam `PASSED!` | `43.1 s` / `52.9 s` |

---

## Lobbies

Added in cycle 3. A lobby stands in front of each annex, with a checkpoint at its far end, so the total lengths and route times above are 900–2,150 px and roughly 3–8 s short. See [visiting traps](GAME_SYSTEM.md#visiting-traps) for how they share this chapter’s retry memory.

| Stage | In the lobby | After a miss |
| --- | --- | --- |
| 31 | Paper planes dive at your shadow | They aim ahead of you |
| 32 | `FORM REJECTED!` runs you back to where you came from, once | No harm, no memory |
| 33 | A water jar rolls down the corridor | It stops, then charges |
| 34, 36 | An intern repeats your last moves. Stand on the mark, walk to the gate, and wait for the intern to stand there too | No harm, no memory |
| 35 | A file bundle falls, pending since 1998 | A second one covers the wait |
| 37 | Paper planes, then the jar | Each changes by itself |
| 38 | `FORM REJECTED!`, then falling files | The files change |
| 39 | The intern, then paper planes | The planes change |
| 40 | Falling files, then the jar | Each changes by itself |

## Story and identity

- **Chapter number & global stage IDs:** Chapter 4 · **`31–40`** (`res://scenes/office_31.tscn` through `office_40.tscn`, shared controller `scripts/office.gd` — proposed).
- **Errand:** The morning after the cousin’s wedding (*Joota Chupai*), Didi’s marriage/leave form needs **one last rubber stamp** at the local Bhawan Office before the **2:00 PM lunch shutter** drops. Just like the "ten minutes" in Chapter 1, the clock is story urgency only—**there is no gameplay timer**.
- **Skippable opening (3 beats, `BOOK[3].intro`):**
  1. `DIDI` — *"Arre chhotu! One stamp before 2 PM lunch!"* (`station_chime`)
  2. `YOU` — *"One stamp? Easy. Back in five!"* (`tap`)
  3. `CLERK` — *"Form filled? Go to Counter 4. Maybe."* (`stamp` — proposed)
- **Last scene (Stage 40):** After escaping the fake `APPROVED!` celebration and grabbing the runaway wooden stamp, the boy returns to the real pink form on the Registry desk and performs one **untimed jump-slam** to stamp **`PASSED!`**. The end card shows the stamped pink slip alongside the chapter ticket count. Jump replays Stage 31 directly.
- **Setting & palette (distinct from Ch 1–3):** Bright daytime **mint-sage & cream plaster walls**, **teakwood counters**, **brass grilles**, **mustard-ochre string-tied files**, **terrazzo tiled floors**, **vermilion ink pads**, **spinning steel ceiling fans**.
  - Contrast check: Ch 1 = warm apricot sunset, Ch 2 = blue-hour indigo railway, Ch 3 = plum/gold wedding night, **Ch 4 = crisp daytime mint/cream/brass office**.
- **Recurring visual joke:** Counters flip glowing **`OPEN` → `LUNCH`** plaques the moment you expect service; steel ceiling fans gently push loose paper; a tiny red-ink stamp keeps migrating one desk further away.
- **Distinctive interaction:** **Office redirects & paper physics** — counters slam `LUNCH` and redirect vertically over desk tops, ceiling-fan **wind gusts** nudge jump arcs smoothly (with visible floating dust/paper ribbons), **swivel chairs** roll & recoil underfoot, **ink-pad springs** launch vertically, and **token boards** swap `ODD`/`EVEN` platforms on jump.
- **Trap research & inspiration:**
  - *Original everyday premise:* classic Indian sarkari/bank counter run — *"Counter 4 pe jao"*, *"Server down"*, *"Lunch break"*, *"Front and back Xerox"*, *"File missing since 2014"*.
  - *Mechanical contrast:* combines Chapter 1’s honest signals + Chapter 2’s directional flips + Chapter 3’s opening/courtyard pacing, adding **wind push**, **desk-top detouring**, **copy/stamp slams**, and **recoil swivel chairs**.
  - *Ragebait copy rules:* every lethal failure uses a **2–5 word**, playful, non-offensive English/Hinglish quip shown for **`2.2 s`** with **no prefix stacking** and **no solution spoilers** ([ragebait guide](LEVEL_TEMPLATE.md#4-ragebait-copy--hint-control-rules)).

---

## Ten stages (PROPOSED)

Targets follow [LEVEL_TEMPLATE.md pacing](LEVEL_TEMPLATE.md#1-movement--reachability-budget) (`31–33`: 15–20 s / 3–4 encounters; `34–36`: 20–25 s / 4–5; `37–39`: 25–35 s / 5–7; `40`: 35–45 s / 7–9). All stages remain clearable on Attempt 1 without audio and without collecting the optional gold ticket.

| Local | Global ID & Name | Story beat (`STORY_LINES`) & expected action | Surprise & safe response (Attempt 1) | One change after a miss (`retry_clues`) | Checkpoint & optional ticket |
| --- | --- | --- | --- | --- | --- |
| 01 | **31 · Token Queue** | *"Token 47! Only 46 ahead... right?"* — Walk to Counter 1 past stanchion ropes and a bench. | Rope barrier stalls until approached, swivel bench shifts on first jump, Counter 1 flips `LUNCH` (climb its desk top!). | Rope does a brief false lift; bench shifts farther with synced takeoff plate; Counter 1 shutter drops faster. | Spawn CP + mid-desk CP · Ticket above Counter 1 |
| 02 | **32 · Xerox Corner** | *"Two photocopies. Front and back."* — Cross the copy desk and collect your sheets. | Copier lamp flashes on approach (`xerox_0`); paper cart backs out once (`cart_0`); laminate floor slips (`laminate`); top output tray drops (`jam`). | Copier fires **2nd flash**; cart delays return; tray drops sooner (`0.72 → 0.37 s`). | Spawn CP + post-copier CP · Ticket above laminate jump |
| 03 | **33 · Counter Four** | *"Counter 1 sent you to Counter 4."* — Pass two brass grilles and bounce over the desk. | Grilles alternate with an amber coffee-cup twitch (never false green); red ink pad launches high under a hanging fan; fake `COUNTER 4` redirects left to `4B`. | Each grille offsets phase independently; ink pad bounces higher toward the blade. | Spawn CP + mid-grille CP · Ticket on upper mezzanine |
| 04 | **34 · Server Down** | *"Server down. Try again after chai."* — Run the lobby queue under ceiling fans. | Green `SERVER: OK` monitor flickers `DOWN!`, dropping queue tiles; ceiling-fan gust pushes left mid-jump; painted cable decoy hides a real box; swivel chair recoils; printer shoots sheets. | Fan gusts start slightly earlier; chair holds recoil longer; printer fires a **2nd sheet volley**. | Spawn CP + post-fan CP · Ticket above printer tray |
| 05 | **35 · File Mountain** | *"Find your file from 2014."* — Climb string-tied archive stacks and pass the stamp press. | Stacks shift horizontally & top stack sinks; red-tape barrier only lifts when you pause; stamp press drops on its ink ring; peon’s tea cart fakes leaving; `ARCHIVE` requires grabbing the blue tag left upstairs. | Top stack drops sooner; press **double-slams**; tea cart delays its U-turn. Tag stays kept on retry! | Spawn CP + tag balcony CP · Ticket above archive gap |
| 06 | **36 · Silence Please** | *"Babu ji is napping. Walk softly!"* — Sneak past the napping clerk, cross the typewriter desk. | `QUIET`/`ALERT` freeze check (only voluntary motion wakes the clerk); gust lifts you across the gap (release stick mid-gust); typewriter carriage bounces horizontally; fake `FAST TRACK` warps harmlessly to upper balcony. | Shorter opening beat + fake snore pause; gust reverses direction briefly on retry. | Spawn CP + post-nap CP · Ticket above typewriter |
| 07 | **37 · Chai Window** | *"Everyone's at the chai stall. Even your form."* — Opening + **Canteen Courtyard** (6 encounters). | Kettle steam plumes; wet-mopped floor flips `DRY`; swinging tiffin carrier pendulum; jump-swapped `ODD`/`EVEN` desks; peon’s scooter fakes leaving outside; dropping awning shelf. | Steam **2nd plume**; tiffin stays low longer; scooter delays U-turn; `ODD`/`EVEN` takeoff shifts. | Spawn CP + court entry + `c + 430` seams · Ticket on high canteen shelf |
| 08 | **38 · Stairwell B** | *"Lift out of order. Take the stairs."* — Opening + **Lift Shaft Courtyard** (6 encounters). | Service lift fakes `ARRIVED!` at `FLOOR 1½`; `←` redirect banner flips Left/Right until green `CABIN` sign; cracked plaster decoy + real falling tile; shifting noticeboard ramp; **Audit Shadow** copies your path late; swinging brass bell. | Lift stops shorter at `1½`; flip trigger pulls earlier; Audit Shadow speeds up after initial lag. | Spawn CP + court entry + `c + 430` seams · Ticket above noticeboard |
| 09 | **39 · Boss's Cabin** | *"1:58 PM! One signature left."* — Opening + **Waiting Room Courtyard** under flickering fluorescent tube (7 encounters). | Flickering tube (always silhouettes floor & edges cleanly); `INTERCOM` freeze check with **passive floor drift**; double-slam press; leather boss chair lunges; sinking visitor sofa; decoy carbon-copy slip shuffle (**no death**); fleeing peon chase (jump to grab). | Drift reverses on retry; boss chair holds brake longer before lunge; sofa drops faster. | Spawn CP + court entry + `c + 430` seams · Ticket above sofa |
| 10 | **40 · 1:59 PM** | *"1:59 PM! Stamp it before the shutter drops!"* — Opening + **Registry Hall Courtyard** + **Untimed Stamp Pose** (9 encounters). | Rope fake lift → lunch-rush clerk stampede → shifting desk → fake `COME TOMORROW` shutter opens upper vent return (`←`). Courtyard: `stamp_pair`, `fan_bridge`, `token_flip`, `boss_lunge`, `shutter_sprint`, wide wet-ink `form_mat`. Fake `APPROVED!` confetti + **runaway wooden stamp** (`←`, jump to catch). Real pink form untimed jump-slam → **`PASSED!`**. | Rope false lift; stampede delays departure; double-slam; tighter fan bridge sink; wider ink mat. | Spawn CP + vent CP + court entry + `c + 430` seams · Ticket on upper vent |

---

## Deception review & adjacent-stage differentiation

| Stage | Habit taught by previous room | How this stage breaks it | Truthful visible cue (works muted) | Escape on Attempt 1 |
| --- | --- | --- | --- | --- |
| 31 | Ch 3 ended with an untimed photo jump | Standing at an `OPEN` counter closes it (`LUNCH`) | Counter brass plaque + shutter lip starts sliding down | Hop onto the counter top or clear the bench early |
| 32 | Hop over obstacles immediately (31) | Jumping right as you reach the copier meets the flash | Bright green scanner bar sweeps before exposure | Pause behind the feed edge, then cross between flashes |
| 33 | Wait out a single flash/cycle (32) | Amber coffee-cup twitch fakes a grille opening | Only **green lamp + full clearance** is safe | Wait for full lift; climb over `COUNTER 4` back to `4B` |
| 34 | Trust green lamps (33) | `SERVER: OK` green screen flickers `DOWN!` & fan pushes jumps | Floor cracks glow red; paper ribbons tilt in wind direction | Stay outside red tiles; compensate jump for wind |
| 35 | Keep moving straight across (34) | Red-tape lifts only when paused; tea cart reverses | Tape slackens when grounded still; cart wheels turn back | Pause 0.4 s before tape; wait out cart U-turn |
| 36 | Climb/jump quickly past hazards (35) | Jumping wakes the napping clerk on `ALERT` | Desk bell + overhead `QUIET` / `ALERT` icon + shrinking bar | Stand completely still on `ALERT`; step off during `QUIET` |
| 37 | Standing still keeps you safe (36) | Swapping `ODD`/`EVEN` desks & wet-mopped slide | Lit desk badges show active set; puddle reflects highlights | Jump deliberately to flip desks; follow scooter’s real departure |
| 38 | Trust directional signs & `ARRIVED!` (37) | Lift stops short at `1½`; corridor swaps Left/Right; shadow trails you | Floor numeral (`1½` vs `2`), green `CABIN` lamp, trailing silhouette | Ride past `1½`; mirror inputs until green sign; keep moving |
| 39 | Run away when caught in spotlight (38) | `INTERCOM` slides you passively — steering breaks freeze | Intercom red ring + chair wheel rumble | Let go of stick during red ring; jump peon on return |
| 40 | Grabbing the last arch ends the stage (39) | `APPROVED!` confetti is fake; stamp runs left & requires jump-slam | `NO STAMP?!` banner flips; pink form mat glows cyan on canopy | Chase left + jump to grab stamp; jump on real form (`x ≈ 540`) |

**Fairness & softlock gates:**
- **Runaway stamp (`40`) & peon (`39`):** stop at `court_exit - 450` (never leave the level); missing a jump costs zero attempts and both wait until grabbed.
- **Fake finishes (`33`, `36`, `40`):** never call `_record_clear()`, never touch `user://street_records.cfg`, never remove collected gold tickets.
- **Idle checkpoints:** every checkpoint stands outside active triggers, beams, gusts, and sinking tiles for at least one full hazard cycle.
- **Audio muted:** every fan gust draws floating paper ribbons; every slam draws an expanding ink ring; every `ALERT`/intercom beat shows clear colour + symbol change.

---

## Representative trap specifications

These four anchor the new Chapter 4 mechanics (`LEVEL_TEMPLATE.md` format); the remaining instances follow the same pattern during implementation.

### `counter_1` · Stage 31 (Archetype 3 — False Lift / Redirect)
| Field | Value |
| --- | --- |
| Owning script & key | `scripts/office.gd`, `"counter_1"` |
| First approach & assumption | Player expects to walk straight under the `OPEN` glass grille. |
| Commitment, visible cue & hit condition | Passing `x > 1120` slides the brass shutter down with a visible `LUNCH` flip (`y < counter_bottom` hits body). |
| Safe Attempt 1 escape | Jump onto the flat wooden counter ledge (`84 px` step) or duck beneath before `0.45 s`. |
| Retry change (`retry_clues.has("counter_1")`) | Shutter slams `0.22 s` faster and locks — desk-top route remains identical. |
| Local marker & ragebait line | Caution badge at `(1060, 584)` · **`"Lunch break, boss!"`** (`2.2 s`) |
| Sound & reset | `shutter_clank` on flip edge (respects `pause_open`); resets open on death. |

### `gust_0` · Stage 34 (Archetype 7 — Ceiling-Fan Gust)
| Field | Value |
| --- | --- |
| Owning script & key | `scripts/office.gd`, `"gust_0"` |
| First approach & assumption | Player jumps normally across a `185 px` gap between queue desks. |
| Commitment, visible cue & hit condition | Overhead fan spins with floating white paper slips blowing left (`-105 px/s` airborne drag inside zone). Grounded fall below `fall_y` counts. |
| Safe Attempt 1 escape | Walk to the desk edge and leap early/late while sheets momentarily lull (`0.9 s` calm). |
| Retry change | Calm window shifts later by `0.55 s` and locks; never increases gap width. |
| Local marker & ragebait line | Jump plate at takeoff edge · **`"AC on full!"`** (`2.2 s`) |
| Sound & reset | Soft `fan_gust` edge on lull/blow change; resets clock on death. |

### `intercom` · Stage 39 (Archetype 6 — Freeze + Passive Drift)
| Field | Value |
| --- | --- |
| Owning script & key | `scripts/office.gd`, `"intercom"` |
| First approach & assumption | Player keeps holding right during the flickering `WAIT` intercom buzz. |
| Commitment, visible cue & hit condition | `2.4 s` cycle: `QUIET` → amber → red `HOLD`. Desk glides passively (`±92 px`). Only **voluntary** `abs(velocity.x) > 10` or airborne loses. |
| Safe Attempt 1 escape | Release joystick/keys until `QUIET` returns; drift never kills you. |
| Retry change | Drift reverses direction (`-102 px`) and red hold extends slightly (`1.85 → 2.35 s`). |
| Local marker & ragebait line | Caution badge before desk · **`"Please hold!"`** (`2.2 s`) |
| Sound & reset | `bell_desk` on transition; resets desk home position on death. |

### `boss_lunge` · Stage 40 (Archetype 2 — Recoil Swivel Chair)
| Field | Value |
| --- | --- |
| Owning script & key | `scripts/office.gd`, `"boss_lunge"` |
| First approach & assumption | Chair rolls left toward the player; player jumps early over where it should be. |
| Commitment, visible cue & hit condition | Chair brakes with squeal + red caster highlight, holds, then lunges left across the landing lane. |
| Safe Attempt 1 escape | Pause behind the lane line until caster highlight clears, then leap over the parked chair. |
| Retry change | Brake triggers farther away and holds `0.76 s` instead of `0.18 s`, then locks. |
| Local marker & ragebait line | Caution badge before lane · **`"Chair said nope!"`** (`2.2 s`) |
| Sound & reset | `skid` on brake edge; resets position/state on death. |

### Sample ragebait lines bank (all 2–5 words, non-offensive, no spoilers)
- Rope/shutter: `"Lunch break, boss!"`, `"Come tomorrow!"`, `"Counter closed!"`
- Xerox/printer: `"Front side only!"`, `"Paper jam! Oops!"`, `"Low toner, sike!"`
- Ink/stamps: `"Signature missing!"`, `"Stamp denied!"`, `"Blue pen only!"`
- Chairs/carts/scooter: `"Chai break!"`, `"Reverse gear!"`, `"No token, no entry!"`
- Server/files/audit: `"Server down!"`, `"File from 2014?"`, `"Please hold!"`, `"Audit caught you!"`
- Fan/wet floor: `"AC on full!"`, `"Freshly mopped!"`, `"Windy desk!"`
- Fake finish: `"APPROVED?"` → `"NO STAMP?!  ←"` → `"PASSED!  →"`

---

## Verification (escalating traps 3 → 13 across 31–40)

Implemented across `scenes/office_31.tscn`–`office_40.tscn`, `scripts/office.gd`, `scripts/office_art.gd`, `scripts/office_trap.gd`, and `assets/environments/office/office_sky.png` (reusing the existing 39-WAV audio bank; dedicated `stamp`/`bell_desk`/`printer`/`fan_gust` WAVs remain optional future polish).

- **Desktop headless (Godot 4.8):** `tests/check_office.gd` passed (0 failures: strict `3, 4, 5, 6, 7, 8, 9, 10, 11, 13` trap ramp, strict `4,720 → 9,900 px` length ramp, concise 1–5 word quips across every rule, every puzzle & live trap mechanic, fake `APPROVED!` zero-record safety, closed-gate guard, ticket retention, pause freeze).
- **Automated routes (60 fps, `40 → 31` replay, all four suites exit 0):**
  - Fresh: `9/10` tickets (`34` bot skips ticket) · `--gestures` (`1386×640`): **`10/10` tickets** (`31`: `15.5 s` … `40`: `43.1 s`)
  - `--rematch` & `--gestures --rematch` (`1386×640`): `9/10` tickets (bot skips Stage 38 ticket after `−1 MIN` swaps right; `31`: `16.5 s` … `40`: `52.9 s`)
- **Cross-chapter regressions:** 759 `PASS` assertions (exit 0) across `run_all_levels.gd`, `check_retries.gd`, `check_street_tricks.gd`, `check_railway_traps.gd`, `check_wedding.gd`, `check_journey.gd`, and `check_audio.gd`; `tests/play_wedding.gd` cleared 21–30 (10/10 tickets) and entered Chapter 4 Stage 31.
- **Rendered desktop checks (`1386×640`):** visually inspected Stages 31–32 (`hq_31_32/01..08.png`) and escalating Stages 34–40 (`office_v3_ramp/01..07.png`: `file_topple`, `decoy_cp`, `type_zap`, `poison_chai`, upper `ELEVATOR B`, `CABIN`, `REGISTRY`); fixed `wt_sign` clearance and `clk_sign`/`c40_sign` `z_index` layering afterward.
- **Android APK & physical phone:** not yet exported or tested on hardware (APK `0.1.1` still contains Stages `01–20`).

*(Historical note: v1 trap specifications and timings earlier in this file document the initial prototype before the unique-puzzle rebuild above.)*

## Delivery notes (reference)

- **Navigation:** register `BOOK[3]` in [chapters.gd](scripts/chapters.gd) (`title: "Lunch Break"`, `short: "OFFICE"`, `first: 31`, `scene: "res://scenes/office_%02d.tscn"`, `night: false`, `floor_sound: "tile"` — or reuse `metal`/`walk` until new WAVs are ready). Add 10 `STORY_LINES` (`31–40`), update Stage 30’s end card handoff (`30 → Chapter 4 intro → 31`), and let Stage 40 replay `31`.
- **Art & sound (original pixel art + offline mono WAVs):**
  - New backdrop: `assets/environments/office/office_sky.png` (courtyard windows, water towers, potted palms outside mint-cream Bhawan walls).
  - Shared scripts: `scripts/office.gd` (extends `main.gd`), `scripts/office_art.gd` (counters, grilles, clerks, desks, trophy wall, stamped slip end card), `scripts/office_trap.gd` (xerox, stamp press, swivel chair, fans, paper gusts, file stacks, tiffin, sofa).
  - Proposed 4 new WAVs in `assets/sounds/` (added to `GameFX.SFX` and `REQUIRED_SFX`): `stamp.wav`, `bell_desk.wav`, `printer.wav`, `fan_gust.wav` (+ optional `tile_a.wav` / `tile_b.wav` terrazzo footsteps). Reuse existing clips (`skid`, `shutter_clank`, `boing`, `tap`, `ticket`, `checkpoint`, `victory`, `retry`, `roll`, `swing`).
- **Tests to add:** `tests/check_office.gd` (isolated trap memory, wind push, non-lethal gags, fake finish safety, pause, ticket retention) and `tests/play_office.gd` (fresh, `--rematch`, `--gestures`, `40 → 31` replay). Extend `tests/check_journey.gd` for `BOOK[3]` and `30 → 31` handoff.
- **Rollout plan:** build & verify **Stage 31 vertical slice** first (plus `office_art.gd` + `chapters.gd` hook), inspect at `1386 × 640`, then build Stages `32–40` cleanly.
