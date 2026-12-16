# Royal Court Chaos after the cartridge trial

The [controls and two complete recordings](README.md), [encounters](Waves.md) and [sprite sheets](Art.md) describe the current review. The local review folder also has the nine-wave replay, press comparisons and counts for both the release and the revision. These are emulated controller runs. They establish what is possible and where timing matters. A person's first try is still an open question.

## What changed

- **The opening.** A lone scavenger enters on the left. Before the crowd arrives, the violet shot can be seen leaving Donut without a button press. Gold is the same shot during Surge. A and B start full. The words DASH and NOVA give way to growing bars. The rightmost six diamonds feed B. Picking up six is a refill, never the first license to cast.
- **The wall.** A press while facing squarely out of the room could give protection and a free landing blast without moving. Repeating that could win two of the hardest waves. In an earlier isolated comparison at the wall, removing only the landing blast took 57 wins in 60 to 10. Suppressing the added protection alone still left 56. The game now checks whether any component of the intended motion can move. On a blocked attempt, the turn arrow lasts for the original input buffer. Letting a diagonal skim a wall keeps its normal speed. A legitimate dash into a wall still lands and can explode.
- **The room.** The Dock’s doors still reverse on cue. A Knight from a side door closes faster. In the pens, fewer starts give the faster pairs room. Last Call puts one Knight in the first pack and spaces the later heavies. Six reinforcements at most after the Keeper arrives leave time to cross the shield line.
- **The duel.** A low call, a name in the frozen score slot and a fresh gauge announce the boss. The star answers the lock. The Keeper earns double damage only behind him. The Champion has 88 health, a second marked shield and a 54-tick opportunity for triple damage. On the two clean finishes the star opened twice. The new meter rounds up to keep even one point visible. Pause still shows the points and current boss bonus.
- **The cast.** Green knotted sack, lavender striped wings, coral tusks and a long-armed, capped janitor. The Dozer has a driver and front wheel. The Champion has teeth, blue tracks and a crown. A plumed guard carries the shield. Short blue cuts mark Dash Blast, the larger violet circle marks Nova and the mechanical crest distinguishes Mongo’s clockwork double. Ground gems and HUD sockets have separate cuts.

## Tests on the collection

Each build is a legal rank allocation available at that wave. There are 48 such entries. The tests started the matching wave through the map using disposable test progress. Each comparison used the same input policy and initial build on RC1 and the revision. A win is survival to the bell, or actual defeat of the boss. Partial scores on deaths do not count. Use these comparisons to assess the rules. They do not estimate a player's chance of success.

| Wave | No directions, RC1 | No directions, now | Square and taps, now | Slower steering | Quicker steering |
| --- | ---: | ---: | ---: | ---: | ---: |
| Green Room | 18/20 | 2/20 | 8/10 | 12/12 | 12/12 |
| Feeding Time | 13/60 | 1/60 | 29/30 | 36/36 | 36/36 |
| Murder Dozer | 10/120 | 0/120 | 40/60 | 43/72 | 51/72 |
| Loading Dock | 41/120 | 0/120 | 38/60 | 52/72 | 59/72 |
| Night Shift | 56/140 | 6/140 | 47/70 | 65/84 | 78/84 |
| The Keeper | 18/140 | 0/140 | 31/70 | 33/84 | 53/84 |
| Pen Break | 119/120 | 7/120 | 28/60 | 32/72 | 55/72 |
| Last Call | 115/120 | 0/120 | 29/60 | 23/72 | 42/72 |
| Championship | 17/120 | 1/120 | 28/60 | 36/72 | 56/72 |

- No directions means paired or staggered one-tick A/B presses at ten fixed intervals. The initial facing can still move Donut with A. A separate 96 irregular timing trials per wave, with three-tick presses on one build, gave 0/96 on each of 7 and 8, previously 96 and 95. Walking or dashing toward four walls then trying different button combinations gave 0/240 across those two waves. Eight approach directions with held and released steering were checked separately.
- Squares use both directions of rotation and five turn periods with taps every 12 ticks. Holding the buttons gives a single cast and dash. Even unresponsive laps have a chance, particularly on Feeding Time. The seven successful no-steer patterns on Pen Break used two Fast Cast ranks and two Mongo ranks. Their mean score was 3,904 compared with 10,195 on a steering policy across all Pen Break builds.
- The last two columns read visible object positions, floor signs and ability badges. They turn roughly every 34 or 24 ticks with 10 or 6 ticks of reaction delay respectively, and can miss a turn or button. They never inspect a future position or read HP from the actors. Each uses 12 seeds per build. Both had an easier fifth, a pronounced test at the Keeper and another climb to Last Call. The ninth opens up into a longer duel. The slower-policy wins together averaged 13.54 seconds *after* the Championship bell, up from 10.32 on RC1.
- A much more precise controller choosing open lines roughly every 20 ticks without a reaction delay won all 192 trials. A collector that instead ran at the closest drop won only 12/24 on the Dock, 16/28 on the Keeper and 15/24 on Championship. Wandering without buttons cleared 1/24 on Last Call. A planned input sequence with just its buttons removed lost all nine legs. Delaying every press at once while leaving turns fixed measures the sensitivity of an entire route.
- A second pass compared quicker automatic fire, extra bite reach and a wider landing burst in disposable prototypes. Quicker shots helped the slowest close build but brought no-steer opening wins back to 11 or 19 of 20. More bite reach put the strongest Pen Break build back at 18/20. An extra ring step gave mixed results. Keep the pronounced difference between a forgiving Fast Cast start and an aggressive double-Mongo, double-Blast finish. The latter scored the highest average on 7 and 8 under precise steering and struggled when chasing drops blindly. Every build remains playable. Start on the map lets the player redistribute ranks.

## Regression coverage

- Two separate collection replays from zero progress matched every result image and returned to the picker at 82,060 and 84,110. Starting with the second line and beating wave 3 with Mongo and Dash Blast adds 1,050 to reach 85,160. The distinct direct-game totals and controller frames are in the [recording table](README.md).
- On the first collection route a second instrumented replay matched the screen and actor slots over 11,982 frames. It counted 817 arrivals, including admissions that reused a slot between display samples. As played there were 378 Goblin Scavengers, 194 Vespas, 238 Knights and 7 Jikininki, plus the three bosses. These are **one route's** counts. Position and speed change arrivals.
- The direct test code monitors visible objects at the post-transfer boundary. On two routes it checked 25,235 live updates, 3,954 chain displays and 534 of those with five populated sockets. Peak 40 objects, ten on one line. Ordinary hits on the planned run had displayed contact. All three shutter changes, both Champion shield states and eight corner reversals passed. Fresh pickups, both buttons, blocked taps, five-tick redirections, expiry at six, inward turns, glancing slides and the sixth pickup were exercised in [button_check.py](button_check.py). A separate arithmetic fixture sets up boundary numbers in RAM. It never supplies a gameplay score.
- The optional direct campaign test covered every late distribution through seven cold starts, scoring 84,040 to 86,280. The replay trials use input only. The comparative experiments branch at wave entry. A ten-object row can still hide an optional glint. Watch a rush in the bottom corners, the first successful spend at five diamonds and the Keeper's star before choosing the final balance.

