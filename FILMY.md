# Chapter 8 · Lights, Camera, Panga (71–80)

**The way home from the fair runs through a film shoot.** The stunt double has run away, and you are the same height in the same shirt. Survive the shoot and find the exit.

**New verb: CUT!** Jump, then jump again in the air. The whole set stops for 1.6 seconds and only you keep moving. It works once per leap; landing readies it again. The megaphone goes dim until then, and a ring over the runner counts down. Frozen things are still solid and still hurt, so *when* you shout matters.

| Stage | Idea | What changes the plan |
| --- | --- | --- |
| 71 Scene One | Studio lights fall too fast to stand on. Stop one. | Then two in a row. |
| 72 Nakli Set | Some crates are only painted canvas | The easel legs give them away. |
| 73 Clapboard | A clapboard as big as a door | It opens for less time than you need. Hold it open. |
| 74 Body Double | A gate that lifts while someone stands on the cross | Your double hits every mark you hit, 1.8 seconds later. |
| 75 Retake | The director rewinds you | Costs nothing. The clapboard gets a second go at you. |
| 76 Item Number | Dance floor tiles glow, then burn | Three tiles, one beat each. |
| 77 Gaadi Udao | Stunt jeeps, and a row of three lights | |
| 78 Pauranik | Arrows follow your shadow | They lead you after a hit. |
| 79 Climax | The set burns down behind you | CUT stops the fire too. |
| 80 Picture Abhi Baaki Hai | Everything, then the exit is carried off twice | |

## What changes after a miss

| Trap | First time | After it catches you |
| --- | --- | --- |
| Falling lights | Drop | Are hoisted up instead, a little slower. |
| Painted crates | Some are canvas | Different ones are. |
| Clapboard | Open 0.55 s | Open 0.43 s, on another beat. |
| Dance floor | Red moves one way | Red moves the other way, a little faster. |
| Jeep | Drives straight in | Brakes, then comes faster. |
| Bomb, spotlight | One | Two. |
| Arrows | Aimed at you | Aimed ahead of you. |
| Fire behind you | 460 px back | 330 px back. |

The double and the retake cannot hurt you, so they have no changed form. Nothing can hit the runner during a rewind.

**Building with it.** `Lamps`, `Clapper`, `Double`, `Retake` and `Disco` live in `kit_rigs.gd`. The kit passes rigs zero time while `held` runs, so any existing rig freezes correctly without extra code. Leave open ground 460 px before a retake: the rewind ends there.

Built with the [stage kit](STAGE_KIT.md): `scripts/filmy.gd`, art from `tools/art/filmy.py`.
