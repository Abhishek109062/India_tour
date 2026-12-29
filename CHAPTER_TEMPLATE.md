# Chapter plan · [Working title]

Copy this file to the project root for a new story. Keep [GAME_SYSTEM.md](GAME_SYSTEM.md) as the shared reference and use [LEVEL_TEMPLATE.md](LEVEL_TEMPLATE.md) for individual stage blueprints, trap archetypes and ragebait copy. Mark each section as proposed, implemented or verified as work progresses.

## Story and identity

- **Chapter number and ten global stage IDs** — [Reserve the next range. Preserve existing IDs.]
- **Errand** — [What does the boy need to do, for whom, and why now?]
- **Skippable opening** — [Three beats with a speaker, line, sound and visible action. Give a reason to move without spoiling traps.]
- **Last scene** — [How does the goal resolve, and what does Jump do after the card?]
- **Setting** — [Landmarks, palette, hazards, ambient sounds and a recurring visual joke.]
- **Distinctive interaction** — [What can the player do here that changes how they read the level?]
- **Trap research** — [Compare several ideas. Record useful sources, what inspired the design and why the chosen ideas are original and playable.]

## Ten stages

Use local numbers for pacing and global IDs for scenes, chapter maps and saves. The suggested roles can move. Each row needs a concrete player action and counterplay.

Apply the [shared pacing ranges](GAME_SYSTEM.md#stage-pacing). For each row describe the opening rule, how it fails and the final combined challenge. Record clean seconds on fresh and changed routes, independent trap count, ticket status and device checks when implemented.

| Local | Global ID and name | Story beat and expected action | Surprise and safe response | Change after a miss | Checkpoint and bonus |
| --- | --- | --- | --- | --- | --- |
| 01 | | Introduce the errand | | | |
| 02 | | Establish a pattern | | | |
| 03 | | Break that expectation | | | |
| 04 | | Test timing | | | |
| 05 | | Change route | | | |
| 06 | | Give a second way through | | | |
| 07 | | Reuse an earlier trick | | | |
| 08 | | Combine two rules | | | |
| 09 | | Change one condition | | | |
| 10 | | Deliver the final reversal | | | |

## Deception review

Apply the [ten-stage progression](GAME_SYSTEM.md#designing-fair-deception). For each stage record which habit the previous room taught, how this room challenges it and which visible cue still tells the truth. Include an escape for someone who spots the trick immediately. Note how this differs from the adjacent rooms.

For a chase, identify where a missed target becomes catchable again. For a fake finish, record the real completion condition and the test proving that the joke awards nothing. Flag any checkpoint where standing still can lose an attempt. Resolve it before sign-off.

## Trap specification

Repeat this section for each independently remembered obstacle (see the [10 trap archetypes](LEVEL_TEMPLATE.md#2-core-hurdle--trap-archetypes) and [copy-paste stage blueprint](LEVEL_TEMPLATE.md#5-stage-generation-blueprint-copy-paste)). Group identical instances only when their keys and positions are explicit.

| Decision | Fill in |
| --- | --- |
| Stage, instance key and owning script | |
| First approach and what the player assumes | |
| Commitment point, visible cue with sound off, and exact hit condition | |
| Why repeating the previous tactic fails and how the player can adapt | |
| Safe route on the first encounter | |
| What counts as a miss, including how falls are attributed | |
| Marker type, world position and ragebait line (2–5 words, non-offensive, no spoiler) | |
| One changed behaviour and the action it catches | |
| How to beat the changed version and when it locks | |
| What resets on death and what the checkpoint preserves | |
| How the next trap stays independent | |

**Worked example from Street 02.** The water jet uses the stage-local key `prank`. The player can jump the first burst or wait. Getting soaked reveals a caution badge at the lid. On retry the jet fires a second time, catching a player who walks forward after the first splash. Waiting out both bursts still works. The jet resets its clock each attempt, keeps the two-burst pattern and leaves the pothole unmarked unless that hole also caused a failure.

## Delivery notes

- **Navigation** — [Register the ten scenes in `chapters.gd` with `BOOK` and `STORY_LINES`. Test the title, Continue, map, pause, intro skip, test grid, end card and replay.]
- **Assets** — [New art and sound paths, shared components reused, phone-size readability.]
- **Tests** — [Fresh route, specific misses, stable repeat, combined changes, pause, checkpoint, ticket retention, replay and saves. Record commands and outcomes.]
- **Build and evidence** — [APK path if built, screenshots, device checks and remaining limitations.]
- **Handoff** — [Update the story guide and current project handoff. Label proposals and the next unverified step.]
