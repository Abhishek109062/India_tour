# Working on India: Hard Mode

Read [HANDOFF.md](HANDOFF.md) for the playable build and current priorities. Read [GAME_SYSTEM.md](GAME_SYSTEM.md) for the design and Godot lifecycle every chapter should follow. Use [STREET_STORY.md](STREET_STORY.md), [RAILWAY.md](RAILWAY.md) and [WEDDING.md](WEDDING.md) for specific stages.

## Carry these decisions into every chapter

- Tell one everyday Indian story in **ten stages**. Preserve existing stage IDs, records and optional gold tickets. Use original pixel art and short English or Hinglish reactions.
- Design around what the player expects. Let a familiar object betray that expectation. Make both the initial route and the changed route beatable.
- **First encounter with each trap:** hide advance warning badges, jump plates and solution text. Keep the object, movement, sounds and essential operating signals legible.
- **First miss at that trap:** remember its own key. On respawn show a local clue and change one meaningful behaviour. Keep that version learnable on later retries. An untouched trap remains fresh even on Attempt 12.
- **Failure text:** keep retry messages short (**2–5 words**), playful and non-offensive ragebait (`2.2 s`, no stacked prefixes or solution essays). Follow [LEVEL_TEMPLATE.md](LEVEL_TEMPLATE.md) when designing new stages, hurdles, traps and quips.
- Preserve responsive touch, safe checkpoints, quick recovery and collected tickets. Starting a new run clears trap memory. Keep best scores and banked tickets.
- For examples, see Chapter 1’s adaptive potholes, Chapter 2’s independent signals, moving decks and checkpoint chases, and Chapter 3’s moving carriage clue, gift tower and shoe checkpoints. Keep each clue attached to the correct physical object or takeoff.

## When adding or changing gameplay

1. For new chapters, explore distinct trap ideas before coding. Use [CHAPTER_TEMPLATE.md](CHAPTER_TEMPLATE.md) to outline the story, ten beats, counterplay and retry changes. Distinguish proposed ideas from approved or playable content.
2. Reuse the shared player, touch controls, HUD, save and retry flow. Follow the [trap integration example](GAME_SYSTEM.md#adding-a-trap). A clue alone does not change behaviour.
3. Test fresh play, real deaths, changed routes and replay. Run the relevant [verification commands](HANDOFF.md#verification-and-build). Report desktop, rendered, Android build and physical-phone checks separately.
4. Update the affected chapter guide and handoff when behaviour or build status changes. Update the shared system guide when a rule changes. Preserve unrelated working files, including untracked scenes and assets.
