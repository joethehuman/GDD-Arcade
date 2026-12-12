# Arcade Survival · Nine waves

The [asset inventory](Art.md) covers the cast, tiles and palette budget. These are the implemented timings and strategies. The [playtest report](README.md) includes both complete input recordings, separate power builds and checkpoint results.

## Principles

Keep the arena small enough to see a threat at its entrance. A crystal lying behind a pack makes going back through the pack a choice. In Eugene Jarvis's account of designing *Robotron*, rescues gave players a reason to move toward danger and distinct enemies changed how a player could make space. Use those ideas here through pickups that refuel Nova, and through one foe that persists, one that leads, one that slows a crowd and one that commits. [Jarvis at GDC, reported by Game Informer](https://gameinformer.com/b/news/archive/2014/03/20/robotron-2084-creator-eugene-jarvis-breaks-down-the-arcade-classic)

*Vampire Survivors* couples auto-attack with route planning for XP and changes the threat mix on a schedule. [Epic's account of XP routing](https://store.epicgames.com/news/vampire-survivors-built-genre-autoshooter-bullet-heaven?lang=es-MX) · [Game Design Lab's spawn analysis](https://teemo.dev/game-design/vampire-survivors/systems/spawn-director/). A short hand-authored interval here has the job of a much longer wave there. The player should be able to learn when a door will open and also have a reason to play it differently with a second power.

The main risk is autopilot. A route around the outside should buy safety at the cost of crystals. The center should be useful for maneuvering and risky to occupy forever. A new power should change where the player tries to stand. Check idling, one-direction holds, square patrols and stationary Nova alongside the winning routes. A risky strategy that wins with a large score is a success. A stationary winner that also gets the biggest score needs tuning.

## Field, rules and scoring

- One 160 × 144 screen. Position is the center in pixels from the top left. Play between y8 and y135 with the top status row and bottom gauges reserved. No solid interior scenery. Donut starts at (80,72) with four hearts on each wave. Center limits are x8–152 and y16–128. Walking gives 11 pixels in eight ticks on an axis or eight per axis on a diagonal. One tick is a display refresh, about 59.73 Hz. Wave clocks use 60 ticks per nominal second.
- An A dash travels up to 32 pixels in eight ticks or 24 pixels on each diagonal axis, locks the direction, grants 16 ticks of protection and reloads in 64. B Nova gives 16 ticks of protection, does five damage in an expanding ring out to an effective radius of 44 and reloads in 240. Both buttons buffer for six ticks. Contact costs a heart and grants 83 ticks of grace. An unprotected hit needs both axis distances under seven pixels and the sum under 11 for a small foe. For a boss those limits are 11 and 18. Tail and crown graze safely.
- Auto-cast seeks the nearest active threat every 20 ticks within the three-spell pool. One bolt normally deals one damage. The champion can block it. Six crystals trigger a 156-tick Surge that immediately fills Nova, halves cast delay and doubles ordinary kill and collection points. Each crystal already shortens Nova's wait by 12. A moving pickup reaches under 16 pixels, or under 23 with dash time left. A crystal lasts about 290 ticks. Drops share a tile, stack and return the ground underneath on collection or expiry.
- Five bright diamonds beside a hollow one mean a single pickup will ready B. Watch for that cue even during a chain. Gold 2× marks active Surge. The link and number show how many enemies the last multi-kill caught, for 36 ticks after its latest kill.
- Win a timed wave on the bell with a living player. Boss waves need the boss down, and lethal contact wins ties against a bell. Score 30 per small kill, 20 per crystal, 500 per boss, 100 per surviving heart at each clear. Blasting additional enemies in one ring adds 20 for the second, 40 for the third and so on. Keep these rules in all nine rounds. Score, best and checkpoint each use six packed decimal digits in tens with an appended zero, capped at 9,999,990. The four-digit crystal total is distinct from the six-pip meter. The meter resets per wave. Prevent farming by limiting boss reinforcements.
- A retries with the same powers. Ignore B on a loss to protect against a late Nova attempt. Start pauses. Select in the collection returns to the picker. Collection score, crystals, XP, chain and Surge all reset on wave entry. Only a win can improve the saved wave best. Standalone recordings use cumulative entry checkpoints and a session high.
- Choose after waves **1, 2, 4 and 6**. Fast Cast cuts the delay to 14 then 10. Mongo orbits at radius 20, bites for two damage per contact with a 19-tick enemy cooldown, and gains a second orbiting helper at rank two. Dash Blast deals two at the landing point to radius 28, then four to radius 40. A full Nova takes precedence. Skip two-rank choices at the cap and show what the next rank changes. A non-choice clear uses a short A-to-continue cue with the next threat. Clear, retry and pause should leave no active, stale hazards.

## Cast and spawn rules

G is a two-hit goblin, B a one-hit bat, H a four-hit plated heavy and J a pale straight runner. Speeds below are fractions of 256 pixels per tick on a stepping axis. G and H converge on the player, B leads a moving player by 16 pixels when in bounds. Once a J locks, stepping off the line is sufficient. Each live enemy occupies one 8 × 8 object. A new entrance needs at least 48 pixels from Donut on one axis. Enemies cannot spawn in a neighbor's space. Keep no more than 14 ordinary actors, five per row of pixels. Delay a blocked spawn. The boss occupies four objects. Reserve priority for live danger and player silhouettes, followed by telegraphs, companions, magic and optional sparks.

The perimeter circuit below uses screen pixels. Number gates from zero. A candidate takes the next position even when blocked, while the roster advances only after a successful ordinary admission. Seed four attempts in each wave. After the first four, the normal interval tightens at ten seconds remaining. Roster indices 0 and 1 modulo eight, plus 5 from wave two on, schedule a six-tick follow-up. Special formations can replace those intervals.

| Gates | x, y in index order used by the spawner |
| --- | --- |
| 0–7 | 12,12 · 147,131 · 4,91 · 155,52 · 79,12 · 33,131 · 155,100 · 4,33 |
| 8–15 | 122,12 · 74,131 · 4,63 · 155,79 · 38,12 · 114,131 · 155,23 · 4,116 |
| 16–23 | 155,115 · 4,44 · 66,131 · 109,12 · 4,78 · 155,68 · 22,131 · 55,12 |
| 24–31 | 155,42 · 4,104 · 142,12 · 93,131 · 4,21 · 155,91 · 41,131 · 86,12 |

A **pincer** spends two ordinary arrivals to intercept a lap, subject to the same distance and line limits. The first gate lies on the nearer top or bottom edge (y12 or 131), 56 pixels left or right of Donut. The second lies on the nearer side wall (x4 or 155), 52 pixels above or below her. Favor the current heading where both choices fit. The second slot follows six ticks after the first. An unfilled formation expires after 45 ticks.

Every clock below starts at the first live tick. All formations respect the safety box. A blocked extra entrance may fall out of its window. Positioning changes the actual sequence, so the scoring route can differ even with the same power choices. The times, gate coordinates and roster sequences live in [main.asm](main.asm) and [crowd.asm](crowd.asm).

## Encounters

### 1 · Green Room

**20 seconds.** Four groups of floor marks surround a plum crest. Velvet curtains, lamps and tied cords frame the space. Gate 0 starts all-goblin pursuit at 91/256, on a 36 then 26 tick interval. Walk a shallow hook to gather a pack. Dash back through the first crystal trail, or wait for several pursuers to converge before hitting B. Learn when to cross an approaching line for XP. Stay alive at the bell, score a cluster bonus and bank the remaining hearts. Pick one power.

### 2 · Feeding Time

**24 seconds.** Troughs and hanging hooks anchor red feeding rails above and below the center. Gate 4 cycles B G B G / G B G G / B B G G / B G G G at 23 then 17 ticks. G steps at 126/256 and B at 195/256. Commit to a side, split the fast pair from the slow mass and turn to throw off their lead. A second strategy uses Nova at the meeting point. Turn back early for the crystal bonus. Survive the bell and pick a second power.

### 3 · Murder Dozer

**12 seconds, then defeat the 32-HP boss.** Cold steel idlers, striped plates and chewed tread marks frame a blue service grid. Gate 8 starts H B G B / G H B B / G G H B / B G H B. Intervals are 18 then 15 ticks. G/B/H speeds are 145/212/100. A heavy absorbs four bolt hits and can shut an escape path. Keep a lane open before the bell.

The Dozer enters opposite Donut at x8 or x152 and her current height. After 55 ticks of approach, it locks the target for 35, then takes three major-axis steps per tick along the marked line to the first wall. A braced pose, signal above the cab, three crosses and a reticle announce the lock. The wall star means 35 ticks of double damage. The next approach lasts 45 ticks. Sidestep and dash back for an orbit bite, or save Nova for the exposed wall. A slower kill is safe if the crystal trail looks risky. At most 25 further ordinary admissions. Take the 500-point boss award and heart bonus, then A to continue.

### 4 · Loading Dock

**22 seconds.** Brass bumpers, deck seams and three cargo hatches on each side. The left bank begins open. Switch at 6, 12 and 18 seconds. Amber chevrons pulse twice with a bell starting 48 ticks in advance. Emit at x4 or x155 using y68,20,116,76 / 28,124,68,116 / 20,76,124,28 / 116,68,20,76. Cycle H G G B / G B G G / H B B G / G H G B. Try three arrivals at each reversal, resetting both sequences to index 0, 10 and 4 respectively. G/B/H step at 145/212/100. Normal intervals are 18 then 15 ticks.

The first six seconds leave the center open. At 8, 14 and 20 seconds flash the service vents. After 36 ticks attempt H at (80,12) and (80,131), farther first. Try over a 15-tick window and drop blocked entrances. A crystal detour can refill Nova before the guards arrive. Reverse through the last pack for a chain or sprint wide for space. Master the shutter cue, survive the bell and buy the third power.

### 5 · Night Shift

**24 seconds.** Blue-black floor, two recessed service bays per wall and lamps across the upper edge. Gate 16 cycles H B G G / G H B G / B G H G / G B G H at 19 then 16 ticks, with G/B/H speeds 148/212/100.

At 4, 10, 16 and 19 seconds offer a three-hit J the reserved first slot. Keep trying for up to 59 ticks. It enters at x4 or 155 ahead of horizontal motion where safe, otherwise from the far side or the alternate side. Read the player's vertical heading 36 pixels ahead, snap to a cell center at y20–124 and hold. Two floor arrows pulse for 36 ticks while it crouches. It then runs at two pixels per tick to the opposite wall, passing through ordinary pursuers. A pincer of H then B follows each successful entrance.

Stepping aside is usually enough. A player heading for a fresh crystal can dash through the charge. An early Nova can cancel a runner before it moves. The first two arrivals teach the cue. The final pair tests the return through a blocked lane. Survive the bell with enough hearts to earn the bonus. A continues to the Keeper.

### 6 · The Keeper

**12 seconds, then defeat the 64-HP boss.** A split shield separates bronze crenels. Fluted pillars bracket long floor shadows. Gate 20 cycles H G H G / G H B H twice at 18 then 15 ticks, G/B/H speeds 145/212/106. A single bat interrupts each group of slower guards.

The Keeper enters across the field and faces the larger gap in x or y. After 60 ticks of approach he plants his shield for 36, then lunges along the frozen line for up to 20 ticks at the Dozer's speed. Facing stays fixed until the 52-tick recovery ends. A star marks the back. When Donut stands on that side at impact, hits deal double damage. The front always takes normal damage. The next approach lasts 45 ticks. At most ten reinforcements enter. Preserve hearts by circling the shield, or dash behind the plant and chain Mongo bites with a close Nova. The rear opening teaches when a high-risk crossing pays for itself. Bank the boss and heart awards, then pick the fourth and final power.

### 7 · Pen Break

**26 seconds.** Sheared gates frame orange grates. Bent latches and paired claw marks identify opposing corners. Start at index 8 of the pen circuit below, alternating heavy diagonals. Cycle H G H G / G H H G / H G H G / H H G G at 18 then 16 ticks. G/B/H speeds are 146/218/104. At 6 and 20 seconds two H use a pincer. At 12.4 seconds a bell and three arrows mark the far wall. At 13 seconds send five B from that side at x12 or 147 through y16,32,48,64,80,96,112,128, keeping the circuit index and leaving nine ticks between the first four admissions and their followers.

Choose which diagonal to leave open. Nova can cut through the approaching flank immediately. Waiting for the guards to join it can earn a longer chain but sacrifices an escape route. This is the first wave with the whole build. Survive to the bell for the heart bonus and continue.

### 8 · Last Call

**28 seconds.** Four floodlights, side marquees and corner speakers frame a plum ring. Use G/B/H speeds 150/216/106. Resume after 36 ticks without new ordinary admissions before each change. The bell resets the four-member roster and wait, keeping the gate index. The first three sections use 16-tick base spacing with packet accents.

| Elapsed | Entrances | Decision |
| --- | --- | --- |
| 0–7 s | Regular circuit from gate 28. G G G G. | Group a pack and leave a trail for the return. |
| 7–14 s | Regular circuit G B H G with a J and H/B pincer at 7, 10 and 12 seconds. | Step off the locked lane before trying to grab a crystal. |
| 14–21 s | Side circuit H H G H, H pairs at 14 and 17 seconds. | Let a heavy cluster form for a large blast or clear the nearer side. |
| 21–28 s | Flight circuit B H B B in groups separated by 6, 6, 6 and 31 ticks, plus B pairs at 21 and 24 seconds. | Leave the current heading before the bats cut it off. Use the gap to collect. |

The long-term decision is when to consume the trail that refills Nova. The hand-steered clear reaches a seven-link blast in the heavy group. The bell and heart payout lead to the Championship.

### 9 · Championship

**12 seconds, then defeat the 64-HP champion.** A trophy, checked pennants and laurels frame a royal arena. Gate 0 reprises H B G G / B G H B / G B H G / B H G H at 17 then 15 ticks, G/B/H speeds 148/215/104. H/B pincers arrive at 2, 5 and 9 seconds. Clear a side and save Nova for the second impact.

The reinforced Dozer approaches for 55 ticks and locks for 35. It takes three steps per tick to the wall, brakes for 12 ticks, then acquires a separate 35-tick lock. The armor closes when the first lock appears. A shield above the charger during the lock and beside the health bar throughout both rushes warns that automatic bolts will do no damage. Nova, Dash Blast and Mongo still deal damage. A second wall crash opens 54 ticks of triple damage from every attack, indicated by a star over the champion and the red 3× at the health bar. Normal bolt damage resumes on approach. The gold 2× on the other edge of the screen reports crystal Surge separately. The next approach lasts 45 ticks. At half health or lower, a single group of up to three goblins enters only during recovery. This keeps the next approach busy while leaving room to attack.

On the second signal the champion reads the heading once. A stationary player is marked in place. In open space it leads by 56 pixels on an axis or 40 per diagonal axis. Running parallel within eight pixels of the movement limit predicts a point 104 pixels along the wall, carrying any excess around the corner. The reticle, three crosses and heading then stay fixed. Turning back, stopping before the marked point or moving inward breaks the interception. Blindly hugging the edge is risky. Bring the second charge along a wall, leave the center open, then close in during the star for extra hits. Defeat the champion for 500 points and the last heart bonus. The result shows score, session best, crystals and chain. A starts a new run.

## Additional circuits

Cells are pixel centers, traversed cyclically. The side and flight sequences inherit the number of gate attempts already made, modulo 16.

| Circuit | 0–7 | 8–15 |
| --- | --- | --- |
| Pen | 12,12 · 147,131 · 4,28 · 155,115 · 12,131 · 147,12 · 4,115 · 155,28 | 139,131 · 20,12 · 155,123 · 4,20 · 139,12 · 20,131 · 155,20 · 4,123 |
| Side | 48,12 · 112,131 · 4,68 · 155,76 · 80,12 · 80,131 · 4,44 · 155,100 | 112,12 · 48,131 · 155,60 · 4,84 · 68,12 · 92,131 · 155,36 · 4,108 |
| Flight | 4,60 · 80,12 · 155,60 · 80,131 · 4,36 · 155,108 · 4,108 · 155,36 | 155,52 · 4,92 · 155,68 · 4,76 · 60,131 · 100,12 · 100,131 · 60,12 |
