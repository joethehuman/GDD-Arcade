# Royal Court Chaos

Survive nine arenas. Auto-cast buys space, crystals refuel Nova and the three bosses reward a well-timed change of direction. Read the [wave specifications](Waves.md) for layouts and timings, and the [art inventory](Art.md) for editable masters, silhouettes and palette rules.

## Controls and decisions

| Input | Effect |
| --- | --- |
| D-pad | Move in eight directions. Donut’s single auto-cast aims for the nearest enemy. Cross a cyan crystal to collect it. |
| A | Dash up to 32 pixels through a crowd. A neutral tap uses the last heading. A flush hit into a wall spends nothing. Turn within five ticks to redirect it. Recharge in 64 ticks. |
| B | Nova starts ready and bursts around Donut. Recharge in 240 ticks, shortened by 12 per crystal. |
| Start | Pause for the current wave's tactical cue. A or Start resumes. |
| Select | Return to the same picker row. The standalone build returns to its own opening. |
| After waves 1, 2, 4 and 6 | Choose a power with the D-pad and A. A second rank strengthens it. Capped powers are skipped. |
| After a loss | A retries with full hearts and the same powers. B is ignored. Start opens the map. |
| Wave clear | A advances or opens the map after wave 9. B retries. Start opens the map. |
| Map, waves 2–9 | A plays with remembered powers or opens an earned choice. Start edits ranks. Up/Down pick a row, Left refunds, Right invests. A plays once all points are spent. B discards the edit. |

The collection starts each wave with fresh score, crystal and chain counters. [The profile](../arcade/Menu-review.md) keeps the best clear of each wave. The direct build restores the cumulative entry score, crystals, chain record and powers on retry. It keeps a session best and offers another run after the win.

The cyan and violet buttons are outlined while charging and solid when ready. Every sixth crystal fills Nova and starts a Surge. It halves the spell interval and doubles ordinary kill and crystal points for 156 ticks in waves 1–7 and 96 ticks in waves 8–9. The two late waves offer extra crystal trails. Dash reaches farther for crystals. **Ranks come from clears**. Each wave remembers its own split, with budgets of 0, 1, 2, 2, 3, 3, 4, 4 and 4. Each power caps at two. On an earned power card the arrows preview each possible upgrade. The setup editor shows actual ranks out of two. A pending rank stays pending after a cancelled edit.

In the collection, a fresh B retries a clear immediately. Start opens the map. A six-tick guard keeps the last direction or dash from choosing the next rank. Held inputs require release. A loss accepts a fresh A immediately. The direct build has its own cumulative run and retry rules.

Watch the six cyan diamonds at bottom right. If five are bright, spend B on a nearby group and grab the next crystal for another burst. DASH and NOVA mean ready. A bar in place of a word means recharging. Catching the sixth crystal can reset a bar in the same instant. A gold 2× means double ordinary points. In duels the bolt shows faster casting. A link and count replace the wave number for a moment after a multi-kill. During a duel that count moves down beside the crystals.

Ordinary kills pay 30 and crystals 20 before the boss bell. In one blast, the second enemy adds a further 20, the third 40 and so on. Each clear pays 100 per remaining heart. During a duel, kills and pickups stop paying points. A swift victory pays 4,500. Each star that fades costs 500, down to a guaranteed 1,000. Use Start to check the current bonus. Crystals still fuel abilities, and blast chains and bites still count for trophies. Old records stay intact until beaten.

Fast Cast reduces the 20-tick spell interval to 14, then 10. Mongo orbits and bites. The second rank adds a clockwork double on the opposite side. Dash Blast detonates at the end of a dash, making the landing point a tactical choice. Rank two doubles the damage and widens the radius. An active full Nova takes precedence.

When the score stops, its place shows the boss. A braced stance or a closed visor gives you time to break away. In the Championship, wait for the second lock before choosing the next turn. The shield on the health bar stops automatic bolts during the locks, brake and rushes. Nova, Mongo and Dash Blast still get through. Aim the second rush at a nearby wall and step clear. For 54 ticks after the second crash, the star and 3× reward every hit. The Dozer takes double damage during its star. On the Keeper, follow the arrow behind the shield. The arrow becomes 2× when Donut is in position. Front hits still count at normal strength.

## Build and reproduce

Use RGBDS 1.0.4, Aseprite CLI, Pillow and PyBoy 2.7.0. The top-level Makefile accepts the campaign's `RGBDS`, `ASEPRITE` and `PYTHON` overrides.

```sh
make survival
python survival/check.py --variants
python survival/button_check.py
python survival/dock_check.py
python survival/score_check.py
python survival/oam_check.py
python survival/corner_check.py
python survival/campaign_check.py
```

The direct cartridge is `build/survival/arcade-survival.gbc`. The map and symbols are alongside it. `check.py --rom PATH` can verify a copied image. `make arcade` assembles those gameplay sources with the collection profile and cards. See the [credits](../CREDITS.md) for the editable art sources. Use the relevant checks for the change. The optional `--pressure` sweep in `campaign_check.py` is for a wider balance study.

The two recordings store durations in frames paired with full held-button sets. Both replay from power-on with no RAM changes, scene jumps or loaded saves. [clear.json](clear.json) is a planned, hand-steered route built by playing short controller segments, trying alternate paths and replaying the successful line from scratch. It takes Mongo, Dash Blast, Fast Cast and the second Mongo. [fast-cast.json](fast-cast.json) uses a crystal-seeking controller to reach the last boss and fresh stepped inputs for the duel. It takes Fast Cast twice and Dash Blast twice. Label the latter as a mixed automated and stepped recording when comparing the builds.

| Wave | Hand start | Hand clear | Points | Fast clear | Fast points | Example hand frame |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Green Room | 223 | 1,423 | 4,470 | 1,423 | 4,470 | 770 |
| Feeding Time | 1,578 | 3,018 | 12,830 | 3,127 | 13,400 | 2,350 |
| Murder Dozer | 3,205 | 4,123 | 22,390 | 4,675 | 21,910 | 4,000 |
| Loading Dock | 4,255 | 5,575 | 32,690 | 6,160 | 32,200 | 4,900 |
| Night Shift | 5,715 | 7,155 | 42,710 | 7,984 | 42,640 | 6,692 |
| The Keeper | 7,328 | 8,517 | 51,840 | 9,398 | 51,210 | 8,119 |
| Pen Break | 8,704 | 10,264 | 60,990 | 11,288 | 61,040 | 9,458 |
| Last Call | 10,429 | 12,109 | 72,910 | 13,130 | 74,260 | 11,436 |
| Championship | 12,262 | 13,497 | 82,060 | 14,532 | 84,110 | 13,132 |

Clear is the first card with the cumulative heart bonus in the direct build. The planned trace finishes in 13,671 frames with 681 crystals, a five-link blast and three hearts left. The mixed route takes 14,660 frames with 761 crystals, a six-link blast and four hearts. [A third route](no-wave3-xp.json) defeats Murder Dozer without taking a crystal in that wave. Its running total is 18,840 points, 108 crystals and two hearts.

## Historical Batch 2A play observations

These earlier routes describe the build before the cartridge feedback. See the [current trials](Playtest.md) for comparison.

- **Space and timing.** The Dock keeps its side switches and vent warnings. The last two Night Shift runners signal their lane before entering. Pen Break kept the earlier Surge duration after a shorter version squeezed a close-range build. Last Call uses the opposite half of the floor as a way around four marked pairs of enemies. Each lane offers three stacked pairs of crystals.
- **Last Call.** At Fast Cast 1, Mongo 1 and Dash Blast 2, a fixed square with alternating buttons collected 102 crystals, spent 74.3% of the wave in Surge and finished with one heart for 10,950. Chasing drops every five ticks earned 13,660 with three hearts and 87.4% Surge. A steered return through all four warnings kept four hearts for 12,730.
- **Boss incentives.** At two Mongo ranks, a matched Dozer entry of 5,770 and four hearts paid 10,670 on a 125-tick finish and 9,170 on a 527-tick detour. Both kept all hearts. In Championship at ranks 1/1/2, a first-star clear earned 10,350 with four hearts. The square needed three openings and kept three hearts for 8,270. Both rushes lock separately. A new chime distinguishes the star from the brake.
- **Viability.** Seven direct cold runs with a crystal-seeking controller cover all seven third-pick distributions and all six final configurations. Totals ranged from 84,930 to 88,710. The fixed 40-tick square with independent 72-tick ability presses also cleared both late waves on all six builds. Its Last Call results left only one or two hearts. Timing, rank choice and route still matter. These deterministic trials cannot predict first-time player enjoyment.

## Measurements and boundaries

The table describes the 256 KiB **local direct cartridge**. Its three game banks use 35,330 bytes, with 685 bytes in ROM0. The direct build keeps a session high.

| Resource | Used | Remaining in allocation |
| --- | ---: | ---: |
| Bank 2, code and tables | 13,748 B | 2,636 B |
| Bank 5, tiles, shutters, colors and music | 11,214 B | 5,170 B |
| Bank 12, nine maps and attributes | 10,368 B | 6,016 B |
| WRAM0 game span | 3,648 B, including 1,000 B padding | 192 B before the common stack |
| WRAM bank 1 | 576 B card colors, 16 B call routine, 205 B state, 256 B stack | 3,043 B |
| VRAM bank 0 | 4,048 B for 253 tiles, 1,152 B for maps | 2,992 B total |
| VRAM bank 1 | 4,096 B for 256 tiles, 1,152 B for attributes | 2,944 B total |

The [integrated collection](../arcade/README.md#quiet-screens) uses 14,896 bytes of bank 2 including ranks and profile integration, leaving 1,488 bytes. Bank 5 contains 11,017 bytes and bank 12 matches the direct build. Three more unsigned background patterns fit in VRAM bank 0. All unsigned object slots in bank 1 are in use. The collection reserves the next 2,048 bytes of each bank for pause and result cards. Keep the bank call at $d240, the 16-byte DMA routine in HRAM and the stack starting at $dfff.

The [rendering budget](https://github.com/gbdev/pandocs/blob/master/src/Rendering.md) is 4,560 dots in VBlank. At double speed, [two 576-byte DMA transfers](https://github.com/gbdev/pandocs/blob/master/src/VDMA.md) take 1,152 machine cycles, before setup, palette work and [OAM transfer](https://github.com/gbdev/pandocs/blob/master/src/OAM_DMA_Transfer.md). Rearm the ten dynamic shutter tiles during a preceding card. Avoid adding new tile transfers to that first gameplay blank. Live play replaces only changed cells, warnings, HUD, Donut's ramp, objects and occasional shutter poses.

## Batch 2A verification history

The figures and hashes below describe the earlier build. See the [Batch 3 results](../docs/Roadmap.md#batch-3-verification) for the integrated cartridge. [Current arrangements](arrangements.py) add 12 answer phrases and leave space for warnings.

- The 13,671-frame reference advanced on every play tick. All 18 contacts had a displayed enemy in range. Peak occupancy was 38/40 and ten per line. Latest sampled finish including transitions was LY 97.
- The debugger checks the physical object table after transfer. Across 24,630 live updates on two routes, every enemy occupied the expected object, pose and position. The double-Mongo route reached 40/40. Aim, movement to the predicted stop, stars, shield arrows and ordinary point freezes were checked. The six sockets stayed in place during 4,146 chain updates, including 577 with five crystals.
- `dock_check.py` verifies actual hatch pattern bytes and 18 retries. `score_check.py` uses a separate RAM-initialized arithmetic fixture for 99,990 + 30, the 104,340 checkpoint, retry, record comparison, the 9,999,990 score cap and 9,999 crystal cap. No injected totals appear in the recordings.
- Channel 3 plays three 64-pulse bass lines and a separate boss pattern, with rests around attacks and a 12–15 tick pulse. The two square channels separate casts from chimes and warnings. Noise accents impacts. Pause and loss mute the bass. Victory and loss use short endings. Emulator audio was checked at opening, shield duel and championship.

| Reproducibility | Value |
| --- | --- |
| Gameplay source | `2ded074fb38cba5af5eb23d7bd3167afecb133d7` |
| Batch 2A collection SHA-256 | `de6fad3ce4e33abbf7719584c59e840b1151c4bba9ad3464ac66115be4460230` |
| Direct ROM SHA-256 | `919f6bc2b9d1b8244f4eb5f20ac177d49d2bb5bf6ef4f58e0ed526cbc48d45f3` |
| Hand trace SHA-256 | `2508fd6e1bd2ea3667f0ac1a679b628bd37b94b970f0eb7ddfa2fcec38751158` |
| Fast Cast trace SHA-256 | `f3be64305fed8710f7b07eedeb732be0f8dd51895b22610a597795f70989e545` |

The ROM rebuilt byte-for-byte from a clean source archive. These are emulator observations. Companion sprites can orbit beyond the screen edge and optional effects give way on a full row. A crystal can temporarily cover one door cell. Physical speaker balance, unprompted comprehension and replay appeal still need the Chromatic playtest. No cartridge was written.
