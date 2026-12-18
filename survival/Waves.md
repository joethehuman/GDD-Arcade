# Arcade Survival · Nine waves

The [asset inventory](Art.md) covers the cast, tiles and palette budget. These are the implemented timings and strategies. The [playtest report](README.md) includes both complete input recordings, separate power builds and checkpoint results.

## Principles

Keep the arena small enough to see a threat at its entrance. A crystal lying behind a pack makes going back through the pack a choice. In Eugene Jarvis's account of designing *Robotron*, rescues gave players a reason to move toward danger and distinct enemies changed how a player could make space. Use those ideas here through pickups that refuel Nova, and through one foe that persists, one that leads, one that slows a crowd and one that commits. [Jarvis at GDC, reported by Game Informer](https://gameinformer.com/b/news/archive/2014/03/20/robotron-2084-creator-eugene-jarvis-breaks-down-the-arcade-classic)

*Vampire Survivors* couples auto-attack with route planning for XP and changes the threat mix on a schedule. The [creator interview](https://apps.apple.com/ee/iphone/story/id1743442113) and [Epic’s account of XP routing](https://store.epicgames.com/en-US/news/vampire-survivors-built-genre-autoshooter-bullet-heaven) explain why a player might leave gems and come back. Here a short return line can buy another blast. The four rank decisions stay tied to survival so the player can recover from a poor crystal run. A short hand-authored interval here has the job of a much longer wave there. The player should be able to learn when a door will open and also have a reason to play it differently with a second power.

The main risk is autopilot. A route around the outside should buy safety at the cost of crystals. The center should be useful for maneuvering and risky to occupy forever. A new power should change where the player tries to stand. Check idling, one-direction holds, square patrols and stationary Nova alongside the winning routes. A risky strategy that wins with a large score is a success. A stationary winner that also gets the biggest score needs tuning.

## Field, rules and scoring

- One 160 × 144 screen. Position is the center in pixels from the top left. Play between y8 and y135 with the top status row and bottom gauges reserved. No solid interior scenery. Donut starts at (80,72) with four hearts on each wave. Center limits are x8–152 and y16–128. Walking gives 11 pixels in eight ticks on an axis or eight per axis on a diagonal. One tick is a display refresh, about 59.73 Hz. Wave clocks use 60 ticks per nominal second.
- An A dash travels up to 32 pixels in eight ticks or 24 pixels on each diagonal axis, locks the direction, grants 16 ticks of protection and reloads in 64. B Nova gives 16 ticks of protection, does five damage in an expanding ring out to an effective radius of 44 and reloads in 240. Both buttons start ready. A fresh tap can wait for five more ticks. A fully blocked dash grants no protection or blast and costs no charge. Turn during the short return-arrow cue to escape. A glancing diagonal still slides along a wall. Contact costs a heart and grants 83 ticks of grace. An unprotected hit needs both axis distances under seven pixels and the sum under 11 for a small foe. For a boss those limits are 11 and 18. Tail and crown graze safely.
- Auto-cast seeks the nearest threat every 20 ticks within the three-spell pool. Each crystal cuts 12 ticks off Nova. The sixth refills it, readies the next cast and starts Surge. This halves the cast interval for 156 ticks in waves 1–7 and 96 ticks in waves 8–9. Another six refresh it. Walk within 11 pixels of a gem, or 23 while dashing. The shorter reach on foot leaves a real choice between turning back and staying clear. Drops last about 290 ticks, stack on one tile and restore the ground on collection or expiry.
- Six fixed sockets stay visible through chains. At five bright diamonds, spend B and collect the next gem to use B again. A full button spells DASH or NOVA from the first step. A press replaces its word with a recharge bar. A gold 2× signals double ordinary points. During a boss fight the bolt means faster casting. The multiplier by the boss health bar refers to damage. A link count shows a multi-kill for 36 ticks in the wave number’s place or next to the crystals during a duel.
- Survive the bell or defeat the boss. A lethal hit loses a tie. Before the boss, earn 30 per kill and 20 per crystal, doubled during Surge. Each extra enemy in a single blast pays another 20, then 40, then 60 and so on. Every clear pays 100 per remaining heart.
- On the lower entry call, freeze ordinary points and replace the field score with the boss name. A warning shows DODGE or the rush number. Stars show HIT X2 or HIT X3. BEHIND means the multiplier is on the far side. Pause retains the score. Drops still refuel Nova and accelerate casting. Chains and Mongo bites still count for achievements. Winning before the first star fades adds 4,500. Every expired star cuts the award by 500 down to 1,000. Pause to check the current award. The collection adds the award to the wave score on victory. A brake between rushes costs nothing.
- Store scores in packed decimal tens with a visible final zero, capped at 9,999,990. The four-digit crystal counter is separate from the six sockets.
- In the collection, A retries a loss or the finale and advances an ordinary clear. B returns to the map after 15 ticks free of B. Start opens Upgrades on any map or result. Select returns to the picker. Ignore a trailing turn or A for six ticks after a clear. Score, crystals, chain and Surge restart each wave. Only a clear can improve its saved best.
- [Upgrades](../arcade/Menu-review.md#upgrades) use the total of stage bests across all nine stages. One level costs one point. Equip one power. Fast Cast reduces the delay to 14 then 10 ticks. Mongo orbits at radius 20, bites for two damage with a 19-tick enemy cooldown and gains a Clockwork twin at level two. Dash Blast deals two at the landing point to radius 28, then four to radius 40. A full Nova takes precedence. The standalone game retains its cumulative checkpoints, session high and choices after waves 1, 2, 4 and 6.

## Cast and spawn rules

G is a two-hit Goblin Scavenger, B a one-hit Brindled Vespa, H a four-hit Tuskling Knight and J a three-hit Jikininki runner. The letters preserve the schedule notation. Speeds below are fractions of 256 pixels per tick on a stepping axis. G and H converge on the player, B leads a moving player by 16 pixels when in bounds. Once a J locks, stepping off the line is sufficient. Each live enemy occupies one 8 × 8 object. A new entrance needs at least 48 pixels from Donut on one axis. Enemies cannot spawn in a neighbor's space. Keep no more than 14 ordinary actors, five per row of pixels. Delay a blocked spawn. The boss occupies four objects. Reserve priority for live danger and player silhouettes, followed by telegraphs, companions, magic and optional sparks.

The perimeter circuit below uses screen pixels. Number gates from zero. A candidate takes the next position even when blocked, while the roster advances only after a successful ordinary admission. Seed one in Green Room and four in each other wave. The normal interval tightens at ten seconds remaining unless a special schedule takes over. Roster indices 0 and 1 modulo eight, plus 5 from wave two on, schedule a six-tick follow-up. Special formations can replace those intervals.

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

**20 seconds.** Four groups of floor marks surround a plum crest. Velvet curtains, lamps and tied cords frame the space. A single Goblin Scavenger enters at gate 2 on the left. Two spells show the automatic aim. The next arrivals spread out at gates 3, 4 and 5 when clear. The goblins pursue at 113/256, on a 32 then 22 tick interval. Walk a shallow hook to gather a pack. Dash back through the first crystal trail, or wait for several pursuers to converge before hitting B. Turn back for the sixth gem just after Nova to see the immediate refill. Stay alive at the bell, score a cluster bonus and bank the remaining hearts. Pick one power.

### 2 · Feeding Time

**24 seconds.** Troughs and hanging hooks anchor red feeding rails above and below the center. Gate 4 cycles B G B G / G B H G / B B G G / B H G G at 21 then 16 ticks. G/B/H speeds are 138/206/106. The two Knights block easy laps. In the last ten seconds, separate the paired wasps at slots 8 and 9 by 16 ticks. Move the short six-tick gap after the second wasp. Commit to a side, split the fast pair from the slow mass and turn to throw off their lead. A second strategy uses Nova at the meeting point. Turn back early for the crystal bonus. Survive the bell and pick a second power.

### 3 · Murder Dozer

**12 seconds, then defeat the 32-HP boss.** Cold steel idlers, striped plates and chewed tread marks frame a blue service grid. Gate 8 starts H B G G / G H B G / G B H G / B G H B. Intervals are 17 then 14 ticks. G/B/H speeds are 148/214/116. A heavy absorbs four bolt hits and can shut an escape path. Keep a lane open before the bell.

The Dozer enters opposite Donut at x8 or x152 and her current height. It approaches for 55 ticks and braces for 35. The alarm, exclamation point and flashing hull warn of the charge. It follows Donut with its aim until 16 ticks before launch. Sidestep when the flash holds steady. The Dozer travels straight to the wall at three major-axis steps per tick. The star opens 35 ticks of double damage. Dash back for an orbit bite or save Nova for the exposed hull. Later approaches last 45 ticks. Up to 25 reinforcements can enter.

### 4 · Loading Dock

**22 seconds.** Brass bumpers, deck seams and three cargo hatches on each side. The left bank begins open. Switch at 6, 12 and 18 seconds. Amber chevrons pulse twice with a bell starting 48 ticks in advance. Emit at x4 or x155 using y68,20,116,76 / 28,124,68,116 / 20,76,124,28 / 116,68,20,76. Cycle H G G B / G B H G / H B B G / G H G B. Try three arrivals at each reversal, resetting both sequences to index 0, 10 and 4 respectively. G/B/H step at 152/215/128. Faster Tusklings make the shelter behind a closed door temporary. Normal intervals are 17 then 14 ticks.

The first six seconds leave the center open. At 8, 14 and 20 seconds flash the service vents. After 36 ticks attempt H at (80,12) and (80,131), farther first. Try over a 15-tick window and drop blocked entrances. A crystal detour can refill Nova before the Knights arrive. Reverse through the last pack for a chain or sprint wide for space. Master the shutter cue, survive the bell and choose the third rank.

### 5 · Night Shift

**24 seconds.** Blue-black floor, two recessed service bays per wall and lamps across the upper edge. Gate 16 cycles H B G H / G H B G / B G H G / H B G H at 18 then 15 ticks, with G/B/H speeds 154/216/126.

At 4 and 10 seconds, try a three-hit J in the first slot for up to 59 ticks. It enters at x4 or 155, reading vertical motion 36 pixels ahead and snapping to a fixed cell center at y20–124. Two arrows pulse while it crouches for 36 ticks. At 16 and 19 seconds, lock the far entrance first. The bell and three arrows give 24 ticks of advance notice. Try that exact gate for up to 11 ticks and skip if blocked. The runner can be hit throughout its 18 visible crouch ticks and the entire sprint. It crosses at two pixels per tick and can pass through pursuers. An H/B pincer follows each successful arrival.

Stepping aside is usually enough. A player heading for a fresh crystal can dash through the charge. An early Nova can cancel a runner before it moves. The first two arrivals teach the cue. The final pair tests the return through a blocked lane. Survive the bell with enough hearts to earn the bonus. A continues to the Keeper.

### 6 · The Keeper

**12 seconds, then defeat the 64-HP boss.** A split shield separates bronze crenels. Fluted pillars bracket long floor shadows. Gate 20 cycles H G H G / G H B H twice at 18 then 15 ticks, G/B/H speeds 145/212/106. A single wasp interrupts each group of slower knights.

The Keeper enters across the field and faces the larger gap in x or y. He approaches for 60 ticks, then plants for 36. He tracks Donut until 11 ticks before launch, with extra time at close range. He then keeps his facing through a straight lunge of up to 20 ticks at three steps per tick and a 52-tick recovery.

The shield beside the bar indicates reduced damage. From the front, every three points of incoming damage deal one point. Fractions carry across attacks. The rear takes normal damage, doubled during recovery. Check Donut's side at the moment of impact for bolts, bites, Dash Blast and Nova. An arrow points to the starred opening during recovery and changes to 2× once she crosses behind. Later approaches last 45 ticks. Up to six reinforcements can enter.

### 7 · Pen Break

**26 seconds.** Sheared gates frame orange grates. Bent latches and paired claw marks identify opposing corners. Start at index 8 of the pen circuit below, alternating heavy diagonals. Cycle H G H G / G H H G / H G H G / H H G G at 20 then 18 ticks. G/B/H speeds are 164/218/148. Fewer starts leave room to dodge the faster pairs. At 6 and 20 seconds two H use a pincer. At 12.4 seconds a bell and three arrows mark the far wall. At 13 seconds send five B from that side at x12 or 147 through y16,32,48,64,80,96,112,128, keeping the circuit index and leaving nine ticks between the first four admissions and their followers.

Choose which diagonal to leave open. Nova can cut through the approaching flank immediately. Waiting for the Knights to join it can earn a longer chain but sacrifices an escape route. This is the first wave with the whole build. Survive to the bell for the heart bonus and continue.

### 8 · Last Call

**28 seconds.** Four floodlights, side marquees and corner speakers frame a plum ring. Use G/B/H speeds 176/222/156. The bell resets the four-member roster and wait every seven seconds, keeping the gate index. The first lull lasts 36 ticks. Subsequent previews pause ordinary admissions for their full 36 ticks. The first three sections use 15-tick base spacing with packet accents, tightening to 14 in the last ten seconds.

| Elapsed | Entrances | Decision |
| --- | --- | --- |
| 0–7 s | Regular circuit from gate 28. G H G H. | Group a pack and leave a trail for the return. |
| 7–14 s | Regular circuit H B H H with a J and H/B pincer at 7, 10 and 12 seconds. | Step off the locked lane before trying to grab a crystal. |
| 14–21 s | Side circuit H G H H, marked H pairs at 14 and 17 seconds. | Let a heavy cluster form for a large blast or clear the nearer side. |
| 21–28 s | Flight circuit B H B H at 6, 6, 6 and 31 ticks, with marked B pairs at 21 and 24 seconds. | Leave the current heading before the wasps cut it off. Use the gap to collect. |

At 14, 17, 21 and 24 seconds send the marked pair instead of a normal packet. Start a bell and three arrows 36 ticks beforehand. Freeze the far wall (x12 or 147) and the player’s half (y36 or 108). Build three double drops from center to flank over 20 ticks. Left lanes use x76, 52 and 28. Right lanes use x84, 108 and 132. A whole lane gives a refill. Each member enters 16 pixels above or below the trail, 12 ticks apart when clear. A blocked admission can expire within the 28-tick window. Cut through for another Nova or spend the gap crossing the opposite half.

### 9 · Championship

**12 seconds, then defeat the 88-HP champion.** A trophy, checked pennants and laurels frame a royal arena. Gate 0 reprises H B G G / B G H B / G B H G / B H G H at 17 then 15 ticks, G/B/H speeds 148/215/104. H/B pincers arrive at 2, 5 and 9 seconds. Clear a side and save Nova for the gold star.

The Champion approaches for 55 ticks, then braces. Each warning has its own alarm, numbered HUD cue and one, two or three stripes on the visor badge. There is no target or floor line. The boss commits near the end of the warning. The heading stays fixed from then until the wall. As in the Keeper fight, if Donut is within 36 pixels on both axes during the final 16 ticks, the boss commits early to allow a sidestep.

| Rush | Warning | Aim fixed before launch | Steps per tick | What to do |
| --- | ---: | ---: | ---: | --- |
| 1 | 35 ticks | 6 ticks | 3 | Sidestep the direct charge. It leaves up to three crystals. |
| 2 | 30 ticks | 6 ticks | 4 | Break the predicted path. Try reversing or cutting in from the edge. |
| 3 | 26 ticks | 4 ticks | 5 | Dodge a fresh direct charge. Save a dash if the return lane is tight. |

After the second impact, add the third rush if the Champion has **less than 44 of 88 HP**. Once a star opens it lasts the full 54 ticks unless the fight ends. An attack that takes the boss below half during the star adds a third rush to the next sequence. Each intermediate impact has a 10-tick brake before the next warning. The shield stays up from the first brace through the last rush. It blocks automatic bolts. Nova, Mongo and Dash Blast still hit. The final crash opens the visor for **triple damage** from every attack. The gold star and red 3× mark the opening.

The second rush leads Donut by approximately three eighths of the major-axis gap plus nine pixels, reduced by one quarter per axis on a diagonal. It uses the active dash heading or the direction held at commitment. A stationary player is targeted in place. A cardinal run parallel to a wall within eight pixels of the edge can carry the prediction around the next corner. Donut can dodge by changing course after commitment.

Later approaches last 45 ticks. After the first star, signal a far-side lane for 36 ticks. Try one heavy followed by a wasp six ticks later, in the same formation as Last Call. After the second star, try one wasp. The warning commits to the wall and half. Cancel unfilled positions at the first brace. Reinforcements only enter during approach. Defeat the Champion to collect the remaining boss bonus and the heart award. In the collection, A retries the finale and B returns to the map. In the standalone game A starts a new run.

## Additional circuits

Cells are pixel centers, traversed cyclically. The side and flight sequences inherit the number of gate attempts already made, modulo 16.

| Circuit | 0–7 | 8–15 |
| --- | --- | --- |
| Pen | 12,12 · 147,131 · 4,28 · 155,115 · 12,131 · 147,12 · 4,115 · 155,28 | 139,131 · 20,12 · 155,123 · 4,20 · 139,12 · 20,131 · 155,20 · 4,123 |
| Side | 48,12 · 112,131 · 4,68 · 155,76 · 80,12 · 80,131 · 4,44 · 155,100 | 112,12 · 48,131 · 155,60 · 4,84 · 68,12 · 92,131 · 155,36 · 4,108 |
| Flight | 4,60 · 80,12 · 155,60 · 80,131 · 4,36 · 155,108 · 4,108 · 155,36 | 155,52 · 4,92 · 155,68 · 4,76 · 60,131 · 100,12 · 100,131 · 60,12 |
