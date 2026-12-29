# Stage kit

Chapters from Stage 41 on share `scripts/kit.gd` and `scripts/kit_rigs.gd`. A chapter script only describes terrain, traps and dressing. The kit handles checkpoints, trap memory, retries, the exit, records and the end card.

## Laying out a stage

`_layout(id)` builds from left to right with a cursor (`cx`, `cy`). `cy` is the height of the roof being built; smaller is higher.

| Call | Effect |
| --- | --- |
| `roof(w, y)` | Ground of width `w`. A higher `y` than the last roof adds a jump hint for the bot. |
| `gap(w, wide)` | A gap after the last roof. Keep plain gaps at 200 px or less. `wide` needs the chapter's verb. |
| `save()` / `save_at(y)` | Safe ground with a pennant. |
| `bonus(dx, up)` | The gold ticket, relative to the cursor. A plain jump collects up to about 190 px above the floor. |
| `finish(w)` | Last ground and the exit. Move `goal` afterwards for a shy gate. |
| `add_rig(rig, x, y, key)` | Any trap. `tag("birds")` makes the next stable key. |

**Set `cy` before placing rigs on a roof that changes height.** Rigs take the cursor's height at the moment they are added.

### Ceilings

`lid(w)` and `lid_gap(w)` build a ceiling from a second cursor, `tx`. `hang(rig, dx, key)` attaches any rig to it upside down; drawing and hits are mirrored for you. End a ceiling at least 400 px after the hole it covers, so the runner has room to come back down.

## Writing a rig

A `Rig` owns one trap. Give it `mark` (where the retry clue goes), `quip` (2–5 words) and these methods:

- `tick(player, delta)` moves it and calls `stage.blame(self)` on contact.
- `reset()` restores it. The kit has already set `alt`, which is true once this trap has caught the runner in this run.
- `fall_distance(x)` lets a gap claim a fall. Others leave it at `INF`.
- `pilot(player, plan)` tells the test bot how a careful player passes. It may set `plan.drive`, `plan.jump` or `plan.hold`. The game never calls it.

Leave `key` empty for scenery and recoverable jokes, such as the monkey.

## Lending a chapter to the daily run

`_chunks()` returns `[tier, builder]` pairs. Tier 1 is gentle, 3 is late. A daily course draws ten in the order set by `Daily.TIERS`, with a checkpoint before each, so every chunk must start and end on plain ground at any height. Use `roll(low, high)` for every random choice; it reads the day's seed, so everyone gets the same course. If two rolls limit each other, such as a tide and the wall above it, derive one from the other. Add the chapter's first stage to `Daily.THEMES` and `NAMES`.

Slots 2, 5 and 9 are lent to traps from Chapters 1–4, listed in `_visits()` in `kit.gd`. Add to that list with the makers in `guest_rigs.gd`.

Check at least 40 days in both forms: `play_kit.gd -- --daily 20816-20822`, then again with `--rematch`.

## Checking a stage

`tests/play_kit.gd` clears any kit stage with player inputs, using each rig's `pilot()`. New stages need no route code. Run it plain, with `--rematch`, `--tickets` and `--gestures`; add `--stages 43-45` to narrow it. `tests/check_kit.gd` checks quiet first encounters, one clue and one change per missed trap, checkpoints that are safe to idle on, fall attribution and pause.

A passing bot proves a stage can be beaten. It says nothing about whether it is fun or readable, so render it and play it too.

## Adding a chapter

1. Art in `assets/environments/<theme>/`, including `<theme>_sky.png`, and music in `assets/music/`.
2. `scripts/<theme>.gd` extending the kit, and ten scenes that instance `main.tscn`.
3. A `BOOK` entry with `theme`, ten `STORY_LINES`, and `PAR` times from the bot.
4. An entry in `THEMES` in `journey_art.gd` for the intro scene.
