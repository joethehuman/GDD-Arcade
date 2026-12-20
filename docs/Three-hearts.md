# Three hearts · Balance review

Each stage starts with three hearts and zero stage points. Taking a hit spends one. Losing the last one ends the attempt in all three games. A retries from the start, including both Magic rooms and all Court waves before a boss. The [shared palette](../art/interface.py) supplies the red hearts in the first three cells, gold buttons, cream actions and ice progress counts. The [HUD guide](../arcade/Interface.md#during-play) shows the layout. Each map now has nine stages. [Magic](Nine-stages.md) pairs its eighteen rooms.

There is no opening lesson or live advice. Traps change color, linked groups wear stars, a diving deck sinks and bosses signal their attacks on the field. Pause still shows the score. Court keeps its optional control reference.

## Princess Puddle Jumper

One set of hearts covers Carl, Mongo and Donut. Every miss costs one heart and discards the failed climb and clean bonus. With hearts left, the 16-frame impact returns Donut to the original dock with both clocks reset. Completed rescues and their points survive within that attempt. A retry after the third miss and Restart Stage both begin at 0/3 with fresh bonuses.

The [crossing clocks](../crossing/Boards.md) run 18, 17, 16, 15, 14, 13, 12, 11 and 11 seconds. The opening boards ask for a decision sooner. More space between Drek packs and a different train phase make the middle crossings less brittle. Stage 7 offers a change of pace on the water. Stage 8 combines moving traffic with three transfers. Stage 9 starts with three lanes of opposing traffic before a safe bank, a diving pontoon and a westbound plank. It keeps the same clock as Stage 8 so the far gate remains a viable first choice.

The [straight crossing check](../crossing/playtest.py) reads the actual collision data. It counts possible starting frames in a full traffic cycle for a player who holds Up or taps every 24 frames. Stage 6 measures the last three lanes in each exit column. The [whole crossing](../crossing/Boards.md#checking-the-clocks) also accounts for reaching the slow lane and lining up without a safe bank. Stage 9 measures all ten columns leading to its bank. Each column in a row gave the same counts.

| Traffic stretch | Held Up | Even taps |
| --- | ---: | ---: |
| Stage 6 finish on `6003b97` | 41 of 320 | 0 of 320 |
| Stage 6 finish now | 61 of 288 | 15 of 288 |
| Stage 9 opening now | 59 of 704 | 10 of 704 |

The counts describe when a route opens. They cannot predict how often players will recognize it. A player can wait, change pace or sidestep. The separate [timing model](../crossing/timing.py) leaves two extra pixels of clearance and checks eight rhythms.

## Magic Missile Mayhem

Any number of pounces can clear a room. The single-pounce bonus remains 500. The stars and the burst now use the same slightly wider link, up to 52 pixels apart horizontally and 34 vertically, with a combined limit of 64. The old limits were 48, 32 and 60.

Enemies move faster in Furnace and Feed Run. Seals hold longer in several crowded and split rooms. The Masquerade gives 176 steps to connect its traps. Best in Show cuts that to 144 and has the shortest gaps between storms. The [room table](../magic/Rooms.md#stage-pressure) lists each setting.

The [controller routes](../magic/check.py) clear all eighteen rooms without damage in two ways, once with one pounce per room and once with 102 separate pops. In [Feed Run](../magic/Feed%20Run.md), 15 consecutive waits from 29 through 43 frames worked for the same four-foe setup. Other approaches have different timing.

## Royal Court Chaos

The top row shows which wave is running. SURVIVE counts seconds, DEFEAT counts enemies left and HUNT pairs a gold crown with the remaining targets. The boss gets the same space for its name and health bar. The score appears during breaks and pause.

A red heart can take the place of a crystal while Donut is hurt. It heals one heart and pays out the full stack of crystals, including charge. A fresh opportunity opens in wave 1, then in waves 3 and 5 from Stage 4 onward. An unused opportunity carries forward. A wave can offer one heart, which normally lasts about eight seconds or until the next wave. There is one extra chance in each of the Keeper, Champion and VRAH fights. The [scheduled heals](../survival/Waves.md#stage-routes) still apply.

Green Room brings its first crowd in faster. The Keeper has four reinforcements and a full second of recovery. Its frontal shield blocks half the incoming damage. Mongo reaches a little farther and bites sooner. Dash Blast protects the landing for four extra ticks. Royal Guard still has four crowns. Each crown gets up to eight escorts. The longer pause before the next escort gives Donut time to reach a heart. Feeding Frenzy and Last Call lead into the Champion in Stage 8. Both final stages restore a missing heart after Waves 2 and 5. In Stage 9, VRAH drops crystals at each starred opening. One can be a heart.

The old fourth heart's 100 points move to the stage award, now 1,100. The full-health score stays the same. The 500 for zero hits still requires a clean run. Healing to full qualifies for Velvet Rope from Stage 3 onward. A previous 3/4 record shows 2/3 and a previous 4/4 keeps the trophy. Reading either leaves the original save intact.

## Verification and play review

The 512 KiB collection has SHA-256 `26af7a0f2ad6114fa05292e871a2ad47ce1aa1330e36d843c78330833da0e9c9`. Use the [project build environment](../README.md#build-and-verify) and disposable saves.

- `make -j1 check-colors check-menus` checks the rendered colors, all 27 stages and 18 Magic rooms, 27 lit gates, 18 trophies, input release, pause, retry and save recovery.
- `make -j1 check-court` checks all 33 waves, four bosses, six favors, heart pickups and expiry, previous full-health records and the score breakdown.
- [Party order](../crossing/check_party.py) covers all 54 stage and gate orders, 108 partial boards and nine earlier save slots. [Dive tests](../crossing/dive_test.py) exercise escape and failure at the disappearing deck.
- [Magic pressure](../magic/pressure.py) compares the stars with the actual trapped groups. [Court visibility](../survival/oam_check.py) checks sprites, objectives, hearts and attack indicators during two runs.

See the [late Court play review](Book5-review.md#royal-court-chaos) for the measured damage and boss entries. The remaining judgment is how the game feels in hand. Compare Iron Tangle and River Palace with the same gate order, try Feed Run and the final two Magic rooms, and compare the Keeper with Championship from Royal Guard onward. Hardware timing, sound and controls still need a physical playthrough.
