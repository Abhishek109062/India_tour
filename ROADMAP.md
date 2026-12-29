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
