# India: Hard Mode — handoff for the next agent

Project folder: `/Users/abhishekkumar/Documents/Codex/indis_hard`

## Goal and decisions

Build an original, humorous 2D puzzle platformer about everyday Indian situations. The chosen combination is adaptive traps that remember attempts, misleading game elements, and Indian settings and dialogue. Release targets are Android and iOS only, with Android first. The engine is Godot 4 with GDScript, landscape orientation, and touch controls. Keep every trap escapable. The game should be visually distinct from Level Devil, which served only as a genre reference.

The user's three-panel concept image is at `assets/references/gameplay-concept.png`. The agreed look is simple, readable pixel art with a small blue-shirted character, dark outlines, peach street palette, teal accents, and yellow exit signs. The full original chat was imported into `GAME_CONCEPT_ANALYSIS.md`, and `GAME_BRIEF.md` summarizes its design decisions. `FORGEGUI_PROMPTS.md` contains the earlier asset plan.

## Current implementation

`project.godot` and `scenes/main.tscn` form a runnable Godot project. `scripts/main.gd` builds Street 01 at runtime. `scripts/player.gd` handles the player. `scripts/touch_button.gd` handles left, right, and jump touch buttons. Keyboard controls use A/D or arrow keys and Space. The project uses a 1280 × 720 viewport.

Street 01 is a 3,600-pixel scrolling road. The camera follows the player. There are three pothole gaps at x=495–655, 1490–1660, and 2540–2730. Each starts covered and opens on a different trigger. The first opens before arrival, the second cracks underfoot with time to jump away, and the third opens close to the edge. A fall resets the player, increases an attempt counter, and leaves seen cracks visible as clues. The road remains solvable. Reaching the exit makes the player move into the doorway and shrink before the completion message. When the gate animation finishes, Street 02 loads automatically. Street 02 introduces moving auto-rickshaws, then mixes them with a pothole.

The player uses frames from `assets/references/generated-street-spritesheet.png` for idle, running, jumping, and falling. The street uses `assets/environments/street/street-background-concept.png`. The chai stall and exit are cropped from the sheet. A streetlight and tree use separate PNGs. The auto now uses a wider region of the original sheet because the earlier `auto-grounded.png` crop cut off its roof. The door has an `EXIT` label on its sign. The user's latest screenshots showed a buried streetlight base and clipped auto, which prompted the current placement changes.

## Verification and current visual caveat

Godot is available at `~/Downloads/Godot.app/Contents/MacOS/Godot`. The long street, three jumps, camera bounds, and door completion were previously exercised with Godot headless. The most recent streetlight and auto alignment edits loaded without a script error. Their final appearance has **not yet been visually confirmed** in the running game. The user should see the full auto roof, grounded wheels, and streetlight base resting on the road. Godot headless cannot capture a rendered screenshot on this machine because its dummy renderer has no viewport texture.

The streetlight is drawn with z-index 1 so its base appears in front of the road edge. The auto uses `Rect2(1200, 780, 305, 215)` from the original sprite sheet, scaled to 0.7 and placed at x=1130. The tree uses `tree-grounded.png` at x=2190 with an eight-pixel road overlap. These are the first values to inspect if the user reports more placement issues. The ground is drawn after most props, so it can cover their bottoms.

The generated sprite sheet has some transparency and glow. Cropped pose files under `assets/characters/player/poses/` are concept crops; the live player currently reads the sheet directly. The street background was regenerated without a floating foreground tree. Some concept assets may still need cleanup before production use.

## Next work

1. Visually check the latest Street 01 prop alignment in Godot and fix any remaining art placement problems.
2. Playtest Street 02 on a phone and tune the auto warnings and jump timing. Design a new obstacle when adding Street 03.
3. Expand the rule-based memory system if desired. Current retries remember only whether each crack has been seen and the attempt count. They do not track previous jump locations or routes yet.
4. Configure Android and iOS exports and playtest on both platforms. Device exports remain unverified.

## Project state

Latest helper behavior: first attempts have no tutorial messages. Falling into a pothole reveals a small crack only on that failed pothole on retries, plus a 4.5-second tip. Auto collisions show a short jump tip; the loaded auto shows a retreat tip after catching the player. Unfailed obstacles remain unmarked. Headless verification exercised a real first fall, isolated crack visibility, hint expiry, and both auto hint callbacks. Road repairs remain optional and disabled by default.

Street 01 was shortened to 1,800 pixels as an easier introduction. It now has one pothole at x=780–940, with the scenery, exit, camera bounds, and player bounds placed for the shorter road. The optional repair mode substitutes one 430-pixel repair break for that pothole. A headless full route confirmed a single-jump clear and automatic Street 02 loading.

Street 03 uses `scenes/street_03.tscn` and loads automatically after Street 02. It now starts beside a drawn auto garage at x=380, with a dusk-tinted street background. It has one opening pothole at x=880–1050 and the loaded auto that reverses toward the player near x=2540. On collision the auto resets and a brief retreat hint appears. The road repair animation remains in `scripts/road_repair.gd` as an optional saved flow, but is not used in Street 03. Headless checks confirmed the obstacle count, garage, reverse-auto retry, and a complete spawn-to-exit route with one attempt. The final look has not been checked in a rendered editor window yet.

Street 02 now begins at a drawn bus stop instead of reusing the tea stall. It has one moving auto-rickshaw and one pothole; the earlier loaded auto U-turn obstacle was removed. A headless check confirmed the single auto, single pothole, bus stop, retry hint, and transition to Street 03. The bus stop appearance still needs a rendered check in the editor.

The street chapter follows the ten-street outline in `STREET_STORY.md`: the boy is delivering his sister's forgotten train ticket to the railway station. Streets 01–05 are built; Streets 06–10 are narrative beats only. Opening story cards are currently disabled at the user's request.

Player deaths now play a 0.65-second animation before retry: the player switches to a falling or surprised pose, tilts, shrinks, fades, and shows `OUCH!`. The attempt counter and failure hint update after the animation. Falls trigger while the player is still visible at y=620. Headless checks covered a real pothole fall and an auto collision, including animation and clean respawn. The animation's final appearance still needs a rendered check.

Streets 02 and 03 were shortened to 2,300 and 2,500 pixels respectively to remove empty stretches. Street 02's pothole is now x=1530–1700; its single moving auto remains near the first third. Street 03's reversing auto now triggers at x=1800, approaches from x=2200 to x=1750, and exits beyond the shorter road. Exits, camera bounds, road length, scenery and checkpoints follow the new dimensions. Headless gameplay routes passed for each shortened street on one attempt.

Street 04 is now built in `scenes/street_04.tscn` and loads automatically after Street 03. It has a market start, a long roadwork break at x=900–1330, and the reversing loaded taxi later in the street. The road is solid only during the established crossing window. Headless checks confirmed a full one-attempt route, automatic Street 03-to-04 transition, and a death hint/reset on the broken road.

The roadwork visual was redesigned after the user's screenshot showed loose slabs floating in the pit. It now draws two full road panels hinged to the edges, rotating up until they form a continuous crossing, then cracking and folding down. The collision timing is unchanged. Headless gameplay still clears Street 04; an editor screenshot of this redesign is not yet available because native Godot UI inspection was unavailable in this session.

For testing, every built street shows a `TEST STREETS` button at the top. It opens a six-street selector and pauses gameplay while open; choosing a street loads it directly. `show_test_menu` is an exported property on `scripts/main.gd` and can be disabled before release.

Street 05 is in `scenes/street_05.tscn` using `scripts/street_05.gd`. It has two visible roads in the same scene: an upper route at y=300 moving right and a lower service road at y=650 moving left. The camera zoom is 0.75 and stays vertically fixed so both roads are shown. The top gate's entry animation transfers the player to the lower road. The upper road has the moving pothole; a lower road shutter opens and closes on a cycle. The lower left gate completes the level and loads Street 06 automatically. Street 04 automatically loads Street 05, and the test selector offers all six streets. The two-road layout and animations still need a rendered mobile-size review.

After the user's Street 05 screenshot, both road decks were reduced from 200 to 72 pixels deep, with matching collision shapes and longer slender supports. The lower obstacle was redrawn as a compact metal shutter inside a roadside frame with a lamp that turns green when raised. The revised appearance has not yet been visually reviewed in Godot.

Street 05's upper road uses a visible moving pothole in `scripts/moving_pothole_road.gd`. Its visual is confined to the 72-pixel road deck; the hanging rectangle and separate smiling sprite were removed. Only the first forward jump near the gap predicts the landing point from current velocity and gravity, then slides the gap to that target. It is locked afterward: later jumps and retries cannot move it again. Backward takeoffs do not trigger it. It stays at its new position between jumps and retries. Headless checks confirmed the forward landing target and no movement on a backward jump. Opening cards for Streets 01–05 and Street 05's road transfer remain removed.

Street 06 is an original pixel-art stairway lane in `scenes/street_06.tscn` using `scripts/street_06.gd`. The player starts on an upper road and descends seven physical steps. On the lower road, an auto approaches at normal size; it grows quickly only when the player jumps near it, catching the attempted clearance. Waiting at the safe area lets it pass. A checkpoint sits before the auto trigger. A collision gives a cause-specific hint after respawn. The normal touch controls, sprite-sheet art, street background, and automatic Street 05 transition remain in use. Street 06 ends with a replay message because Street 07 is not built yet.
