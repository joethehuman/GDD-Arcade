# Royal Court Chaos · Nine stages, 33 waves and four bosses

Each map stop is one stage. It contains two to five waves. Four stages end with a separate boss. Read the [controls](README.md), [asset inventory](Art.md) and [player guide](../arcade/Menu-review.md#royal-court-chaos). The [program](program.asm) defines each wave, its entrance pattern and the recovery schedule.

## Stage routes

The clock runs only in **Survive**. **Defeat** counts actual kills from a fixed roster. **Hunt** counts only gold crowns. The boss has its own health bar. Each listed recovery restores one missing heart after that wave. The reference column measures one [controller run](../arcade/court-inputs.json) with Fast Cast purchased after stages 2 and 5. It includes the introductions, breaks and fights, excluding decisions and result cards. Times vary with play.

| Stage | Waves in order | Heal after | Reference |
| --- | --- | --- | ---: |
| 1 · Green Room | Survive 18s · Defeat 30 | 1 | 0:32 |
| 2 · Feeding Time | Defeat 32 · Survive 18s · Defeat 36 | 2 | 0:49 |
| 3 · Murder Dozer | Survive 18s · Defeat 32 · Boss | 2 | 0:45 |
| 4 · Loading Dock | Survive 18s · Defeat 36 · Survive 16s · Hunt 3 | 2 | 1:02 |
| 5 · Night Shift | Defeat 36 · Survive 20s · Hunt 3 · Survive 22s | 2 | 1:13 |
| 6 · The Keeper | Hunt 3 · Survive 20s · Defeat 36 · Boss | 1, 3 | 1:01 |
| 7 · Pen Break | Survive 18s · Defeat 40 · Survive 20s · Hunt 4 · Survive 24s | 2, 4 | 1:37 |
| 8 · Championship | Survive 14s · Defeat 32 · Hunt 4 · Defeat 36 · Survive 22s · The Champion | 2, 5 | 1:35 |
| 9 · Hunting Grounds | Defeat 24 · Survive 13s · Hunt 3 · Survive 12s · Survive 16s · VRAH | 2, 5 | 1:23 |

## Recovery

Each stage starts with three hearts. The schedule above restores one missing heart at each listed break. A separate pickup can replace a crystal after Donut takes damage. A heart restores one whole heart up to three and still pays out the entire crystal stack. A later crystal landing on the same spot keeps the heart visible. It lasts about eight seconds or until the next bell, subject to the normal 32-cell limit.

| Stage | When a new pickup becomes available | Extra boss chance |
| --- | --- | --- |
| 1–3 | Wave 1 | — |
| 4–5 | Waves 1 and 3 | — |
| 6 | Waves 1 and 3 | Keeper reinforcements |
| 7 | Waves 1, 3 and 5 | — |
| 8 | Waves 1, 3 and 5 | Champion fight, including the charge trail |
| 9 | Waves 1, 3 and 5 | VRAH’s recovery drops |

An unused chance carries into a later ordinary wave of the same stage. Only one heart can appear per wave, even if the player misses it. At two hearts, ordinary waves wait for a drop away from Donut. At one, a nearby defeat can help immediately. The extra boss chance belongs to the current fight. Healing preserves the hit history used for scoring.

## Encounters

**1 · Green Room.** Opening Bell brings in Goblins every 29 ticks when space allows. Crowd Control sends groups of 8, 10 and 12 Goblins. Try spending Nova on a cluster when the fifth diamond lights and taking the sixth crystal on the return.

**2 · Feeding Time.** Dinner Bell opens with four packs of eight. In The Swarm, two marked flights of Vespas cut across the ring. Change direction when they lead the turn. Hungry Guests brings three groups of twelve with Knights blocking the short way back.

**3 · Murder Dozer.** Heavy Traffic sends two pincers through the lanes. Clear the Track breaks the crowd into four packs of eight. Use the last safe interval to collect. The first boss has 32 HP.

The Dozer enters opposite Donut at x8 or x152 and her current height. It approaches for 55 ticks and braces for 35. The alarm, exclamation point and flashing hull warn of the charge. It follows Donut with its aim until 16 ticks before launch. Sidestep when the flash holds steady. The Dozer travels straight to the wall at three major-axis steps per tick. The star opens 35 ticks of double damage. Dash back for an orbit bite or save Nova for the exposed hull. Later approaches last 45 ticks. Up to 25 reinforcements can enter.

**4 · Loading Dock.** In Incoming Cargo, the lit shutters warn before two side changes. Unloading alternates doors across three packs of twelve, switching again every four enemies in the last group. Choose the first Royal Favor. Pressure Vents alternates three vent warnings and two door switches. Dock Security teaches crown hunting with three Knights.

**5 · Night Shift.** Late Arrivals puts runners into four groups of nine. On the Clock sends five sprints. Night Watch makes the runners themselves the three crowned targets. A dodged target brakes at the wall and telegraphs the return. Overtime brings five more sprints, with two pincers and advance lane warnings. Save a dash for the return through the pack.

**6 · The Keeper.** The Guard gives three Knights a fixed facing. Cross behind them to double damage. Closing Ranks sends four pincers through the lanes. Break the Line changes to diagonals in four packs of nine. The second boss has 64 HP.

The Keeper enters across the field and faces the larger gap in x or y. He approaches for 60 ticks, then plants for 36. He tracks Donut until 11 ticks before launch, with extra time at close range. He then keeps his facing through a straight lunge of up to 20 ticks at three steps per tick and a 60-tick recovery.

The shield beside the bar indicates reduced damage. From the front, every two points of incoming damage deal one point. Fractions carry across attacks. The rear takes normal damage, doubled during recovery. Check Donut's side at the moment of impact for bolts, bites, Dash Blast and Nova. An arrow points to the starred opening during recovery and changes to 2× once she crosses behind. Later approaches last 45 ticks. Up to four reinforcements can enter.

**7 · Pen Break.** Loose Animals opens the opposing corners. Stampede sends four groups of ten. Flight Risk adds four sweeping flights. Ringleaders alternates crowned Knights and runners. Lockdown interleaves four pincers with three flights. Keep one diagonal clear and double back after a sweep.

**8 · Championship.** Roll Call flips the entrance wall four times. The Night Shift brings runners back in four groups of eight. Royal Guard alternates crowned Knights and runners, four targets in all. Feeding Frenzy offers a crystal trail between each of three packs of twelve.

Last Call mixes two sprints, two pincers, a sweep and four marked lanes. Each crystal trail places three double drops from the center toward the flank. One full trail can refill Nova. Taking the opposite half leaves more space. Use the last recovery to prepare for the 88-HP Champion.

The Champion approaches for 55 ticks, then braces. Each warning has its own alarm and one, two or three stripes on the visor badge. The boss name stays fixed beside the health bar. There is no target or floor line. The boss commits near the end of the warning. The heading stays fixed from then until the wall. As in the Keeper fight, if Donut is within 36 pixels on both axes during the final 16 ticks, the boss commits early to allow a sidestep.

| Rush | Warning | Aim fixed before launch | Steps per tick | What to do |
| --- | ---: | ---: | ---: | --- |
| 1 | 35 ticks | 6 ticks | 3 | Sidestep the direct charge. It leaves up to three crystals. |
| 2 | 30 ticks | 6 ticks | 4 | Break the predicted path. Try reversing or cutting in from the edge. |
| 3 | 26 ticks | 4 ticks | 5 | Dodge a fresh direct charge. Save a dash if the return lane is tight. |

After the second impact, add the third rush if the Champion has **less than 44 of 88 HP**. Once a star opens it lasts the full 54 ticks unless the fight ends. An attack that takes the boss below half during the star adds a third rush to the next sequence. Each intermediate impact has a 10-tick brake before the next warning. The shield stays up from the first brace through the last rush. It blocks automatic bolts. Nova, Mongo and Dash Blast still hit. The final crash opens the visor for **triple damage** from every attack. The gold star and red 3× mark the opening.

The second rush leads Donut by approximately three eighths of the major-axis gap plus nine pixels, reduced by one quarter per axis on a diagonal. It uses the active dash heading or the direction held at commitment. A stationary player is targeted in place. A cardinal run parallel to a wall within eight pixels of the edge can carry the prediction around the next corner. Donut can dodge by changing course after commitment.

Later approaches last 45 ticks. After the first star, signal a far-side lane for 36 ticks. Try one heavy followed by a wasp six ticks later, in the same formation as Last Call. After the second star, try one wasp. The warning commits to the wall and half. Cancel unfilled positions at the first brace. Reinforcements only enter during approach. Defeat the Champion to collect the remaining boss bonus and the heart award. A advances to Stage 9.

**9 · Hunting Grounds.** Jungle Patrol alternates sides over three packs of eight. Watch the orange raptors. A Quill follows for 31 ticks, folds its crest for 17 and bounds for 20. The crouch fixes a point 24 pixels ahead along each held axis. Change course then. Each bound allows two single-pixel moves per tick, both checked against the crowd. Hunting Season flips the active side three times and sends two sprints. Hunter Killer puts a gold crown on a runner, a Knight and a runner in turn. Quills cross the shot between Donut and her quarry.

Ambush opens on the diagonals. Three pincers, two flights and a sprint alternate every two seconds. The Last Hunt combines three crystal trails, two sprints, two pincers and a sweep. Bank the sixth pickup for the final bell.

**VRAH · 160 HP.** This is a solo fight. The [hunter](hunt.asm) stalks toward a point 28 pixels ahead, taking one step every other tick. The opening stalk takes 54 ticks. Later ones take 30. There is no shield. All three powers can hurt the hunter throughout.

| Tell | Response |
| --- | --- |
| Four corners track for part of a 36-tick windup. The first mark aims at Donut. Later marks lead her by 24 pixels along each held axis. | Once the corners thicken, the landing point is fixed for the last 14 ticks and the 16-tick leap. Turn across the line. The airborne body cannot hit you. |
| Seven ticks of cutting blades at the landing | Be at least 18 pixels away on either axis, or 28 combined. Never double back through the cut. |
| Red hooks on the first mark when the sequence starts below 80 HP | Expect a second chirp and a new 27-tick mark. It locks with nine ticks left. You still have 25 ticks including the leap to get clear. |
| Gold star after the last cut | The open shell is safe to touch for 66 ticks. All hits deal **2×**. Two crystal drops to the sides can recharge Nova. |
| Withdrawal for 42 ticks, then a 36-tick fan pose | Make space while the hunter retreats. Three blades preview the spread for the last 18 ticks. Step sideways. Thorns travel at two pixels per tick and vanish at the edge. |

Murder Dozer and The Keeper start at 4,500, The Champion at 6,500 and VRAH at 9,500. Each expired opening costs 500 down to 1,000. Only VRAH lets the first two stars expire at full value. In the collection, A after the Stage 9 clear returns to Games or opens the [ending](../arcade/Menu-review.md#grand-champion) on the first verified 27th clear. Start opens Upgrades. Press B then A to replay from the map. In the standalone game A starts a new run.

## Field and scoring

- One 160 × 144 screen. Position is the center in pixels from the top left. Play between y8 and y135 with the top status row and bottom gauges reserved. No solid interior scenery. Donut starts at (80,72) with three hearts on each stage. Center limits are x8–152 and y16–128. Walking gives 11 pixels in eight ticks on an axis or eight per axis on a diagonal. One tick is a display refresh, about 59.73 Hz. Wave clocks use 60 ticks per nominal second.
- An A dash travels up to 32 pixels in eight ticks or 24 pixels on each diagonal axis, locks the direction, grants 16 ticks of protection (20 with Dash Blast) and reloads in 64. B Nova gives 16 ticks of protection, does five damage in an expanding ring out to an effective radius of 44 and reloads in 240. Both buttons start ready. A fresh tap can wait for five more ticks. A fully blocked dash grants no protection or blast and costs no charge. Turn during the short return-arrow cue to escape. A glancing diagonal still slides along a wall. Contact costs a heart and grants 83 ticks of grace. An unprotected hit needs both axis distances under seven pixels and the sum under 11 for a small foe. For a boss those limits are 11 and 18. Tail and crown graze safely.
- Auto-cast seeks the nearest threat every 20 ticks within the three-spell pool. Each crystal cuts 12 ticks off Nova. The sixth refills it, readies the next cast and starts Surge. This halves the cast interval for 156 ticks in stages 1–7 and 96 ticks in stages 8–9. Another six refresh it. Walk within 11 pixels of a gem, or 23 while dashing. The shorter reach on foot leaves a real choice between turning back and staying clear. Ordinary crystals last about 290 ticks, stack on one tile and restore the ground on collection or expiry.
- Six fixed sockets stay visible through chains. At five bright diamonds, spend B and collect the next gem to use B again. A full button spells DASH or NOVA from the first step. A press replaces its word with a recharge bar. A gold 2× signals double ordinary points. During a Hunt or boss fight the bolt means faster casting. The multiplier by the boss health bar refers to damage. The link count shows a multi-kill for 36 ticks beside the crystals. Wave and objective stay fixed.
- A lethal hit wins a tie with an objective and ends the attempt. The [break](rounds.asm) clears the crowd without awarding kills. Walk, dash and collect while cooldowns tick and Surge holds. The first 42 ticks show the reward and the next 78 preview the next wave. A boss preview lasts 108 ticks. Unclaimed drops clear at the bell.
- After the second wave of stages 4–9, the game waits for a [Royal Favor](announcer.asm). Quick Dash cuts cooldown to 48 ticks. Crystal Magnet raises walking reach to 18. Long Surge adds 60 ticks on each refill. These expire at stage end.
- [Court points](../arcade/Menu-review.md#court-points) cover every award. The 500 for a wave and the 1,100 for a stage stack, along with 100 per heart and 500 for zero hits. Only a stage clear saves its best. Scores use packed decimal tens with a final zero, capped at 9,999,990.
- After the last heart, A uses [the usual stage opening](main.asm). Begin at Wave 1 with three hearts and both actions ready. Drop all stage points, crystals, charge, Surge, chains, temporary bonuses, hit history and unearned trophy progress. Earn a Royal Favor again after Wave 2 on stages 4–9. Purchased ranks, equipment and posted scores survive.
- [Upgrades](../arcade/Menu-review.md#upgrades) use the total of stage bests across all nine stages. The [six prices](../docs/Court-economy.md) total 15 points. Equip one power. Fast Cast cuts the interval to 14 ticks at LV1. At MAX it takes 12 ticks in Survive, Defeat and Hunt, and 10 in duels. With Surge those MAX intervals become 6 and 5. Mongo orbits at radius 20 and bites for two damage. Clockwork Triplicate takes the count from one at LV1 to three at MAX. All three respect the same 16-tick cooldown on each target. Dash Blast deals two at the landing point to radius 32, then four to radius 44. A full Nova takes precedence. The standalone game carries forward totals through completed stages, its session high and choices after stages 1, 2, 4 and 6.
- Each Mongo can [bite](combat.asm) one target per tick, skipping enemies still on cooldown. Against ordinary and crowned enemies the reach is 11 pixels while Donut moves and eight while she stays in place, including when a wall blocks her. Boss reach stays at 13. Near a rail the MAX ring shifts inward as a unit. A raptor passing behind Donut waits until it emerges to bite.

## Cast and formations

G is a two-hit Goblin Scavenger, B a one-hit Brindled Vespa, K a four-hit Tuskling Knight J a three-hit Jikininki runner and Q a three-hit Quill. A crowned Knight has eight HP and a crowned runner six. An escort budget limits each Hunt target to six through eight helpers. The next target is due 82 ticks after a crown falls. Its bounty clock starts on entry.

The [spawner](crowd.asm) checks distance, occupancy and available scanlines before admitting a threat. The [formation routine](formations.asm) advances a quota only on a successful admission. A blocked extra in Survive can expire. Required enemies are retried. Another Defeat group can open when at most two of the previous group remain. A runner needed for an objective turns back instead of disappearing.

| Gates | x, y in index order used by the spawner |
| --- | --- |
| 0–7 | 12,12 · 147,131 · 4,91 · 155,52 · 79,12 · 33,131 · 155,100 · 4,33 |
| 8–15 | 122,12 · 74,131 · 4,63 · 155,79 · 38,12 · 114,131 · 155,23 · 4,116 |
| 16–23 | 155,115 · 4,44 · 66,131 · 109,12 · 4,78 · 155,68 · 22,131 · 55,12 |
| 24–31 | 155,42 · 4,104 · 142,12 · 93,131 · 4,21 · 155,91 · 41,131 · 86,12 |

## Additional circuits

Cells are pixel centers, traversed cyclically. The side and flight sequences inherit the number of gate attempts already made, modulo 16.

| Circuit | 0–7 | 8–15 |
| --- | --- | --- |
| Pen | 12,12 · 147,131 · 4,28 · 155,115 · 12,131 · 147,12 · 4,115 · 155,28 | 139,131 · 20,12 · 155,123 · 4,20 · 139,12 · 20,131 · 155,20 · 4,123 |
| Side | 48,12 · 112,131 · 4,68 · 155,76 · 80,12 · 80,131 · 4,44 · 155,100 | 112,12 · 48,131 · 155,60 · 4,84 · 68,12 · 92,131 · 155,36 · 4,108 |
| Flight | 4,60 · 80,12 · 155,60 · 80,131 · 4,36 · 155,108 · 4,108 · 155,36 | 155,52 · 4,92 · 155,68 · 4,76 · 60,131 · 100,12 · 100,131 · 60,12 |

## Design background

Keep the arena small enough to see a threat at its entrance. A crystal lying behind a pack makes going back through the pack a choice. In Eugene Jarvis's account of designing *Robotron*, rescues gave players a reason to move toward danger and distinct enemies changed how a player could make space. Use those ideas here through pickups that refuel Nova, and through one foe that persists, one that leads, one that slows a crowd and one that commits. [Jarvis at GDC, reported by Game Informer](https://gameinformer.com/b/news/archive/2014/03/20/robotron-2084-creator-eugene-jarvis-breaks-down-the-arcade-classic)

*Vampire Survivors* couples auto-attack with route planning for XP and changes the threat mix on a schedule. The [creator interview](https://apps.apple.com/ee/iphone/story/id1743442113) and [Epic’s account of XP routing](https://store.epicgames.com/en-US/news/vampire-survivors-built-genre-autoshooter-bullet-heaven) explain why a player might leave gems and come back. Here a short return line can buy another blast. Permanent upgrades follow stage bests. A player who misses crystals still gets a free mid-stage choice in the later arenas. A short hand-authored interval here has the job of a much longer wave there. The player should be able to learn when a door will open and also have a reason to play it differently with a second power.

The main risk is autopilot. A route around the outside should buy safety at the cost of crystals. The center should be useful for maneuvering and risky to occupy forever. A new power should change where the player tries to stand. Check idling, one-direction holds, square patrols and stationary Nova alongside the winning routes. A risky strategy that wins with a large score is a success. A stationary winner that also gets the biggest score needs tuning.
