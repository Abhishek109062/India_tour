# India: Hard Mode — working game brief

Summarized from [Game Concept Analysis](./GAME_CONCEPT_ANALYSIS.md). This records the conversation's latest direction and proposed build plan; it does not imply the game has been implemented. The name remains provisional.

## Concept

A humorous 2D puzzle platformer inspired by the surprise traps and quick retries of Level Devil, with an original Indian setting, character and personality. The player tries to complete everyday tasks while a mischievous world reacts to their choices.

The user selected a combination of three ideas:

- **The Game Remembers:** track previous attempts and select predefined reactions to repeated jumps, routes and strategies.
- **Don't Trust the Game:** signs, exits, instructions and occasional interface elements can become puzzles or mislead the player.
- **Escape Indian Life:** build levels around streets, trains, offices, households, weddings and other everyday situations, with short English or Hinglish jokes.

Every level must remain solvable. Adaptation should create surprises that players can learn to overcome.

## Latest platform and technology direction

The release targets are Android and iOS only, with Android first. Keyboard input is available for development in the Godot editor. The latest engine choice is **Godot 4 + GDScript**, with the Compatibility renderer. Earlier Flutter/Flame and Phaser/TypeScript suggestions in the transcript were superseded.

| Area | Planned approach |
|---|---|
| Development | Codex assists with code, scenes, debugging and project files |
| Movement and collisions | Godot 2D physics; CharacterBody2D for the player |
| Animation | AnimatedSprite2D and AnimationPlayer |
| Levels | Reusable Godot scenes with data-driven configuration where useful |
| Adaptive behaviour | Local rule-based logic; no runtime AI service required |
| Progress and memory | Local JSON/ConfigFile storage |
| Audio | Godot audio |
| Version control | Git; GitHub was proposed for hosting |
| Android tools | Android SDK/Android Studio, ADB and Godot export templates |
| Validation | Godot headless checks, emulator testing and physical-device playtesting |
| Release | Android and iOS. Start with Android device testing and a signed AAB for Google Play. |
| Backend | None initially; offline gameplay |

The user reported downloading Godot, Android Studio, Git and Codex. Installed versions, export templates and Android configuration were not verified in this import. Historical version-specific setup advice should be checked against the installed Godot version before use.

## Visual direction and assets

The latest user-approved direction is simple, readable **pixel art**, following a return to the Level Devil reference after an earlier detailed cartoon concept.

- Side-view levels, clear platforms, bold hazards and an obvious exit.
- A small, expressive original character.
- Indian street props such as tea stalls, signs, power lines and auto-rickshaws.
- Short dialogue bubbles, funny reactions and readable mobile controls.
- Consistent style across street, railway and office settings.

The user has ForgeGUI credits. The proposed first asset batch is one character sheet, a small street asset pack and a matching UI pack. Aim for separate transparent PNGs or usable animation frames, and validate consistency before generating more assets. ForgeGUI is an asset creation aid; Godot assembles and runs the game.

The user subsequently supplied the three-panel concept image, saved as [gameplay-concept.png](./assets/references/gameplay-concept.png). This is the project's visual reference, not a production sprite sheet.

![Street, railway and office gameplay concepts](./assets/references/gameplay-concept.png)

Reference details: dark pixel outlines, a small blue-shirted character, warm peach street colours, teal railway/office backgrounds, bright yellow exit signs, and clearly separated foreground platforms. The street panel shows an opening pothole, the railway panel a moving platform, and the office panel disappearing floor tiles and a manager near the exit. The HUD places the level label at top left, hearts and pause at top right, movement buttons at bottom left and jump at bottom right. Hearts and specific trap layouts are visual proposals; their final gameplay behaviour remains to be defined.

## Controls and engineering targets

Landscape orientation, left/right/jump touch controls and occasional contextual interaction. Running and jumping must work together through multitouch.

Targets proposed in the chat, still requiring validation: 1280 × 720 base design resolution, 60 FPS, restarts under 0.5 seconds, download under 50 MB, Android 8.0 minimum and priority support for budget phones. These are goals, not measured results or verified platform requirements.

## Core systems

1. **Player movement:** responsive running, jumping, collisions, death and fast respawn.
2. **Memory manager:** remember deaths, jump positions, preferred routes and repeated strategies across attempts.
3. **Trap manager:** disappearing floors, opening potholes, moving vehicles, falling objects, fake exits and adaptive hazards.
4. **Dialogue manager:** context-sensitive English/Hinglish reactions to failures, waiting, shortcuts and success.
5. **Save and progression:** retain unlocked levels and the relevant local memory.
6. **Mobile interface:** movement controls, pause, level information and contextual interactions.

## Example level ideas

| Setting | Proposed interaction |
|---|---|
| Cross the Road | An auto changes direction and reacts to a previous landing position; bait the movement to cross |
| Catch Your Train | Platform announcements change and challenge the player's assumptions |
| Leave Office at 6 | A manager or meeting blocks the exit and anticipates a repeated route |
| Government Office | Counters redirect the player; a photocopier interaction resolves the missing-copy puzzle |
| Wedding | Relatives and photographers interrupt movement and intercept familiar routes |

The proposed ten-level MVP includes Wake Up Before Mom, Escape the Flying Chappal, Cross the Road, Find an Auto, Catch the Local Train, Survive the Interview, Leave Office at 6, Get Your Document Approved, Escape the Relatives and Attend an Indian Wedding. These are ideas awaiting detailed layouts and trap sequences. A 100-level, ten-world structure was a longer-term proposal.

## Proposed build sequence

1. **Project files created:** Godot 4 project configuration, main scene, keyboard movement/jump prototype, touch controls, pothole fall/respawn and exit goal.
2. Install Godot 4 and its matching export templates; the editor was not found in /Applications or the usual user Applications folder during setup.
3. Open the project and fix/confirm any editor parse or scene errors.
4. Tune movement and test the gap, trap, respawn and exit in the editor.
5. Implement persistent attempt memory, richer traps and dialogue.
6. Complete one polished street level, then test readability, fairness and retry speed.
7. Configure Android and iOS exports and validate both on physical devices, starting with Android.
8. Expand to the first ten levels after the core gameplay works well.
9. Add final art, sound, menus, polish and release preparation.

## Current setup status

The folder now contains `project.godot`, a main scene and scripts for a placeholder first level. Git has been initialized locally. Android SDK platform tools and Java are installed, but Godot itself was not found in the usual Applications directories. The prototype has not yet been run in Godot; scene parsing, gameplay tuning and Android export remain unverified.

## Suggested project structure

```text
assets/
  characters/
  environments/
  sounds/
  fonts/
scenes/
  player/
  levels/
  traps/
  npcs/
  ui/
scripts/
  game_manager.gd
  memory_manager.gd
  trap_manager.gd
  dialogue_manager.gd
  save_manager.gd
data/
  dialogues.json
```

## Decisions still open

Final name, exact player design, production-ready assets, detailed first-level layout, memory reset/persistence rules, difficulty tuning and monetisation. The chat proposed these topics but did not finalize them.
