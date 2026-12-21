# One gift, three reasons to play again

The purpose of this cartridge is to let Jessie make three different kinds of satisfying decision. In Magic, can I afford another seal before I pop? In Survival, is the trail of crystals worth turning back into the crowd? In Crossing, do I hop now or ride to a better exit? A good run makes a different choice tempting the next time. The earlier adventure and its short arcade prototypes remain separate.

## What the references teach

**Magic.** A room has two implied maps. One describes what a player can stand on. The other describes how a valuable group of targets can be made to meet. The account of Bubble Bobble’s stage data describes a direction field as well as a platform mask. It also describes a limited window for a capture. Group pops can affect later rewards. [Code the Classics, pp. 52–55](https://magazines-static.raspberrypi.org/books/full_pdfs/000/000/034/original/Code_the_Classics-book.pdf#page=55) · [Arcade scoring and bonus notes](https://www.arcadeheaven.com/images/Bubble%20Bobble%20FAQ%2023.pdf#page=2)

Keep a new seal still for a short hop. Then let it [rise and gather](https://raine.1emulation.com/zzapraine/issue2/bublbobl.html) inside its patrol limits. Vary the shelf above it and the moment a Brindled Vespa or Jikininki can bridge a gap. Stars mark the biggest connected group. A tie highlights just one. Preserve both a patient route and a high-scoring setup. A direct connected burst and several pops during a running combo are different accomplishments. Check both and describe them separately. Keep the bonus clock forgiving. Four single pops earn 400 before time, while a four-chain earns 1,500 and seven earn 12,700. Do not tune average completion around the latter.

**Survival.** Eugene Jarvis describes how a single screen, several types of threat and people worth saving pull the player in different directions in Robotron. An enemy with an objective other than pure pursuit changes which target matters. The Vampire Survivors wave tables mix timed changes of enemy types, bosses and formation events. A group that crosses the playfield forces a different response from an equally fast follower. [Jarvis’s design account](https://gameinformer.com/b/news/archive/2014/03/20/robotron-2084-creator-eugene-jarvis-breaks-down-the-arcade-classic) · [Wave tables and event timings](https://teemo.dev/game-design/vampire-survivors/systems/stages-and-enemies-reference/)

Use that distinction in a confined room. Crystal collection shortens the wait for Nova. Both abilities start available. A dash needs an open direction before Donut spends the charge or earns a landing blast. A runner should make a player decide whether to sidestep now or spend a dash. Give a side door advance notice, keep the center initially open, and change which boundary is useful. Delay a spawn when crowded. The player should see the full attack even when a cosmetic sparkle must disappear. Introduce a first wall stun, a directional shield and finally a two-charge rematch that adds a third rush below half health. The Keeper must reward reaching the exposed side even though the player cannot directly aim. Test both sustained automatic damage and builds that deliberately close distance.

**Crossing.** The most valuable switch in Frogger is that a moving object changes from something to avoid to something the player *needs*. A safe median gives time to notice. A diving surface breaks an otherwise repeatable route. Crossy Road keeps the basic input small and uses signals ahead of its train. [Frogger rules and progression](https://www.arcade-history.com/game/879/) · [Frogger gameplay](https://www.mobygames.com/game/1540/frogger/) · [Crossy Road controls and signals](https://www.mobygames.com/game/70612/crossy-road/)

Donut leads the party in three trips. The heart boxers, Mongo and the tiara always arrive in that order. Three gate choices make the same lane arrangement a different puzzle on successive climbs. Early gates teach timing, longer bodies require waiting for their tails, opposing decks make the landing drift matter. Vary the direction of the best approach. Flag a closed pair with a visible continuous footprint. Give a dipping deck at least two hop durations of warning and another stable option. A safe bank protects against traffic while the crossing clock continues to run. The separate speed award starts on the first hop.

## Changes to test before expanding

| Sample | Likely failure | Playtest question | Evidence to retain |
| --- | --- | --- | --- |
| Feed Run | Repeating cast from the door solves the whole puzzle. | Can a player get a better burst by luring the charger and returning on the shelf? | Different inputs for a quick cash-in and a deliberate setup. Record actual links and score. |
| Loading Dock | The same perimeter loop works regardless of the door. | Can a player use the warning to get back through a crystal trail, and does the choice cost anything? | A low-effort test, a deliberate turn and a three-Mongo sprite budget check. |
| Hatchery | Tiny rushing sprites look like harmless pickups. | Is a Tuskling’s direction clear even when it is near the edge? | Native approach, failed contact and safe exit. |
| Platform 83 | A carriage appears to be a platform, or arriving traffic cannot be anticipated. | Does a lamp prepare the player to wait, and does the tail really mark the end of danger? | Signals, side steps, moving gaps, full crossings in varied orders. |

Each build needs a critical look at actual frames as well as the controller results. A scripted clear proves that a solution exists. Human difficulty, handheld controls and the urge to replay are separate questions.

## Production boundaries

Use local RGBDS builds and the existing Aseprite masters. One direct-boot target per game and one combined ROM must share the same gameplay sources. Retain upstream credits. Keep the fixed bank for startup, bank switching, shared presentation and calls that cannot execute in a switched window. Reserve 1, 2 and 3 as the gameplay home banks. Use 4, 5 and 6 for their primary assets and 7 for presentation. Game data use 8–11, 12 and 16–27 respectively. The launcher, quiet screens and trophy room use 13–15 and 28–31. One game owns working RAM and display resources at a time.

Three packed decimal bytes per score hold six digits in tens. Reserve seven places. Trim leading zeros on quiet screens. One automatic save stores the highest successful score per stage, and only those records contribute to the game total. The direct cartridges retain session scoring. Keep lit gates only while a heart remains. After the last heart, A starts the entire stage over in all three games. Start opens pause on Resume. Place Stage Map second in all three games. Select goes straight to the picker. Require release before the next launch. Skip the dedication and title on all returns. See [the player guide](Menu-review.md) for the active scoring and retry rules.

[Art direction and source inventory](Art%20direction.md) · [Controls and technical guide](README.md)
