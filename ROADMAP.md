# India: Hard Mode · Development roadmap (`creative` branch)

[Handoff](HANDOFF.md) · [Shared system](GAME_SYSTEM.md) · [Level template](LEVEL_TEMPLATE.md) · [Stage kit](STAGE_KIT.md)

Each cycle runs research → plan → build → test → evaluate. Tick a box only when its tests have passed.

## Cycle 1 · What the research said

| Finding | Source | What we do with it |
| --- | --- | --- |
| Level Devil gets praise for varied mechanics that alter the level *and the controls*. Its main criticism is that novelty fades once the traps are known. | [Pocket Gamer review](https://www.pocketgamer.com/level-devil/review/) | Give each new chapter its own movement verb. Give old stages a second life (Ulta mode, medals, chai). |
| Stages are grouped into short themed sets, with a finale that recombines them. | [Well Played review](https://well-played.com.au/level-devil-review) | One new gimmick per stage, then a recombination at local stage 10. |
| Hide information, not rules. Find the common action and punish that. Each run should get a little further. | [Game Developer, golden path](https://www.gamedeveloper.com/design/troll-games-design-a-golden-path) | Already our core rule (`retry_clues`). The stage kit makes it the default for every trap. |
| Near-instant respawn keeps failure from feeling like punishment. Past attempts become a reward. | [Game Developer on Super Meat Boy](https://www.gamedeveloper.com/game-platforms/-i-super-meat-boy-i-s-mcmillen-explains-why-so-hard-) | Jump skips the death animation. Garlanded photos mark where you fell. |
| A harder version of a finished level nearly doubles the content. | [GameSpot on Super Meat Boy](https://gamespot.com/reviews/super-meat-boy-review/1900-6282520/) | Ulta mode starts with every trap already in its changed form. |
| Forgiveness widens timing windows in the player's favour. | [Maddy Thorson](https://maddymakesgames.com/articles/celeste_and_forgiveness/index.html) | Keep the jump buffer and edge grace. New verbs get the same slack. |
| Visible collections with clear progress keep players returning. | [GameAnalytics](https://www.gameanalytics.com/blog/six-games-that-successfully-layer-in-meta-mechanics) | Playable characters unlock with tickets. The wardrobe shows how many are left to go. |

## Cycle 1 · Plan

### Phase 1 · Make the 40 existing stages worth replaying
- [x] Stage clock, best times, four medals per stage (ticket, chai, first try, fast)
- [x] Clear banner that rides over the next stage without blocking play
- [x] Garlanded photo wherever you fell; jump skips the death animation
- [x] Street life in every stage: locals who heckle, pigeons that scatter, and a chai break
- [x] Ulta mode for finished chapters
- [x] Playable characters with a wardrobe
- [x] Original music loop per chapter, with its own toggle

### Phase 2 · Stage kit and Chapter 5 · Kati Patang (41–50)
- [x] Reusable trap kit in which every trap carries its own memory, clue and autopilot
- [x] New verb: jump again in the air to glide on a kite
- [x] Ten rooftop stages, with a sky that burns down to sunset

### Phase 3 · Chapter 6 · Baarish (51–60)
- [x] New verb: swim. The flood rises and falls
- [x] Ten monsoon stages with rain that warns of each gust

### Phase 4 · Chapter 7 · Mela (61–70)
- [x] New verb: gravity flips, first by purple light, then by the magician’s hat
- [x] Ten fairground stages with a giant wheel to ride

### Phase 5 · Evaluate, fix, plan cycle 2
- [x] Every stage and route test green; new chapters rendered at phone aspect and reviewed
- [x] Fixed what the bots and renders exposed: rafts, sinking platforms, short ceilings, tide and wall heights

**What the evaluation found.** The three new verbs carry their chapters. The weak spot is what happens after a chapter is cleared: medals and Ulta replay the same rooms, and a known trap is a solved one. Cycle 2 starts there.

## Cycle 2 · What the research said

| Finding | Source | What we do with it |
| --- | --- | --- |
| A daily run works because everyone faces the same course and it expires. | [Game Developer, the 24-hour ticket](https://gamedeveloper.com/design/the-24-hour-ticket-examining-daily-runs-) | One course per calendar day. The first run is the one that counts. |
| A single attempt changes how carefully people play. | [Game Developer on Spelunky](https://gamedeveloper.com/design/the-understated-genius-of-the-i-spelunky-i-daily-challenge) | Three cups of chai as lives, one refill. Later runs are practice. |
| Handmade pieces joined by a generator keep authored quality. | [Game Developer on Dead Cells](https://www.gamedeveloper.com/design/building-the-level-design-of-a-procedurally-generated-metroidvania-a-hybrid-approach-) | Courses draw from handmade chunks in a fixed order of difficulty. |

## Cycle 2 · Plan

### Phase 6 · Aaj Ka Chakkar, the daily run
- [x] Seeded courses from the traps of Chapters 5–7
- [x] Cups, refill, score, best and streak, kept on the device
- [x] Title button, in-run HUD, pause page and end card
- [x] Bots clear the next 40 days, fresh and changed

### Phase 7 · Chapter 8 · Lights, Camera, Panga (71–80)
- [x] New verb: shout CUT in mid-air and the set freezes while you keep moving
- [x] Ten film-set stages, with a stunt double and scenery that is only paint
- [x] Daily chunks from the new chapter
- [x] Two new runners: the Director and the Hawaldar

### Phase 8 · Evaluate, fix, plan cycle 3
- [x] Full suite green; daily courses clear with the film set in the rotation
- [x] Fixed what testing exposed: a retake that ran the runner back through a closed clapboard, a clapboard that opened too briefly, and dance tiles drawn behind the floor
- [x] Frame cost on desktop stays near 1.5 ms on the busiest new stages

**What the evaluation found.** Bots prove every stage can be beaten. They cannot say whether a trap is funny, readable or fair on a phone. Forty stages now rest on that proof alone, so the next cycle starts with people, not more chapters.

## Cycle 3 · Plan

### Phase 9 · Watch people play (needs a phone and a few first-time players)
- [ ] Export a test build and play Chapters 5–8 on a phone: frame pacing, thumb reach, music on a small speaker
- [ ] Check the double swipe for kite, hat and CUT. It is the riskiest control in the game
- [ ] Note where players quit, and which first misses get a laugh. Retune those first

### Phase 10 · Bring the best ideas back to Chapters 1–4
- [x] A host that lets hand-built stages carry stage-kit traps with their own retry memory
- [x] Visiting traps in 38 of the 40 stages, with new ground or lobbies in 31 of them. Stages 10 and 20 were full already
- [x] Three new traps (cricket ball, lemon charm, train-door crowd) and original art for goats, buckets, drones, paper planes and more
- [x] Later rigs brought back: the double and the retake in the office, the dance floor at the wedding
- [x] Street, railway, wedding and office traps lent to the daily run

**What the evaluation found.** The early chapters had long quiet walks between ideas, and those are now used. The cricket ball works best on paper because it punishes the reflex jump itself, then reverses. Whether that reads as a joke in the very first stage is a question for Phase 9.

### Phase 11 · Reasons to return
- [ ] Streak rewards that change looks, never difficulty
- [ ] A result card to share after the daily run
