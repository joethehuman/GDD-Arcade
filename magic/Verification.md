# Magic Missile Mayhem · Local review

## Book 5 finale

The [finale notes](Book5.md) describe the new rooms, reference sources and shared files. In the [project environment](../README.md#build-and-verify) run these checks from the checkout root.

```sh
make -j1 arcade magic survival crossing arcade-report arcade-inventory
make -j1 check-magic check-colors
python magic/check_finale.py
python magic/pressure.py
```

[The collection check](check_finale.py) starts from disposable per-room records and checks the rendered map labels, room names, pauses, break, clears, trophy and gallery changes in VRAM. It boots the earned paired save again, clears The Masquerade on one heart, enters Best in Show on two, loses with 7,010 provisional points and retries with A. Room 1 returns with three hearts, zero points, 40 seconds, no chain or buffered action and the saved 27,160 intact.

| Room | One pounce | Separate catches, meter reset | Warning | Local tiles |
| --- | ---: | ---: | ---: | ---: |
| Hump Town | 13,580 | 980 | 43 | 42 |
| Trophy Hall | 7,170 | 900 | 41 | 34 |
| The Masquerade | 13,580 | 980 | 39 | 82 |
| Best in Show | 13,580 | 980 | 36 | 100 |

The scores above are additions per room. Both routes kept all three hearts. The two independent climbs in [pressure.py](pressure.py) also cleared Best in Show in seven distinct pounces before the meter expired. One intercepted the Jikininki high, the other after the drop. The original campaign still pays 130,820 for 18 sweeps and 15,710 for 102 individual catches.

In the collection runs the peak was 36 objects, 10 on one line and logic through line 116. The gallery uses 228 background patterns including the 128 shared ones and both poses. All 256 object patterns are still assigned. In a separate instrumented pass, the last field display write finished by line 152 in both builds. The gallery writes replace 12 tile IDs per cue. The longer paintings load behind the previous card or crown before play starts.

**Play judgment.** The high Vespa and the drop from the right still reward a deliberate setup. A player can split the room into two shorter climbs and ignore the sweep bonus. A late jump on the final knight can break a seven-hit chain. The sweep is optional. Check visibility under a thumb, the gold stripe through the upper boxes and the balance of the waltz, strike and chain on the handheld speaker. These results are from emulation.

## Nine-stage review

The [paired stage checks](../docs/Nine-stages.md) use the collection ROM. The two direct controller runs through all 18 rooms still score 130,820 with one pounce per room and 15,710 with 102 separate landings. [The HUD check](check.py) follows both the stage and room number on each entry. The collection also checks that only the second room publishes a record. Losing there returns A to Room 1 and clears both rooms’ provisional scores and skills. The archived room-only retries below predate this rule.

Earlier reviews retain the original room names and measurements. Room 17 is now The Masquerade.

## Archive · Challenge review · December 17

The direct image tested with PyBoy 2.7.0 has SHA-256 `4b68a848bc1873197239b22a3361eda5bcb86de8ce29e75ddc3ec048ebede80d`. Both controller runs below start from power on, clear all 18 stages and finish every stage with three hearts.

| Route | Landings | Score | Frames including cards | Peak objects / row | Latest sampled LY |
| --- | ---: | ---: | ---: | ---: | ---: |
| One pounce per stage | 18 | 130,820 | 6,696 | 36 / 10 | 98 |
| One foe at a time with a break between chains | 102 | 15,710 | 15,104 | 32 / 10 | 75 |

The pressure check also cleared the finale from both sides with seven separate landings, tried four fixed input patterns per stage and tested guarded approaches. Of those patterns, only repeated short hops cleared a stage (stage 4). The collection check covers the gold mark, its fixed position after movement, the red hit, sidestepping, pausing, the original scenery after the bolt and a clean retry. In stage 7, ten sidesteps verify that the full warning persists when the bonus expires and the quiet interval halves. These are emulator measurements. Human difficulty and handheld visibility need a playtest.

## Archive · Earlier cartridge trial

The control, link, and actor changes are in [Rooms](Rooms.md). The commands and the separation of direct scores from stage records are in the [game guide](README.md). The [art inventory](Art.md) describes the current packing. This check used PyBoy 2.7.0 and the direct image with SHA-256 `9fa9c1512edb725d222df2c0b94ef4b93f408cbda4dff714fc910e8776923b0d`. Rebuild before replaying any trace. The collection has a different image and card timing.

| Direct power-on run | Landing rule | Points | Frames including cards | Peak objects / row | Latest sampled LY |
| --- | --- | ---: | ---: | --- | ---: |
| Burst | One landing per room | 130,820 | 6,748 | 36 / 10 | 98 |
| Isolated | Every foe separately, wait out each chain | 15,640 | 15,188 | 34 / 10 | 78 |
| Repeated inputs | Four patterns from each room start | varies | 48,661 | 36 / 10 | 89 |

- All 18 rooms finish with full hearts on both complete routes. The 102 targets are 42 scavengers, 25 patrolling knights, one sentry, 21 Vespas and 13 Jikininki. In Hump Town and Best in Show, the last catch can join the traveling burst. Other runs clear each enemy individually. Each approach preserves the high Vespa catch in Backstage where applicable.
- The direct pressure test separately reads the complete groups at the frame boundary. It checks the moving stars, crowded score labels, casting under wings, 52 A lengths and two recovery drops. Test each shelf with a recent catch. Hold A for 1–8 steps below a 24 px shelf or 1–11 below a 32 px shelf to pop and stay low. Holding 9 or 12 respectively climbs in those setups. Time still matters once an orb rises. Down from the shelf can save a miss. The release after a pop rises 3 px above the top of the orb. Holding can rise another 34 px from the same spot.
- Holding B, continuous sweeps and two jumps per sweep cleared no room inside 720 frames. The short-hop pattern cleared only Feed Run. Two routes through Best in Show kept the meter across seven separate catches for 130,320 points including the earlier rooms. The arithmetic-only test covers 99,990 to 100,090, retry, and saturation at 9,999,990.
- Separate emulator comparisons on the collection used the same controller policies on release and revision. A controller that moved toward trapped targets went from 105 to 150 clears out of 216. A controller that favored live targets went from 61 to 115. Moving in simple back-and-forth sweeps made 7 of 216 on the revision. Stationary tapping and a held run made zero. These are diagnostics of the rules, never estimates of player success.
- The opening sweep succeeded cleanly in 424 of 1,134 varied two-jump inputs, up from 295. In Bell Tower 27 of 30 individual changes of one, three or six ticks to the scoring route still worked. The corresponding Watchtower sprint is intentionally tight at 25 of 65. An alternate line succeeded in 44 of 71. The goal is a choice of pace. When reviewing, check the first jump through a moving Vespa, late shots from the side, turning over the middle of Watchtower and whether the link marks invite waiting for a third rather than an accidental pop.
- A collection run from blank progress through the picker and back replayed from inputs alone with matching pictures at all 18 results and a 130,820 total. In Platform 83 and Transfer, genuine four-chains now get the rise and star cue. Sweeps are possible in both. Watch the gold bar during separate pounces to check that it reads differently from the blue group size.

### Is it worth waiting for another catch?

In a separate experiment a controller observed the current object table every 11–18 frames with 3–9 frames of delay. It could recognize a pose, a seal and a link star. It held B, steered and jumped. It could abandon a wait when an enemy was about to escape. Each preference ran 16 variations per room and version, 1,728 attempts in all. A trial ended at a clear, a loss or about 1,500 ticks. An independent replay grouped the actual bursts by landing. A high chain value alone did not count.

| Preference | Clears, RC1 → now, out of 288 | Clears with a group of four or more | Whole room on one landing |
| --- | ---: | ---: | ---: |
| Take an early pop | 158 → 187 | 4 → 15 | 2 → 6 |
| Look for three | 96 → 138 | 24 → 41 | 12 → 12 |
| Look for four | 80 → 121 | 23 → 35 | 7 → 11 |

An early pop is a good way to survive. A short wait makes the big group more likely. Waiting for four everywhere can be expensive. All twelve one-landing successes in the revised middle row came in Moon Court. The eighteen planned sweeps show how far practice can go. The simpler policy still had to learn a different approach elsewhere. These observations use perfect knowledge of displayed sprite coordinates and have no power to predict a person's success.

The emulator runs use local joypad inputs, including searched sequences. Only the separate score-limit fixture writes a score. They establish that the routes work. Joe's first look, thumb timing, panel contrast and speaker balance remain open.

## Historical baseline before the cartridge trial

The following earlier measurements and limits apply to the named development image. The current figures above and the linked art inventory supersede them for playtest work.

The direct-boot build at `9c0da0c8b939c74b2484a440cdde6b0fcc8f82d2` includes the teaching pass at `06e6e1af42112b056a2c5d1965183f725c4b5770` on `arcade/magic-18`. An independent player had trouble predicting the short rebound and held Down through a landing. The first three result cards now teach a low hop, holding A on a pounce and tapping Down. The contextual drop prompt also specifies a tap. There is no additional input, timer or card. Both full routes verify each hint and the transition back to clear results after room 3.

A second review showed the original bronze crown masking Donut on the final platform. A shorter gold diadem leaves open space behind her and three dark rows between the two crowns. The ALL CLEAR card now reports the longest chain in a cleared room across this run. Other room cards still give the local peak. A mixed run confirmed the final card showed ×7 after seven isolated bursts in room 18. Play Again resets that value and keeps the score record.

| Image | Evidence |
| --- | --- |
| Direct `Magic Platformer.gbc` | 262,144 bytes. SHA-256 `5cb9574e05be279c98a4e247f2bd10591e86d4c6a452be20f741a394e03e2bb5`. CGB-only, MBC5 type `0x19`, no external RAM. Header and global checksums passed. |
| Integration | Link this same Magic object against the collection shell. The five Magic graphics banks must match. Pointers to ROM0 may relocate in bank 1. Use the collection handoff for the combined release hash, frame comparisons and switching tests. |

One more reviewer jump in the finale exposed a dangerous TAP DOWN cue on a seal with one tick to live. A Moon Court reproduction failed the old prompt test. Drops are now suggested only above blue seals with at least 48 steps left and up to nine pixels of lateral offset. The remaining margin absorbs a final pixel of braking. The escape prompt also wins over the ram tutorial and other aligned, fresh traps. A continuity review caught four conflicting prompt changes in 14 frames. The Feed Run regression checks a steady warning through the full approach past the second and third seals. The new test confirms both the safe drop and the visible last-second warning.

## What the controls did

[Reproduce the checks](README.md#build-and-replay) using PyBoy 2.7.0 with audio enabled. Two separate power-on runs used ordinary held keys and releases. These include manually stepped inputs and sequences found by searching possible inputs offline. All pass and failure observations below come from the actual emulator. The two complete runs use no saves, direct memory changes, warps or emulator hooks.

- The **chain run** took 8,230 frames including the unattended cards and rests. It cleared every room without damage in 43 landings, keeping the gold meter alive through every room’s last enemy. Four rooms cleared in a single landing. In Hatchery a fresh catch entered a chain already traveling upward. In Iron Tangle, dropping the pale enemy into the middle bridged all seven.
- The **single run** took 15,460 frames. It cleared 42 scavengers, 25 rams, 21 bats and 13 Jikininki individually, allowing the meter to expire every time. Every room retained three hearts. There was at most one blue seal at a time and never a lit fuse. The run caught Backstage’s highest bat at the y40 ceiling limit and successfully landed on it.
- These figures measure two routes with deliberate pacing. Human play time, accessibility, comfort and replay interest need a first-time handheld test.

The score columns are cumulative after bonuses. In the single run the number of landings always equals the number of enemies.

| Room | Enemies and full chain length | Chain run landings | Chain run score | Single run score |
| --- | ---: | ---: | ---: | ---: |
| 01 Moon Court | 4 | 2 | 1,870 | 740 |
| 02 Furnace | 5 | 5 | 5,320 | 1,560 |
| 03 High Keep | 7 | 3 | 18,360 | 2,540 |
| 04 Feed Run | 4 | 1 | 20,730 | 3,280 |
| 05 Open Cages | 5 | 2 | 24,210 | 4,090 |
| 06 Hatchery | 6 | 1 | 31,370 | 4,990 |
| 07 Bell Tower | 4 | 3 | 33,240 | 5,730 |
| 08 Sky Market | 5 | 3 | 36,710 | 6,540 |
| 09 Rooftops | 6 | 3 | 43,390 | 7,430 |
| 10 Platform 83 | 5 | 2 | 46,860 | 8,250 |
| 11 Transfer | 5 | 4 | 50,340 | 9,060 |
| 12 Iron Tangle | 7 | 1 | 63,920 | 10,030 |
| 13 Sand Castle | 5 | 3 | 67,400 | 10,850 |
| 14 Watchtower | 6 | 3 | 74,070 | 11,750 |
| 15 Hump Town | 7 | 2 | 87,140 | 12,730 |
| 16 Trophy Hall | 6 | 2 | 93,810 | 13,620 |
| 17 Backstage | 7 | 2 | 106,890 | 14,590 |
| 18 Best in Show | 7 | 1 | 120,470 | 15,570 |

### What changed after playing

1. **Feed Run.** An early version paid less for a deliberate lure than for two quick landings. The far ram now watches from beyond link range and plants its hooves for 22 steps when approached. One landing earns a separate 500 whenever achieved. A tall jump clears the rush. A one-frame tap from the same position takes a hit. On the final ROM the early split paid 20,250, waiting paid 20,730 and evading over the shelf then firing on return paid 20,740. Replaying a fixed approach with 60 different waits produced 21 consecutive clean one-pounce clears at waits 16–36. The [original checkpoint](Feed%20Run.md) explains how this decision evolved.
2. **Telegraphs.** Short changing text was easy to miss. The ram’s facing, amber eyes and held pawing pose now carry the warning. A gold downward mark tags each falling balcony. A field lookup originally lost the crouch pose. The emulator now shows both walk and crouch frames, the dive and the crumpled landing. In Bell Tower a turn and 11 steps away saved a heart. Waiting below on the same approach lost one. The sampled descent showed 22 warning frames, ten falling, 28 flattened and eight bright recovery frames.
3. **Aerial readability.** An inherited branch could draw dust in place of the cat during ascent. Every active frame of both runs now checks all four cat objects, their tile IDs and positions. The high bat’s smaller arc keeps its frozen top reachable. An overloaded row could hide a flying bolt. The shot now waits if four traps fill its row, and a live bat can tuck its wings. Dedicated Platform 83 and Watchtower tests cover both cases.
4. **Alternate routes.** In Hump Town a straight jump under the center scavenger cost one heart after catching all three chargers. Stepping left before turning to cast made the same climb safe. The rest of the hand-stepped route kept all hearts and a seven-count chain across five pounces for 87,120. In Best in Show, separate left-first and right-first climbs cleared in seven individual landings each, both at 119,950. The left approach caught the Jikininki high. The right approach caught it recovering on the lower shelf. The one-pounce alternative earned an additional 520, including two extra clock ticks.
5. **Simple repeated inputs.** [pressure.py](pressure.py) restored each legal room-entry checkpoint four times, then resumed the canonical route. Each input ran to defeat, victory or 720 frames. Standing with B and sweeping side to side with A and B held cleared zero rooms. Repeated short hops and two jumps per sweep each cleared Furnace only. The 72 trials covered 44,507 frames. This checks several easy exploits, with room for players to discover others.

### Input, scoring and sound

- A held for 1, 5, 6, 8, 9 and 12 frames rose 18, 23, 26, 31, 33 and 39 px. Late takeoff, buffered jump, a held Down landing followed by a fresh drop, side entry, seal expiry and pausing all passed. A safe perch remained playable after the bonus clock reached zero.
- A natural loss in room 18 after earning 106,990 ignored late casts. A one-frame A press restored 106,890 and three hearts, retained the 106,990 best and left the room idle. The retry cleared at 120,470. Holding A across an ordinary retry and a replay preserved the fresh-input boundary. Playing again reset the run and kept the best.
- Seven displayed digits use three packed decimal bytes in tens. A conservative bound of 128,000 includes an impossible perfect clock and the one-pounce premium in every room. In the **separate** [boundary fixtures](score_bounds.py) only the running score was seeded. 99,990 plus a first pop yielded 100,090. Starting at 99,990 and completing Moon Court yielded 101,860 on both card lines. Retrying after a later loss retained a best of 101,960. Further awards saturated at 9,999,990 without rollover.
- The original [Paws in Three](waltz.asm) uses six twelve-bar waltzes on the wave channel. Each room starts a different four-bar phrase, advancing every twelve frames per eighth note. The first suite cycled through its 864 frames with silence and both volume levels observed. Pause silenced the four channels, resume restarted the melody and defeat stopped it. Jump and cast use pulse 1. Chain pitches and the two result cadences use pulse 2. Noise adds impact. Listen for balance on the physical speaker before finalizing.

## Hardware budget

The direct shell and header use 684 bytes of fixed ROM. Magic’s game object contributes 46,676 bytes in switchable ROM. The exact linker map and symbols are `build/magic/game.map` and `build/magic/game.sym`.

| Bank | Contents | Linked bytes | Free in bank |
| --- | --- | ---: | ---: |
| 1 | Engine, sound and music 6,973, actor and results data 4,103 | 11,076 | 5,308 |
| 4 | Common interface and object patterns | 4,784 | 11,600 |
| 8 | Rooms 1–5 | 8,768 | 7,616 |
| 9 | Rooms 6–10 | 8,832 | 7,552 |
| 10 | Rooms 11–15 | 8,288 | 8,096 |
| 11 | Rooms 16–18 | 4,928 | 11,456 |

- **Working RAM.** 1,876 bytes of data occupy 2,240 bytes including alignment. The OAM shadow starts at C000, actors and game state occupy C100–C24B, per-line counts C300–C3A7 and the transfer buffer C400–C8BF. Another 1,600 contiguous bytes remain below the reserved CF00–CFFF stack in this standalone link. Magic uses no banked working RAM. The DMA routine reserves 16 bytes at FF80 and the shell reserves 14 at FFF0. Other games can reuse the working space through the collection’s overlay.
- **Video RAM.** 128 common BG patterns plus 22–44 active local patterns leave at least 84 addressable slots. The 171 object patterns leave 85. Including two maps of 576 bytes and matching attributes, peak use is 3,904 bytes in VRAM bank 0 and 3,888 in bank 1. Four shared BG ramps, four room ramps and eight object ramps are active.
- **Sprite limits.** [Pan Docs](https://github.com/gbdev/pandocs/blob/master/src/OAM.md) specifies 40 objects and ten per scanline. A full 16×16 Donut, seven four-object seals and one two-object effect use at most 34. The compiler checks swept actor envelopes, disjoint seal silhouettes, landing positions, rising labels and crowded firing bands. The renderer counts row occupancy including clipped X positions. Decorative tails and dust can be omitted. The main spell core stayed visible throughout the tested runs.

| Input series | Peak visible objects | Peak objects on one row | Latest sampled logic finish, LY |
| --- | ---: | ---: | ---: |
| Chain run | 34 | 10 | 74 |
| Single run | 24 | 9 | 61 |
| Repeating inputs | 30 | 10 | 73 |

The play counter advanced once per frame throughout both runs and the repeated-input samples. The game counts hit stops as frames while pausing simulation. The LY sample is taken after drawing the next shadow frame. It cannot establish physical DMA timing on its own.

### VBlank accounting

At normal speed VBlank gives ten lines of 456 dots. Budget approximately 32 dots per 16-byte synchronous VRAM block and 640 for OAM transfer. See [line timing](https://github.com/gbdev/pandocs/blob/master/src/Rendering.md), [CGB VRAM DMA](https://github.com/gbdev/pandocs/blob/master/src/CGB_Registers.md) and [OAM DMA](https://github.com/gbdev/pandocs/blob/master/src/OAM_DMA_Transfer.md). These are instruction counts and estimated hardware stalls. Hardware timing still needs confirmation.

- During active play the longest presentation is the results card. Allow 76 dots for the VBlank poll boundary, 300 for the input call, 24 for presentation entry, 704 for OAM including the HRAM wait, 40 for the branch and 2,400 for the 94 card bytes, addresses, display and return. Total allowance is 3,544 of 4,560 dots. The extra 20 bytes reuse the room-name buffer only on the card.
- Initial graphics load with the LCD off. On a room change the old results card stays on its own map. The ROM0 copy runs first, returns to the home bank and polls Select. Each video transfer waits for a fresh VBlank. The map and attributes occupy 72 blocks in a combined allowance of 800 setup and polling dots plus 2,304 transfer dots.
- The final pattern chunk uses at most 64 blocks. Allow 240 dots from the blank edge through Select and return, 228 for setup and transfer instructions, 1,352 for the palette upload and 148 for the next Select check. This gives 1,968 plus 32 per block, **3,376 dots** in the largest shipped room or 4,016 at the design ceiling. An extra 32-dot startup allowance still leaves over 500 dots at that ceiling. Larger sources would need another split.
- No physical cartridge, save or Chromatic was accessed. Physical contrast, speaker output, control feel under a thumb and the first-time difficulty curve remain open tests.

## Replay judgment

The strongest repeat incentive is turning an ordinary victory into a single burst. Iron Tangle rewards a deliberate lure, Hatchery lets a last cast join the burst and the finale gives the player a clear choice of direction. The short rooms make experiments cheap. The fixed patrols also make a memorized clear repeatable. High Keep is a conspicuous early spike and Furnace gives ground to two blind rhythms. The small time premium matters mainly between two equally strong combo runs.

Keep all eighteen for a first physical trial. Watch whether the first player discovers a low rebound, a second Down press and a voluntary setup in Feed Run. If the player stalls in High Keep, test swapping it with Hatchery. If a player clears every room casually while holding B, adjust individual openings before changing casting comfort. Reserve final review for the crown and eyes, the pale landing pose in bright light and music balance on the handheld.
