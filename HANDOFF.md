# India: Hard Mode — project handoff

Updated 29 December 2026 · Godot 4.8 · GDScript · Android first

**Eight playable stories, 80 stages, 80 optional tickets in source.** Each story has ten stages. [Joota Chupai](WEDDING.md) follows Last Local, [Lunch Break](OFFICE.md) follows Joota Chupai, [Kati Patang](PATANG.md) follows Lunch Break, [Baarish](BAARISH.md) follows Kati Patang, [Mela](MELA.md) follows Baarish, and [Lights, Camera, Panga](FILMY.md) follows Mela. Chapters from 41 on are built with the [stage kit](STAGE_KIT.md). See the [roadmap](ROADMAP.md) for research, plans and progress.

[Signed Android release APK · 0.1.1](builds/india-hard-mode-0.1.1-release.apk) · [Street guide](STREET_STORY.md) · [Railway guide and screenshots](RAILWAY.md) · [Original visual reference](assets/references/gameplay-concept.png)

## Read this before changing a chapter

The game is about a familiar errand going wrong in a way the player thinks they can predict. **Let players discover the trap, remember what caught them, then surprise them once more.** Give them a reliable way to win. The same principle applies to every setting.

| If you are… | Start with |
| --- | --- |
| Taking over the project | [Agent instructions](AGENTS.md) and the current status below |
| Designing traps, writing gameplay or checking a retry | [Shared game design and systems](GAME_SYSTEM.md), especially [trap memory](GAME_SYSTEM.md#trap-memory) |
| Planning a new story | [Ten-stage chapter template](CHAPTER_TEMPLATE.md) and the [difficulty progression](GAME_SYSTEM.md#build-difficulty-across-ten-stages) |
| Building a new stage, hurdle, trap or ragebait line | [Level & trap generation template](LEVEL_TEMPLATE.md) (physics budget, 10 archetypes, ragebait copy rules, blueprint and GDScript pattern) |
| Comparing intended behaviour with the current build | [Implementation status](GAME_SYSTEM.md#implementation-status) and [verification commands](#verification-and-build) |

The shared guide defines the design for all stories. This handoff tracks the current build. The chapter guides describe individual routes. Use the [asset prompts](FORGEGUI_PROMPTS.md) for art references.

## Start here

**Current source** uses a joystick and includes the wedding. [Wedding captures](WEDDING.md#verification) show the current controls. **Signed APK 0.1.1** and earlier street and railway captures still use screen-half controls and cover the first 20 stages. No new APK was exported. Mobile testing of the joystick and Chapter 3 is pending.

- Open `project.godot` and run the project for [the title screen](builds/gestures/title.png). The entry is `scenes/front.tscn`. Running `scenes/main.tscn` directly still opens Home Lane. Landscape expands from a 1280 × 720 reference canvas. Wider phones see more of each level. The renderer is Compatibility.
- **Play** opens [Didi’s call at the chai stall](builds/gestures/intro.png). The dialogue advances automatically. Next moves ahead one beat and Skip starts the stage. **Continue** finds the earliest uncleared stop across all stories. **Play Again** appears once all of them are cleared. Banked scores survive replay.
- **Chapters** opens [The Forgotten Ticket](builds/gestures/route.png), [Last Local](builds/journey/rail.png) or [Joota Chupai](builds/wedding/redesign/map.png). Switch stories with the arrows. Select any stop to see the story, best attempt count and banked ticket. Press Play or Replay to enter. [Example with sample progress](builds/journey/progress.png)
- **Drag the lower-left joystick to move.** A short drag walks, a full drag runs and releasing stops steering. **Swipe up to jump** with either thumb. Lower your thumb between jumps. A swipe outside the joystick can jump in place.
- On desktop, use A/D or the arrows, Space and Escape. You can also drag the joystick with a mouse and swipe upward. Gesture instructions appear in the intro and on pause. [Bazaar at 1386 × 640](builds/gestures/bazaar.png) · [Blackout](builds/gestures/stage-09.png) · [Parcel Lift](builds/gestures/stage-13.png)
- **Pause → Chapters** keeps the current run alive while browsing. Return with Back and Resume, or select the active stop and press Resume. Starting another stage or returning to the title ends that run. [Pause and sound controls](builds/gestures/pause.png) include mute and 10% volume steps. [Sound preview](builds/sound-preview/India-Hard-Mode-SFX.mp3)
- **Pause → Test Stages** opens the [developer grid](builds/journey/tests.png) in debug builds with `show_test_menu` enabled. Pick a stage to start fresh and bypass the intro. Release builds show Restart Stage in that spot.
- Swipe up or press Space after the Stage 10 end card to open [the Last Local intro](builds/journey/intro-rail.png) and Stage 11. After Stage 20, the same gesture opens [the wedding intro](builds/wedding/intro.png). After the Stage 30 photo it opens Lunch Break, and after the Stage 40 stamp it opens Kati Patang.

**Workspace caution.** At this handoff, several playable scenes, scripts, assets and tests are untracked, including Stages 07–30. A fresh checkout alone will be incomplete. Check `git status --short` before moving the project and preserve the working files. The APK and local `export_presets.cfg` are ignored by Git. Keep signing credentials private.

## What we built

| Story | Goal | How the challenge develops |
| --- | --- | --- |
| [01–10 · The Forgotten Ticket](STREET_STORY.md) | Get Didi's forgotten train ticket to Central Station. | Start with one hidden pothole. Add reversing autos, a folding road, a gap that predicts a landing, shutters, a mirror shortcut and misleading signals. Street 09 is a blackout with a single overhead light. Street 10 combines the tricks at the station. |
| [11–20 · Last Local](RAILWAY.md) | Catch the last train home after Didi leaves. | Climb runaway and alternating steps, ride a lift with a fake stop, dodge swinging luggage and double back after a platform change. A pursuing shadow leads into four harder stages. |
| [21–30 · Joota Chupai](WEDDING.md) | Find the groom’s shoes at a cousin’s wedding before the family photo. | Chase a rolling arch, climb photographs, ride the baraat, cross the buffet, raid the gift tower, freeze with the band, swing across rooftops, escape a valet, hide from a searchlight and expose a cardboard groom. |
| [31–40 · Lunch Break](OFFICE.md) | Get Didi’s wedding/leave form stamped before the 2 PM lunch shutter drops. | Ten unique unlock-the-gate mysteries: Token `+1`/`−1` quotas, Xerox/Duplex clone switches, `L-U-N-C-H` sign bridges, behind-spawn `UPS` & timed relay, file-weight balance bin, `dB` meter (+ Pause-Mute bypass), steam-revealed bells (forward & reverse), `1:59 PM` clock + moonwalk lift, wall-folder order + Shy Door, and the grand synthesis with runaway stamp → `PASSED!`. |

**All three chapters share 39 offline effects** edited from ElevenLabs Sound Effects v3 recordings. The wedding has its own camera click and dhol strike. Sandals change to metal on railway decks and wood on sleepers. Jumping makes a brief rising swish. A moving pit scrapes, then the surface breaks with a crack and falling grit. [Compare the previous and current sounds](builds/sound-preview/Jump-and-Pothole-Before-After.mp3) at the four-second mark. [Listen to the 13-second mix](builds/sound-preview/India-Hard-Mode-SFX.mp3) or [download all 39 WAVs](builds/sound-preview/India-Hard-Mode-ElevenLabs-SFX.zip). See [sound effects](GAME_SYSTEM.md#sound-effects) before adding hazards. All sounds play offline.

The trap screenshots below illustrate earlier builds with the old HUD. Use the captures above for current navigation.

**Chapter 3 has ten new reversals across the original stages and courtyards.** See [the stage-by-stage counterplay](WEDDING.md#ten-reversals) and [59 independent failure keys](WEDDING.md#trap-memory). Fresh all-ticket routes average 25.2 seconds. The changed carriage and queue routes take 20.5 and 25.9 seconds. Check those on a phone before tightening either window. The shoe theft and camera getaway are recoverable story beats. The fake celebration must never record a clear.

**For the next change**, follow [fair deception](GAME_SYSTEM.md#designing-fair-deception) and the [chapter template](CHAPTER_TEMPLATE.md#deception-review). Check which tactic players actually repeat. Tune the commitment point, motion and counterplay before adding distance. Compare the [photo double](builds/wedding/tricks/echo.png), [brake lights](builds/wedding/tricks/brakes.png) and [photographer](builds/wedding/tricks/camera.png). Older captures show earlier revisions.

**Chapter 1 is the reference for trap memory.** The [garage on a fresh run](builds/trap-memory/street-3-first.png) and [after missing the second pit](builds/trap-memory/street-3-retry.png) show the intended difference. Only the missed pit earns a marker. The trigger and changed behaviour belong to that obstacle. See [the stage-by-stage examples](STREET_STORY.md#how-the-surprises-build).

**Chapter 2 now remembers individual misses across Stages 11–20.** Compare [Stage 19 before a miss](builds/rail-memory/signal-first.png), [its first retry](builds/rail-memory/signal-retry.png) and [the returning sweep](builds/rail-memory/signal-return.png). The other posts keep their original patterns. See [the railway table](RAILWAY.md#what-changes-after-a-miss) for the ten stages, keys and recovery routes.

## Replay systems shared by every stage

| System | Where | What it does |
| --- | --- | --- |
| Medals | `chapters.gd` (`MEDALS`, `PAR`), `extras.gd` | Ticket, chai, first try and fast. `PAR` is the bot's clean time × 1.35 + 1.5 s. |
| Street life | `extras.gd`, `local.gd` | A heckler at the start, a chai stop (stand still for 1.1 s), pigeons, and a garlanded photo where you last fell. |
| Ulta mode | `ulta.gd`, the map toggle | Replays a finished chapter with every trap in its second form. Its records are separate. |
| Cast | `cast.gd`, wardrobe page | Twelve characters unlocked by tickets, or by finishing a chapter in Ulta. Art only; everyone handles the same. |
| Music | `game_music.gd`, `tools/audio/compose.py` | One original loop per chapter on its own bus, with a toggle at home and on pause. |

| Aaj Ka Chakkar | `daily.gd`, `cups.gd`, `_build_daily()` in `kit.gd` | One course per calendar day: ten handmade chunks, three cups of chai as lives, one refill for standing still. The first run counts; later ones are practice. Scores, best and streak live in `user://chakkar.cfg`. Stage records are never touched. |
| Visiting traps | `guests.gd`, `guest_rigs.gd` | One or two extra traps in 38 of the first 40 stages, on new ground or in quiet corners. The daily run borrows them for three of its ten chunks. |

Generated art comes from `tools/art/*.py`, so it can be rebuilt or extended.

## Decisions to preserve

- Keep an original Indian setting, expressive pixel art, English or Hinglish reactions and responsive two-thumb controls. Build difficulty through expectation, timing and route changes.
- Track failures by trap key within the current stage. Show one local clue per missed trap, change its behaviour once and keep it learnable. Leave untouched traps unmarked.
- Keep earned tickets and checkpoint progress through ordinary retries. A clear banks the optional gold ticket and best attempt count. Didi’s red ticket is a separate story item. [State lifetime](GAME_SYSTEM.md#state-lifetime) explains what gets saved.

## What to do next

1. **Playtest on Android when the next build is requested.** Check intro skip, Android Back, running and jumping together with gesture navigation and three-button navigation, HUD and menu fit on wide screens, frame pacing on a budget phone, and whether retries feel quick. Focus on visibility in Street 09, the reversed trolley in 18, the double scan in 19 and the moving door in 20. Listen on a phone speaker and headphones for jump latency and the relative levels of horn, whistle and footsteps. Check that records, mute and volume survive a full app restart.
2. **Tune the railway with first-time players.** Watch whether they can read the first bag swing without a strip, recover from the trolley recoil, and recognise the returning scan. Verify the last jump on touch with the train already in motion. Keep a clean first clear possible.
3. **Tune the wedding with first-time players.** Watch whether players notice the echo, wait out the carriage reversal, leave the joystick alone on the sliding floor, and jump to recover the shoe and camera. Check ribbon timing and upper-route clues on a phone.
4. **Chapter 4 (*Lunch Break*, Stages 31–40) is implemented and desktop-verified in [OFFICE.md](OFFICE.md).** IDs 01–40 stay stable. Playtest Chapter 4 and include it with Chapter 3 in the next Android export.
5. **Test the signed release on hardware.** The combined ARM APK is 57.4 MB (54.8 MiB), above the early 50 MB target. Android App Bundle packaging, publishing, iOS export and device testing remain open.

## Where to work

| Area | Files |
| --- | --- |
| Title, chapter map, intro, pause and test grid | `scenes/front.tscn`, `scripts/front.gd`, `scripts/journey_art.gd` and `scripts/title_art.gd` |
| Stage setup, pause, records and retries | `scripts/main.gd`, especially `_start_street`, `_open_browser` and `_record_clear` |
| Sound | `scripts/game_sound.gd` owns playback and preferences. `scripts/game_fx.gd` registers the WAVs. `tests/check_audio.gd` exercises the mixer and cue timing. |
| Story, routing and progress | `scripts/chapters.gd` owns `BOOK`, `CHAPTER_SIZE`, `STORY_LINES`, scene paths, chapter counts and Continue. |
| Movement, multitouch and collectible | `scripts/player.gd`, `scripts/touch_controls.gd`, `scripts/ticket_punch.gd` |
| Streets | `scenes/main.tscn`, `scenes/street_02.tscn` through `street_10.tscn`, `scripts/street_hazard.gd`, `scripts/station_light.gdshader` |
| Railway | `scenes/rail_11.tscn` through `rail_20.tscn` share `scripts/railway.gd`. Station art is in `scripts/rail_art.gd`. Sleepers, trolleys and scanners are in `scripts/rail_traps.gd`. |
| Wedding | `scenes/wedding_21.tscn` through `wedding_30.tscn` share `scripts/wedding.gd` for ten opening layouts and ten courtyards, logic, moving platforms and restart state. `scripts/wedding_art.gd` draws the wedding party and `scripts/wedding_trap.gd` draws interactive props. |
| Office | `scenes/office_31.tscn` through `office_40.tscn` share `scripts/office.gd` (ten unique unlock-the-gate mysteries + ten annexes + 76 escalating live trap encounters, growing from `3` traps / `4,720 px` on Stage 31 to `13` traps / `9,900 px` on Stage 40, plus the runaway stamp finale). `scripts/office_art.gd` and `scripts/office_trap.gd` draw the Bhawan Office art; backdrop is `assets/environments/office/office_sky.png`. |
| Art and audio | `assets/environments/street/`, `assets/references/generated-street-spritesheet.png`, `assets/sounds/` |

## Verification and build

**Visiting traps in Chapters 1–4 (29 December 2026).** On Windows with Godot 4.8, bots cleared Stages 1–40 headless: fresh, changed, and with simulated touches. `check_guests.gd` confirms that every visitor starts unmarked, can catch a careless runner, shows one clue, changes alone, and stops on pause, and that every new checkpoint survives a seven-second wait. All other suites passed, and all 80 daily courses for days 20816–20855 clear. Each trap was rendered on desktop at 1386 × 640. No Android build, physical-phone check or human playtest. Most of these stages are longer, so FAST times were measured again, and a best time saved before this change may be out of reach.

**Lights, Camera, Panga (29 December 2026).** On Windows with Godot 4.8, bots cleared Stages 71–80 headless: fresh, changed, collecting every ticket, and with simulated touches. All 80 daily courses for the next 40 days clear with the film set in the rotation. Every other suite passed again. The map, intro, wardrobe and samples of the new traps were rendered on desktop at 1386 × 640. The new music loop was not listened to. No Android build or physical-phone check.

**Aaj Ka Chakkar (29 December 2026).** On Windows with Godot 4.8, `check_daily.gd` passed 19 checks headless and bots cleared every daily course for the next 40 days, fresh and with every trap changed. All other suites passed again. The title button, cups, pause page and end card were rendered on desktop at 1386 × 640. No Android build or physical-phone check. Several Godot processes at once can run out of memory; a crash that logs `Parameter "mem" is null` is the machine, not the game.

**Kati Patang, Baarish, Mela and the replay systems (29 December 2026).** On Windows with Godot 4.8, all suites passed headless: the earlier chapters' checks and routes, `check_extras.gd`, `check_kit.gd`, and `play_kit.gd` fresh, changed, ticket-seeking and with simulated touches. Title, map, intro, wardrobe and samples of every chapter were rendered on desktop at 1386 × 640. Music was checked by measurement only (level, peaks, loop seam); nobody has listened to it yet. No Android build or physical-phone check.

**Chapter 4 escalating trap & puzzle overhaul (Stages 31–40).** Every stage now pairs a unique unlock-the-gate mystery with a **strictly escalating roster of live tactile traps (`3 → 4 → 5 → 6 → 7 → 8 → 9 → 10 → 11 → 13`, 76 live encounters)** and expanding room lengths (`4,720 px → 9,900 px`), built via reusable builders in `scripts/office.gd` and detailed props in `scripts/office_trap.gd` (`trap_tile`, `staple_trap`, `fan_drop`, `press`, `chair`, `fake_ticket`+cabinet, `sarcasm_brick`, `file_topple`, `decoy_cp`, `type_zap`, `poison_chai`, `door_wheels`). Headless Godot 4.8 passed `check_office.gd` (0 failures), `play_office.gd` fresh (`9/10`), `--rematch` (`9/10`), `--gestures` at `1386×640` (**`10/10`**), `--gestures --rematch` (`9/10`), and 759 cross-chapter regression assertions plus `play_wedding.gd` (`30 → 31` handoff). Rendered `1386×640` screenshots verified Stages 31–32 and 34–40. No new Android APK or physical-phone check (APK `0.1.1` still contains Stages `01–20`).

**Short ragebait failure text pass.** Replaced verbose retry/solution hints and stacked roast prefixes across Streets 01–10, Railway 11–20 and Wedding 21–30 with short, playful, non-offensive reactions shown for 2.2 seconds (`GameFX.roast()` and `wedding.gd:_show_helper()` no longer prepend extra sentences; Street 07/10 keep `FLYOVER` on retry and Street 07 keeps `WALK` on the inverted signal). Local pixel markers (`retry_clues`) and minimal tested world signs (`JUMP!`, `WALK →`) remain. Headless Godot 4.8 passed all 746 assertions across `run_all_levels.gd`, `check_retries.gd`, `check_street_tricks.gd`, `check_railway_traps.gd`, `check_wedding.gd`, `check_journey.gd` and `check_audio.gd` (exit 0, 0 failures). Rendered visual checks, Android APK export and physical-phone checks were not re-run for this pass.

**Current audio.** Godot 4.8 imported the 39 distinct mono WAVs. [Audio checks](tests/check_audio.gd) passed 71 assertions covering fresh and moving pit timing, player movement, the wedding drum, camera timing and mixer behaviour. The listening preview uses the game files and level trims. The new bank is in source only. The signed APK below retains the previous audio.

**Chapter 3 deception pass.** Godot 4.8 passed 273 wedding checks. [Fresh and changed timings](WEDDING.md#courtyards-and-pacing) cover all ten stages at phone aspect. Earlier checks passed 53 journey and 71 audio assertions. Simulated joystick and swipe controls cleared both fresh and seeded wedding routes, with ten tickets per run and 30 → 21 replay. [Current captures](WEDDING.md#route-reference) were rendered on desktop at 1386 × 640. No new Android package or physical device check.

**Earlier release 0.1.1.** The following three paragraphs record historical results for the two-chapter build.

[Journey checks](tests/check_journey.gd) passed 40 assertions, including normal button clicks, an out-of-order save, intro skip, pause and resume, hiding debug access and returning to the title. The opening, both maps, both intros, gameplay and pause were rendered in Godot on desktop.

Both fresh routes and both seeded rematches cleared all ten stages per chapter with all optional tickets. The tests checked the 10 → 11 handoff and 20 → 11 replay. The street suite checked all 36 sounds. The audio, retry and street trick suites passed 61, 75 and 26 checks respectively. The retry suite checks quick taps, drags across the centre, repeated swipes, second-finger jumps and pause. Both routes also passed using simulated screen touches on fresh and changed patterns. Desktop renders confirmed full-width scenery, a centred menu and the Street 09 light mask at 1386 × 640.

The railway suite passed 75 checks covering actual contacts, per-object clues, repeated failure, pause, checkpoints and the final jump after a miss. See [rendered comparisons](RAILWAY.md#gameplay-captures). The signed Android release APK contains the entry scene, all 20 stages and 36 samples. Physical phone performance, audio and touch feel remain unverified.

Run from the project root on the current Mac. The route tests keep records in memory. For a visual check, run Godot with graphics enabled.

```sh
GODOT="$HOME/Downloads/Godot.app/Contents/MacOS/Godot"
"$GODOT" --headless --fixed-fps 60 --script tests/check_journey.gd
"$GODOT" --headless --fixed-fps 60 --script tests/run_all_levels.gd
"$GODOT" --headless --fixed-fps 60 --script tests/check_audio.gd
"$GODOT" --headless --fixed-fps 60 --script tests/check_retries.gd
"$GODOT" --headless --fixed-fps 60 --script tests/check_street_tricks.gd
"$GODOT" --headless --fixed-fps 60 --script tests/play_chapter.gd
"$GODOT" --headless --fixed-fps 60 --script tests/play_chapter.gd -- --rematch
"$GODOT" --headless --fixed-fps 60 --script tests/check_railway_traps.gd
"$GODOT" --headless --fixed-fps 60 --script tests/play_railway.gd
"$GODOT" --headless --fixed-fps 60 --script tests/play_railway.gd -- --rematch
"$GODOT" --headless --fixed-fps 60 --script tests/check_wedding.gd
"$GODOT" --headless --fixed-fps 60 --script tests/play_wedding.gd
"$GODOT" --headless --fixed-fps 60 --script tests/play_wedding.gd -- --rematch
"$GODOT" --headless --fixed-fps 60 --script tests/check_office.gd
"$GODOT" --headless --fixed-fps 60 --script tests/play_office.gd
"$GODOT" --headless --fixed-fps 60 --script tests/play_office.gd -- --rematch
"$GODOT" --headless --fixed-fps 60 --script tests/check_guests.gd
"$GODOT" --headless --fixed-fps 60 --script tests/check_extras.gd
"$GODOT" --headless --fixed-fps 60 --script tests/check_kit.gd
"$GODOT" --headless --fixed-fps 60 --script tests/play_kit.gd
"$GODOT" --headless --fixed-fps 60 --script tests/play_kit.gd -- --rematch
"$GODOT" --headless --fixed-fps 60 --script tests/play_kit.gd -- --tickets
"$GODOT" --headless --fixed-fps 60 --script tests/check_daily.gd
"$GODOT" --headless --fixed-fps 60 --script tests/play_kit.gd -- --daily 20816-20822
"$GODOT" --headless --resolution 1386x640 --fixed-fps 60 --script tests/play_office.gd -- --gestures
"$GODOT" --headless --resolution 1386x640 --fixed-fps 60 --script tests/play_office.gd -- --gestures --rematch
```

To run all three chapters through viewport touches, including the end cards, use the same route scripts with `--gestures`. Append `--rematch` after `--gestures` for the changed trap patterns.

```sh
"$GODOT" --headless --resolution 1386x640 --fixed-fps 60 --script tests/play_chapter.gd -- --gestures
"$GODOT" --headless --resolution 1386x640 --fixed-fps 60 --script tests/play_railway.gd -- --gestures
"$GODOT" --headless --resolution 1386x640 --fixed-fps 60 --script tests/play_wedding.gd -- --gestures
```

The local Android preset can export a separate test build while preserving the current APK.

```sh
"$GODOT" --headless --export-debug Android builds/india-hard-mode-next-debug.apk
```


The kit bots also accept `--stages 61-65`, so suites can run as separate shards in parallel.

### Android release 0.1.1

[Installable release APK](builds/india-hard-mode-0.1.1-release.apk) · `com.abhishekkumar.indiahardmode` · version code 2 · ARM64 and ARMv7 · minimum API 24 · target API 36.

The signing certificate matches release 0.1.0. The package name is unchanged and the version code has increased. Godot’s Android release template produced a non-debuggable APK. Pause offers Restart Stage in place of the developer stage grid. The archive passed integrity and 16 KiB ZIP alignment checks. Android SDK tools verified v2 and v3 signatures, plus v4 with the local `.idsig` file. Only the APK is needed for ordinary installation. A debug installation uses a different signer and cannot be updated in place with this APK. Removing it can erase local saves.

- APK SHA-256 `734bb8aea1ebe3ffffc65e2d7e9504b93c2137cc8bb4b907bfa8428244097e22`
- Signing certificate SHA-256 `42336518f86527b76759b7b041d92c3c2decdbb9de54143ace6cefea817fc9ed`

**Future updates.** Reuse the signing identity in `~/.android/india-hard-mode-release/release.p12` on this Mac. Its alias is `india-hard-mode`. The password is in macOS Keychain under service `com.abhishekkumar.indiahardmode.release` and account `india-hard-mode`. Keep a secure backup of the signing identity and password outside the repository. Keep the package name and increment `version/code` for the next distributed build.

The local Android preset uses `GODOT_ANDROID_KEYSTORE_RELEASE_PATH`, `GODOT_ANDROID_KEYSTORE_RELEASE_USER` and `GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD` in the export process environment. Provide those privately and run `"$GODOT" --headless --export-release Android builds/india-hard-mode-next-release.apk`. Verify the signing certificate against the fingerprint above before distribution.
