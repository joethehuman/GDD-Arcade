# Royal Court Chaos

Survive nine arenas. Auto-cast buys space, crystals build power and the three bosses reward a well-timed change of direction. Read the [wave specifications](Waves.md) for layouts and timings, and the [art inventory](Art.md) for editable masters, silhouettes and palette rules.

## Controls and decisions

| Input | Effect |
| --- | --- |
| D-pad | Move in eight directions. Magic seeks the nearest enemy. Cross a cyan crystal to collect it. |
| A | Dash up to 32 pixels through a crowd. A neutral tap uses the last heading. Recharge in 64 ticks. |
| B | Nova bursts around Donut. Recharge in 240 ticks, shortened by 12 per crystal. |
| Start | Pause for the current wave's tactical cue. A or Start resumes. |
| Select | Return to the same picker row. The standalone build returns to its own opening. |
| After waves 1, 2, 4 and 6 | Choose a power with the D-pad and A. A second rank strengthens it. Capped powers are skipped. |
| After a loss | A retries with full hearts and the same powers. B is ignored. Start opens the map. |
| Wave clear | A advances or opens the map after wave 9. B retries. Start opens the map. |
| Map, waves 2–9 | A plays with remembered powers or opens an earned choice. Start lets the D-pad cycle legal sets. A confirms and plays. B cancels. |

The collection starts each wave with fresh score, XP and chain counters. [The profile](../arcade/Menu-review.md) keeps the best clear of each wave. The direct build restores the cumulative entry score, crystals, chain record and powers on retry. It keeps a session best and offers another run after the win.

The cyan and violet buttons are outlined while charging and solid when ready. Six crystals start a 156-tick Surge, doubling ordinary kill and pickup points, accelerating casting and filling Nova immediately. Dash reaches more crystals. One blast that catches multiple enemies earns increasing bonuses. Every wave begins with four hearts and pays 100 for each one left at clear.

Watch the six cyan diamonds at bottom right. If five are bright, spend B on a nearby group and grab the next crystal for another burst. Gold 2× means Surge is active. The pale link and number show the size of a chain.

Fast Cast reduces the 20-tick spell interval to 14, then 10. Mongo orbits and bites. The second rank adds a companion on the opposite side. Dash Blast detonates at the end of a dash, making the landing point a tactical choice. Rank two doubles the damage and widens the radius. An active full Nova takes precedence.

In the Championship, dodge the two marked rushes. The shield on the health bar stops automatic bolts during the locks, brake and rushes. Nova, Mongo and Dash Blast still get through. Aim the second rush at a nearby wall and step clear. For 54 ticks after the second crash, the star and 3× reward every hit. The other bosses keep their 2× openings.

## Build and reproduce

Use RGBDS 1.0.4, Aseprite CLI, Pillow and PyBoy 2.7.0. The top-level Makefile accepts the campaign's `RGBDS`, `ASEPRITE` and `PYTHON` overrides.

```sh
make survival
python survival/check.py --variants
python survival/dock_check.py
python survival/score_check.py
python survival/oam_check.py
python survival/corner_check.py
python survival/campaign_check.py --pressure
```

The direct cartridge is `build/survival/arcade-survival.gbc`. The map and symbols are alongside it. `check.py --rom PATH` can verify a copied image. `make arcade` assembles those gameplay sources with the collection profile and cards. The original adventure, default target and [credits](../CREDITS.md) remain intact.

The two recordings store durations in frames paired with full held-button sets. Both replay from power-on with no RAM changes, scene jumps or loaded saves. [clear.json](clear.json) is a planned, hand-steered route built by playing short controller segments, trying alternate paths and replaying the successful line from scratch. It takes Mongo, Dash Blast, Fast Cast and the second Mongo. [fast-cast.json](fast-cast.json) uses a crystal-seeking controller to reach the last boss and fresh stepped inputs for the duel. It takes Fast Cast twice and Dash Blast twice. Label the latter as a mixed automated and stepped recording when comparing the builds.

| Wave | Hand start | Hand clear | Points | Fast clear | Fast points | Example hand frame |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Green Room | 223 | 1,423 | 4,350 | 1,423 | 4,350 | 770 |
| Feeding Time | 1,578 | 3,018 | 12,720 | 3,127 | 13,400 | 2,350 |
| Murder Dozer | 3,205 | 4,123 | 19,760 | 4,675 | 22,630 | 4,000 |
| Loading Dock | 4,255 | 5,575 | 29,700 | 6,160 | 32,900 | 4,900 |
| Night Shift | 5,715 | 7,155 | 40,140 | 7,984 | 43,720 | 5,965 |
| The Keeper | 7,328 | 8,528 | 47,830 | 9,340 | 51,670 | 8,119 |
| Pen Break | 8,704 | 10,264 | 58,370 | 11,288 | 63,810 | 9,458 |
| Last Call | 10,429 | 12,109 | 70,260 | 13,130 | 76,760 | 11,532 |
| Championship | 12,302 | 13,523 | 76,580 | 14,525 | 83,540 | 13,109 |

Clear means the first card state with the cumulative heart bonus. The hand run contains 13,711 frames, 685 crystals, a seven-link blast and two hearts left. The alternate recording finishes in 14,722 frames with 785 crystals, a six-link blast and two hearts. [Another early route](no-wave3-xp.json) defeats the first boss without taking a crystal during that wave. It leaves the wave with 17,500 points, 110 crystals and two hearts.

## Refinement and playtest notes

1. **Dock checkpoint.** Reversals at frames 4,616, 4,976 and 5,336 have two pulses over 48 ticks and a bell. The earlier single cue was easy to miss at the far wall. The extra bat first tried as a counter to stationary Nova fed it more crystals. Guards now use separately signaled vents and the existing actor pool. All nine ordered power pairs cleared with active movement. Stationary Nova, idle and a 40-tick square lost on all six distinct pairings. The vertical patrol won only with double Fast Cast for 7,010, against 9,940 for the recorded active return.
2. **Clarity and loss.** An independent player lost their loadout to a late B press after death. B now leaves the checkpoint alone, even with a direction held. A remains immediate. Upgrade cards ignore trailing turns and dashes for 16 ticks. A missed dash with a nearly full meter prompted the solid and outlined buttons. The boss gets its own warning mark outside the body, a lock pose and a short hit burst on defeat.
3. **Pressure.** Earlier perimeter runs evaded nearly every runner. Runners now read an approaching lane once. Short pincers force a route choice while keeping the same population cap. Last Call alternates group types with breathing room. In play, circling a group of heavy enemies and diving back with Nova led to the seven-link blast. A failed Keeper approach encouraged saving the dash for the exposed rear. All three bosses can be beaten from the front.
4. **Championship.** A second charge originally missed too many routine wall turns. The new projection follows the visible edge around a corner before the reticle freezes. Across four reflected routes and six final builds, wall successes fell from 16/24 to 1/24, or 16/24 to 3/24 when pressing Nova on cooldown. A fixed square was more successful, up from 9/24 to 12/24. Breaking course is useful. All six active builds still won. Both recorded clears survived that change.
5. **Refill timing.** An independent run with Dash Blast II and Mongo II exposed an issue in Pen Break. The chain banner covered all six crystals just when a pickup could finish charging Nova. The six slots now stay in place during both chains and Surge. A direct replay of the same play inputs, including seven retries, retained 82,130 points, 662 crystals and a seven-link chain. The arena, active OAM and sound controls matched the previous direct build through play. The opening card now explains the refill.
6. **Star counter.** An eight-step loop beat the earlier final boss on eight timing variants. Predicting more turns increased successes on simpler square routes. Instead, the new champion drops its shield only on approach and after the second impact. A shield with a 2× star added long stretches of waiting for Fast Cast. The 3× opening rewards setting up the second crash without requiring a perfect attack. With early contact the same plan lost. Stepping clear and returning with Nova let a reviewer finish inside one opening. A broad mask and planted fists also make Night Shift’s pale runner easier to pick out beside a bat.

### Alternate strategies

The collector follows a nearby crystal and spends available abilities every five ticks, or seven in four matchups that benefit from different turns. Seven cold runs cover all third-pick distributions and all six final builds. The six final builds reached 83,350–87,740 across those runs. This demonstrates viability under active play. It does not establish equal skill requirements or prove the campaign is enjoyable.

The optional pressure study branches from the same legitimate entry for each build, restoring that entry after every comparison. Counts below are successful builds under a single timing for each pattern. The reflected Championship experiment above includes additional timings and directions.

| Wave | Builds | Idle | Stationary Nova | Square | Vertical | Wall | Wall + Nova |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Night Shift | 7 | 0 | 0 | 1 | 0 | 2 | 2 |
| The Keeper | 7 | 0 | 0 | 0 | 0 | 0 | 0 |
| Pen Break | 6 | 0 | 0 | 1 | 3 | 0 | 0 |
| Last Call | 6 | 0 | 0 | 1 | 1 | 1 | 2 |
| Championship | 6 | 0 | 0 | 4 | 0 | 0 | 0 |

**Verdict.** Keep the game. Surge turns a crystal detour into another immediate Nova, so a player can set up the next burst instead of watching the clock. Mongo changes close-range positioning. Dash Blast encourages a precise landing on the far side. Keeper and Championship give a reason to reverse direction at exactly the moment a perimeter chase usually feels safe. The best reason to replay is trying a different pair of powers and beating the previous score.

A strong movement pattern still wins some late waves. Across six builds, seven tempos and three timing conditions, a square using movement alone cleared the Championship in 26 of 126 attempts, down from 42. An eight-step rhythm using both abilities won 97 of 126, down from 113. In Last Call it still won 107. These are repeated patterns from earned entry cards. They measure the strength of a repeated sequence without reacting to enemies. They cannot predict success with human timing. With two Mongo and two Dash Blast ranks, an independent reviewer’s repeated pattern took 800 boss frames, against 261 for a deliberate first-star win with the same powers. A runner can also die to incidental fire before it matters. Watch for players ignoring the Keeper's rear or coasting through the Championship on a small square. Adjust encounter spacing if blind handheld play confirms a problem. Avoid adding more actors. The top priorities for the handheld are testing the near-ready outlines, reading the smallest masked foes, hearing the alarm over pickups and deciding whether a second run feels inviting.

## Measurements and boundaries

| Resource | Used | Remaining in allocation |
| --- | ---: | ---: |
| Bank 2, code and tables | 13,429 B | 2,955 B |
| Bank 5, tiles and actors | 6,272 B | 10,112 B |
| Bank 12, nine maps and attributes | 10,368 B | 6,016 B |
| WRAM0 game span | 3,648 B, including 1,000 B padding | 192 B before the common stack |
| WRAM bank 1 | 576 B card colors, 176 B state, 256 B stack | 3,088 B |
| VRAM bank 0 | 3,968 B for 248 tiles, 1,152 B for maps | 3,072 B total |
| VRAM bank 1 | 2,304 B for 144 tiles, 1,152 B for attributes | 4,736 B total |

The game uses **30,069 bytes** across its three ROM banks plus the shared launcher. The direct ROM is a 256 KiB CGB-only MBC5 image. Its common boot occupies 684 bytes in ROM0. The 16-byte OAM transfer routine uses the shared HRAM slot. Free VRAM includes gaps and unused map rows. Only eight more indexed BG tiles fit without repacking. The 256-byte stack reservation assumes SP starts at DFFF. The game uses no battery save and retains the best in volatile memory.

The [rendering budget](https://github.com/gbdev/pandocs/blob/master/src/Rendering.md) is 4,560 dots in VBlank. At double speed, [two 576-byte DMA transfers](https://github.com/gbdev/pandocs/blob/master/src/VDMA.md) take 1,152 machine cycles, before setup, palette work and [OAM transfer](https://github.com/gbdev/pandocs/blob/master/src/OAM_DMA_Transfer.md). Rearm the ten dynamic shutter tiles during a preceding card. Avoid adding new tile transfers to that first gameplay blank. Live play replaces only changed cells, warnings, HUD, Donut's ramp, objects and occasional shutter poses.

- The 13,711-frame reference run advanced on every play tick. All 20 contacts had a displayed enemy within the collision bounds. Peak objects were 38/40 and ten per line. Latest sampled logic finish was LY 96 including transitions, LY 85 in continuing play and LY 84 in continuing play with Fast Cast II. Use the collection checkout for combined comparisons and Select tests.
- The debugger observer checks the physical list after transfer and before input. Across 24,878 gameplay updates on two routes, each live enemy occupied the expected object, pose and position. The early double-Mongo route reached 40/40 during the Keeper. All observed aim marks, stun stars, warning tiles and button states passed. The corner check follows eight approaches and verifies all 35 ticks of each second lock. Its native frames are in `build/survival/corners/`.
- The same observer read all six crystal positions on each update, including 4,128 with a chain visible and 658 with both a chain and five crystals. `score_check.py` separately primes the double-digit chain display with five gems and both Surge states. These are synthetic display fixtures.
- `dock_check.py` verifies actual hatch pattern bytes and 18 retries. `score_check.py` uses a separate RAM-initialized arithmetic fixture for 99,990 + 30, the 104,340 checkpoint, retry, record comparison, the 9,999,990 score cap and 9,999 crystal cap. No injected totals appear in the recordings.
- Channel 3 plays three 64-pulse bass lines and a separate boss pattern, with rests around attacks and a 12–15 tick pulse. The two square channels separate casts from chimes and warnings. Noise accents impacts. Pause and loss mute the bass. Victory and loss use short endings. Emulator audio was checked at opening, shield duel and championship.

| Reproducibility | Value |
| --- | --- |
| Gameplay source | `8969786fb9737f6d1a58d1aa789f145387761e2c` |
| Direct ROM SHA-256 | `3cef9e20da6e19f95b3a786202df020dbdc6faaa2d841e3823ad2d6e4b6fdf5c` |
| Hand trace SHA-256 | `29f9f62f7565f46f35616b0d8f2978c617e9b240e980567fef3b79711c500ede` |
| Fast Cast trace SHA-256 | `7fd25a592796f1c96fa378b2cb2d11b2f5d272e4aee46227a2e1bc5c456c6ad9` |

The ROM rebuilt byte-for-byte from a clean source archive. These are emulator observations. Companion sprites can orbit beyond the screen edge and optional effects give way on a full row. A crystal can temporarily cover one door cell. Physical speaker balance, unprompted comprehension and replay appeal still need the Chromatic playtest. No cartridge was written.
