# India: Hard Mode — handoff for the next agent

Project folder: `/Users/abhishekkumar/Documents/Codex/indis_hard`

## Goal and decisions

Build an original, humorous 2D puzzle platformer about everyday Indian situations. The chosen combination is adaptive traps that remember attempts, misleading game elements, and Indian settings and dialogue. The initial release target is Android. The engine is Godot 4 with GDScript, landscape orientation, and touch controls. Keep every trap escapable. The game should be visually distinct from Level Devil, which served only as a genre reference.

The user's three-panel concept image is at `assets/references/gameplay-concept.png`. The agreed look is simple, readable pixel art with a small blue-shirted character, dark outlines, peach street palette, teal accents, and yellow exit signs. The full original chat was imported into `GAME_CONCEPT_ANALYSIS.md`, and `GAME_BRIEF.md` summarizes its design decisions. `FORGEGUI_PROMPTS.md` contains the earlier asset plan.

## Current implementation

`project.godot` and `scenes/main.tscn` form a runnable Godot project. `scripts/main.gd` builds Street 01 at runtime. `scripts/player.gd` handles the player. `scripts/touch_button.gd` handles left, right, and jump touch buttons. Keyboard controls use A/D or arrow keys and Space. The project uses a 1280 × 720 viewport.

Street 01 is a 3,600-pixel scrolling road. The camera follows the player. There are three pothole gaps at x=495–655, 1490–1660, and 2540–2730. Each starts covered and opens on a different trigger. The first opens before arrival, the second cracks underfoot with time to jump away, and the third opens close to the edge. A fall resets the player, increases an attempt counter, and leaves seen cracks visible as clues. The road remains solvable. Reaching the exit makes the player move into the doorway and shrink before the completion message. Pressing jump after completion restarts Street 01.

The player uses frames from `assets/references/generated-street-spritesheet.png` for idle, running, jumping, and falling. The street uses `assets/environments/street/street-background-concept.png`. The chai stall and exit are cropped from the sheet. A streetlight and tree use separate PNGs. The auto now uses a wider region of the original sheet because the earlier `auto-grounded.png` crop cut off its roof. The door has an `EXIT` label on its sign. The user's latest screenshots showed a buried streetlight base and clipped auto, which prompted the current placement changes.

## Verification and current visual caveat

Godot is available at `~/Downloads/Godot.app/Contents/MacOS/Godot`. The long street, three jumps, camera bounds, and door completion were previously exercised with Godot headless. The most recent streetlight and auto alignment edits loaded without a script error. Their final appearance has **not yet been visually confirmed** in the running game. The user should see the full auto roof, grounded wheels, and streetlight base resting on the road. Godot headless cannot capture a rendered screenshot on this machine because its dummy renderer has no viewport texture.

The streetlight is drawn with z-index 1 so its base appears in front of the road edge. The auto uses `Rect2(1200, 780, 305, 215)` from the original sprite sheet, scaled to 0.7 and placed at x=1130. The tree uses `tree-grounded.png` at x=2190 with an eight-pixel road overlap. These are the first values to inspect if the user reports more placement issues. The ground is drawn after most props, so it can cover their bottoms.

The generated sprite sheet has some transparency and glow. Cropped pose files under `assets/characters/player/poses/` are concept crops; the live player currently reads the sheet directly. The street background was regenerated without a floating foreground tree. Some concept assets may still need cleanup before production use.

## Next work

1. Visually check the latest Street 01 prop alignment in Godot and fix any remaining art placement problems.
2. Design Street 02 as a separate scene or reusable level configuration. The earlier plan suggested an auto-rickshaw challenge, with a different surprise from Street 01's potholes. Agree on its trap sequence, then implement it.
3. Add progression so entering Street 01's exit leads to Street 02. The current exit only shows a completion message and allows restarting Street 01.
4. Expand the rule-based memory system if desired. Current retries remember only whether each crack has been seen and the attempt count. They do not track previous jump locations or routes yet.
5. Tune the touch controls and playtest on an Android device. Android export is not yet configured or verified in this project.

## Project state

The folder did not have a Git repository when setup began. A previous `git init` attempt was blocked by workspace permissions. Check whether that has changed before relying on Git history. The user has been reviewing the running game in Godot and giving visual feedback through screenshots.
