# Dungeon Crossing review

## Revision

The tested gameplay revision is `bef3d057b4b97bb8e63578b14a688c373631eac6` on `arcade/crossing-9`. The direct-boot file is `build/dungeon-crossing.gbc`. Its SHA-256 is `e1d6595f78a8abe220f13f2c4e18c2c1e32208041abac3144029322e4798f56d`.

The development setup used RGBDS 1.0.4, Aseprite 1.3.18.6-dev, Python 3.13.12, Pillow 12.3.0, NumPy 2.5.5 and PyBoy 2.7.0. The collection has its own boot path, ROM header and test record. This report covers the game module and direct-boot ROM. No hardware or battery-backed storage was used.

## How the crossings felt

**Keep all nine for a handheld playtest.** The strongest moments came from changing a target while moving. Missing the central arch on the Over City gondola can turn into a useful ride to the left, and the final plank can rescue a run that looked lost on the previous deck. Earning a better score by taking a closer line gives a reason to try the same board again. The middle rail sprint is a welcome change after the slow transfers.

The main risk is the last third. Three water boards in a row ask for more patience than the opening. The Fortress first presents the most difficult visual judgment, even though it has two safe observation banks. A small error at the edge of the mint strip can feel like a landing should have worked. The short plank and the outgoing edge deserve the first physical checks. An ordinary missed landing has an immediate A retry and keeps prior gates. A careful player can still clear by waiting out the difficult deck.

### Separate controller and visual passes

The following decisions came from stepping real emulator frames, picking inputs by eye and observing the result. The development and coordinating agents did this separately. Neither had the reaction-time constraint of a human using a handheld. The controlled routes described later exercised the ROM under a much wider set of conditions.

| Board | Observed decision and result |
| --- | --- |
| Hatchery | Rushing clipped the lower goblin. Waiting then holding through the broad opening banked 330 at center. |
| Freight | Three failed approaches from 72. Shifting to 56 and taking a short ride put 300 on the center gate. |
| Pens | From 88, waiting for the stampede then transferring across both decks reached the middle for 340. |
| City | A short wait before the street and a longer gondola ride earned 350. A second reviewer salvaged a missed center by riding left. |
| Platform | An early push hit a train tail. After a retry and two adjustments, waiting for the upper pair earned 290 at the left. |
| Tangle | The top handcar caught the first rush. Going left early and waiting on the central bank earned 330. |
| Fortress | Staging on both banks gave enough time to plan the rightward crate and the return to center for 310. Another reviewer reported 17 misses across the three gates before the last alignment changes. |
| Akula | A fin caught the first run. A different delay in the same column set up the three transfers and 360 at right. |
| Regatta | A crab and then the submarine ended the first two climbs. A later launch and a transfer between the two westbound rides earned 330 at center. |

The independent endgame route took 17, 9 and 10 losses on the final three boards and finished on 9,680. Those reactions motivated the clarity changes below. They do not demonstrate how long a new player will take.

### Changes after looking and listening

1. The [four-board trial](Expansion.md) showed an opening fence competing with the rear pose, and a train tail that was too easy to follow. Calmed the pen colors, marked the rear lamp, kept an unbroken handcar link and preserved two full waiting banks on the first board.
2. Closed the old internal gap between paired bodies with painted dust or water. The designated external opening remains legal. Made the short wooden plank look less like another cargo container and added a trailing wake to directional watercraft.
3. Added an inset at the initial square, a pale alignment tip above Donut, warning bubbles and falling end caps on the pontoon, and short bank prompts. Kept the original Donut art. Rechecked the opening and occupied lanes at 160×144, at integer zoom and in motion. Also inspected the silhouette of three representative boards in grayscale.
4. Compared two recorded versions of the plucked score. Kept the gentler attack and let it recede during movement. Made the final card count all 27 gates and gave the last rescue its own cadence. A later review found that the aim indicator suppressed the two precision sparkles. Restored them only on quiet, stationary landings. They disappear on the next hop or an urgent warning.
5. A separate stepped run needed 11 retries on Pens. Brought the two boars four pixels closer on each side and drew a denser two-frame plume. The opening for a held-Up launch at x72 grew from 97 to 140 of 1,024 possible starts. The shortest successful interval grew from 8 to 12 ticks. The pace and center of the pair stayed fixed. A stronger wake separates the fins. Text on Freight and Fortress now teaches the first ride or immersion even during a score flash. The clean run checks all three prompts against the displayed map for 154, 61 and 66 frames respectively.

## Exact-ROM checks

The [test commands](README.md) generate the events, button durations, images, timing report and controller results. The demonstrator reads the real lane state to choose inputs. It never places the actor, changes the clock or opens a gate by writing memory. It replays the resulting inputs from a second cold boot.

| Board | First sample | Card sample | Cumulative score | Latest active LY | Latest LY including setup | Most objects / line |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Hatchery | 150 | 899 | 1,150 | 62 | 106 | 8 / 5 |
| Freight | 1,084 | 2,195 | 2,270 | 62 | 127 | 8 / 5 |
| Pens | 2,380 | 3,373 | 3,400 | 66 | 132 | 9 / 5 |
| City | 3,558 | 4,936 | 4,460 | 62 | 127 | 9 / 5 |
| Platform | 5,121 | 6,040 | 5,580 | 62 | 128 | 10 / 5 |
| Tangle | 6,225 | 7,069 | 6,750 | 67 | 133 | 11 / 5 |
| Fortress | 7,254 | 8,548 | 7,860 | 63 | 127 | 11 / 5 |
| Akula | 8,733 | 9,871 | 9,040 | 67 | 132 | 9 / 5 |
| Regatta | 10,056 | 11,384 | 10,200 | 69 | 132 | 11 / 7 |

The clean tape takes 11,524 frames including the last hold. It chooses center, left, right each time. The sampled event numbers identify the native shots. The first active climb and the new board's loading frame are measured separately. The last column reports the largest visible total and largest number intersecting a single scanline. The monitoring pass starts on emulator frame 85.

- **Completion and retry.** Six additional cold routes exercised all gate orders after deliberate crashes, splashes and carries off the screen. Retries preserved already lit gates and banked score. A further 54 cold runs covered every order at offsets 0, 1, 7, 13, 29, 56, 97, 151 and 221 ticks with varied waits before individual climbs. All 486 boards and 1,458 rescues passed in 623,373 frames. Scores ranged from 10,050 to 10,340. Each card accepted a one-frame A during prefetch.
- **Repeat play.** One 305,248-frame session finished 32 consecutive rounds without resetting, changing gate order and cycling every phase offset. It preserved a best of 10,590 and wrapped to the original opening with a fresh score. The game counter advanced by the expected number of ticks across each button interval.
- **Contact and warning.** Compared the compiled contact table and visible hull at 515,304 combinations. Checked single taps, buffered turns, held movement, stop on boarding, pause and retreat without repeated score. A simple held-Up approach from the tested starts failed three times on each board. That small sample does not rule out an occasional lucky opening. The train lamp appeared through the last 28 or 29 ticks before entry. The clean tape verified 2,126 frames with the aiming point and 544 with precision glints.
- **Dives.** Used real inputs to board the tagged deck, pause inside the warning for 41 ticks, then either ride it down or escape on the last dry tick. Tested both outcomes on both boards. Warning durations on the chosen approaches were 40 and 38 active ticks. Failure showed the right cause and a working retry. The busiest loss frame reached eight objects on a line.
- **Score.** An isolated fixture set only the two score counters. A legal rescue took 99,990 to 100,360. A second fixture saturated at 9,999,990. Both checked the displayed digits, miss and retry. This fixture never contributes to the completion evidence.
- **Music.** Heard the effects and backing through captured emulator output. Then allowed each of the nine tunes to repeat on the starting bank. They take 1,248–1,728 active ticks per 12-bar phrase. More than half the parked buffers were quiet on every board. Pause silenced the wave channel and froze the phrase. A collision cut the tune, let the miss decay and resumed the tune on retry. The quieter speaker of a physical unit still needs a listening pass.

### What the model adds

The ROM-derived model tests 27,048,960 combinations of column, time and replay offset across 22 consecutive lane groups. This is a count of evaluated starts inside the model. It uses every tick in each local cycle, ten columns and 32 offsets. It does not represent millions of full emulator runs.

On dry stretches it checks eight repeat and tap rhythms, including every occupied tick from landing to departure. Every column and offset also had a route with the **same rhythm for five consecutive launch ticks**, allowing a two-tick error in either direction. The longest wait to the middle of such a window was 142 ticks with an optional sidestep. Staying in the same column could take 314 ticks at Freight. In the final three lanes of the Tangle, the matching straight maximum was 178. There the target column matters even if a neighboring gap opens sooner.

For rides the model propagates legal transfers backward from the target and includes time to walk to the launch column. It requires at least 12 ticks on every ride, avoids the entire diving deck, leaves two extra pixels for the paws and aims within five of the gate. The longest delay to begin a working route from any safe column was 155 ticks, on the far side of the first floating crate board. [Board details](Boards.md) give the other measurements. A guaranteed opportunity is useful only if the player sees it.

## Module budget

The solo ROM occupies 524,288 bytes after padding. It uses MBC5 with cartridge type `$19`, CGB-only flag `$C0` and no external RAM. Its boot and header use 684 fixed bytes. The game module uses **90,651 linked switchable bytes** across its reserved banks. Bank 3 contains 6,257 bytes of game code and embedded data plus 311 bytes of palette, name and signal tables. Bank 6 contains 1,536 bytes of static tile data. The remaining 82,547 bytes are the board sections below. Linker gaps and padding stay outside these totals.

| ROM bank | Board | Linked bytes | Lane profiles | VRAM 0 tiles including 96 shared | VRAM 1 tiles | Unused pattern slots |
| ---: | --- | ---: | ---: | ---: | ---: | ---: |
| 16 | Hatchery | 6,011 | 3 | 137 | 112 | 263 |
| 17 | Freight | 8,859 | 4 | 200 | 179 | 133 |
| 18 | Pens | 11,179 | 5 | 240 | 236 | 36 |
| 19 | City | 8,523 | 4 | 208 | 150 | 154 |
| 20 | Platform | 7,387 | 4 | 130 | 157 | 225 |
| 21 | Tangle | 9,515 | 5 | 237 | 135 | 140 |
| 22 | Fortress | 8,731 | 4 | 204 | 167 | 141 |
| 23 | Akula | 11,147 | 5 | 245 | 229 | 38 |
| 24 | Regatta | 11,195 | 5 | 249 | 228 | 35 |

- **Bank layout.** In each board bank the contact tables start at `$4000`, five palettes at `$4500`, gates, lane records and maps at `$4528`, strip phases at `$4A00`, first patterns at `$5400` and second patterns at `$6000`. Only the fixed dispatcher changes banks. A lane record holds kind, position, fraction, signed speed, repeat pitch, image page, last displacement and contact page. The compiler tries up to 1,024 splits to fit the upper and lower tile rows. Keep the current five-profile and five-ramp limits in mind when revising art.
- **Working memory.** Donut, input, game state and the 160-byte OAM shadow occupy the first 215 bytes. Gates and lane records add 67. Two prepared 576-byte maps, five 256-byte contact pages and 40 palette bytes bring live WRAM0 data to 2,754 bytes. Alignment holes add 358, ending at `$CC28`. There are 728 bytes before the reserved 256-byte stack at `$CF00`. Crossing uses no WRAMX game storage. HRAM reserves 16 bytes for the transfer routine in addition to the shared session.
- **Video.** The two 256-entry pattern sets and one 576-byte map per VRAM bank fit the current unsigned tile addressing. Three fixed background palettes and five variable ones fill the eight available. Traffic and rides use background rows. Four actor objects, one aim or shadow, three Mongo markers, two effects and four shared signal or bubble objects reserve 14 of 40. Leave the display's ten-per-line limit intact. Artwork growth is most constrained on Pens, Akula and Regatta.
- **Cadence.** Input starts around LY 24. On the clean tape, active work finished by 69 and even setup finished by 133 before line 144. No monitored logic frames were skipped. All prepared map, attribute and object transfers matched their displayed bytes. The 72 card preload steps were checked against the exact bank bytes, including the return to Hatchery. The old board uses only static patterns on its card. The contact buffer stages seven pattern chunks followed by a final contact and palette load.
- **DMA caveat.** PyBoy reported upload end at LY 146 for map and pattern transfers and 147 for palette transfers. Budget separately for the [hardware halt during GDMA](https://github.com/gbdev/pandocs/blob/master/src/CGB_Registers.md#transfer-timings). The 72 map blocks add 2,304 dots at normal speed. Adding that to a conservative three-line allowance gives 3,672 of 4,560 VBlank dots. The largest pattern chunk transfers 64 blocks instead. Use the integration report's bus timing for the combined build and confirm on the physical display.

## Next polish

1. On the Chromatic, watch a new player approach the first floating crate and the Fortress warning without advice. Check whether the pale tip and changing ends make the legal edge clear. If repeated losses still look inexplicable, address the exact landing cue first.
2. Compare the short plank, long cargo and large pontoon against the original Donut pose under real lighting. The late venues could use stronger differences in their static architecture. Preserve the flat lip, usable width and blank water between decks.
3. Listen to the final flourish, approaching edge and descending bubbles through the handheld speaker. Confirm quiet viewing between jumps. Preserve the short restart and direct replay before adding more presentation.
