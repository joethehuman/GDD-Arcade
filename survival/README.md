# Royal Court Chaos

Survive nine arenas. Auto-cast buys space, crystals refuel Nova and the three bosses reward a well-timed change of direction. Read the [stage specifications](Waves.md) for layouts and timings, and the [art inventory](Art.md) for editable masters, silhouettes and palette rules.

## Controls and decisions

| Input | Effect |
| --- | --- |
| D-pad | Move in eight directions. Donut’s single auto-cast aims for the nearest enemy. Cross a cyan crystal to collect it. |
| A | Dash up to 32 pixels through a crowd. A neutral tap uses the last heading. A flush hit into a wall spends nothing. Turn within five ticks to redirect it. Recharge in 64 ticks. |
| B | Nova starts ready and bursts around Donut. Recharge in 240 ticks, shortened by 12 per crystal. |
| First lesson | A or Start begins. B goes back to the map in the collection. |
| Start | Pause on Resume. In the collection, press Down then A for Stage Map. Choose How to Play or press B for controls and a moving example of each rank. Up and Down inspect, B goes back, A or Start resumes from help. |
| Select | Return to the same picker row. The standalone build returns to its own opening. |
| After stages 1, 2, 4 and 6 | On the result, move with Up and Down. A plays the next stage with the highlighted power. B retries the stage just cleared. Start returns to the map and keeps the choice available. |
| After a loss | A retries with full hearts and the same powers. B is ignored. Start opens the map. |
| Stage clear | A advances or opens the map after stage 9. Release B, then tap again to retry. Start opens the map. |
| Map, stages 2–9 | A plays with remembered powers or opens a pending choice. B from the choice returns to the map. Start on the map opens Setup. Up/Down pick a row, Left refunds, Right invests. A plays once all points are spent. B discards the edit. |

The collection starts each stage with fresh score, crystal and chain counters. [The automatic save](../arcade/Menu-review.md) keeps the best clear of each stage. The direct build restores the cumulative entry score, crystals, chain record and powers on retry. It keeps a session best and offers another run after the win.

The cyan and violet buttons are outlined while charging and solid when ready. Every sixth crystal fills Nova and starts a Surge. It halves the spell interval and doubles ordinary kill and crystal points for 156 ticks in stages 1–7 and 96 ticks in stages 8–9. The two late stages offer extra crystal trails. Pass within 11 pixels of a crystal on foot or 23 while dashing. **Ranks come from clears**. Each stage remembers its own split, with budgets of 0, 1, 2, 2, 3, 3, 4, 4 and 4. Each power caps at two. The collection shows scores and any new trophy above the line. The choices appear below it. **Add** grants the first rank and **Boost** grants the second. The cursor skips **Max**. The animation shows what the highlighted power will do. The setup editor shows actual ranks out of two. A pending rank stays pending after a cancelled edit.

In the collection, a fresh B retries a clear after a quarter second without B. This filters out repeated Nova taps. Start opens the map. A six-tick guard keeps the last direction or dash from choosing the next rank. Held inputs require release. A loss accepts a fresh A immediately. The direct build has its own cumulative run and retry rules.

Watch the six cyan diamonds at bottom right. If five are bright, spend B on a nearby group and grab the next crystal for another burst. DASH and NOVA mean ready. A bar in place of a word means recharging. Catching the sixth crystal can reset a bar in the same instant. A gold 2× means double ordinary points. In duels the bolt shows faster casting. A link and count replace the stage number for a moment after a multi-kill. During a duel that count moves down beside the crystals.

Ordinary kills pay 30 and crystals 20 before the boss bell. In one blast, the second enemy adds a further 20, the third 40 and so on. Each clear pays 100 per remaining heart. During a duel, kills and pickups stop paying points. A swift victory pays 4,500. Each star that fades costs 500, down to a guaranteed 1,000. Use Start to check the current bonus. Crystals still fuel abilities, and blast chains and bites still count for trophies. Old records stay intact until beaten.

**Powers take effect as soon as you play.** Fast Cast reduces the 20-tick spell interval to 14, then 10. Mongo orbits and bites. The second rank adds a clockwork double on the opposite side. Dash Blast detonates at the end of a dash, making the landing point a tactical choice. Rank two doubles the damage and widens the radius. An active full Nova takes precedence.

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

The direct cartridge is `build/survival/arcade-survival.gbc`. The map and symbols are alongside it. `check.py --rom PATH` can verify a copied image. `make arcade` assembles those gameplay sources with the collection save and cards. See the [credits](../CREDITS.md) for the editable art sources. Use the relevant checks for the change. The optional `--pressure` sweep in `campaign_check.py` is for a wider balance study.

The recordings contain frame counts and full held-button sets, starting from power-on. Both combine the original steered opening with controller-generated routes through stages 2–9. Discovery used game state for observation. Replay runs from scratch with no memory edits or saved states. [Mixed](clear.json) takes Mongo, Dash Blast, Fast Cast and Mongo. [Fast](fast-cast.json) takes Fast Cast twice and Dash Blast twice.

| Stage | Mixed start | Clear | Total | Fast start | Clear | Total |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Green Room | 223 | 1,423 | 4,350 | 223 | 1,423 | 4,350 |
| Feeding Time | 1,537 | 2,977 | 13,990 | 1,515 | 2,955 | 14,020 |
| Murder Dozer | 3,143 | 4,223 | 23,810 | 3,077 | 4,300 | 22,670 |
| Loading Dock | 4,350 | 5,670 | 35,520 | 4,431 | 5,751 | 33,270 |
| Night Shift | 5,792 | 7,232 | 46,810 | 5,895 | 7,335 | 44,130 |
| The Keeper | 7,354 | 8,539 | 56,110 | 7,457 | 8,613 | 53,210 |
| Pen Break | 8,691 | 10,251 | 67,550 | 8,766 | 10,326 | 64,210 |
| Last Call | 10,373 | 12,053 | 80,940 | 10,448 | 12,128 | 77,950 |
| Championship | 12,175 | 13,868 | 89,380 | 12,250 | 13,691 | 86,840 |

Clear is the first card with the heart bonus in the direct build. Mixed takes 14,011 frames with 787 crystals, an eight-link blast and four hearts at the end. Fast takes 13,834 frames with 773 crystals, a six-link blast and four hearts. [A third recording](no-wave3-xp.json) checks that even the Dozer can be beaten with no crystals during its stage.

## Historical Batch 2A play observations

These earlier routes describe the build before the cartridge feedback. See the [earlier trials](Playtest.md) for comparison.

- **Space and timing.** The Dock keeps its side switches and vent warnings. The last two Night Shift runners signal their lane before entering. Pen Break kept the earlier Surge duration after a shorter version squeezed a close-range build. Last Call uses the opposite half of the floor as a way around four marked pairs of enemies. Each lane offers three stacked pairs of crystals.
- **Last Call.** At Fast Cast 1, Mongo 1 and Dash Blast 2, a fixed square with alternating buttons collected 102 crystals, spent 74.3% of the wave in Surge and finished with one heart for 10,950. Chasing drops every five ticks earned 13,660 with three hearts and 87.4% Surge. A steered return through all four warnings kept four hearts for 12,730.
- **Boss incentives.** At two Mongo ranks, a matched Dozer entry of 5,770 and four hearts paid 10,670 on a 125-tick finish and 9,170 on a 527-tick detour. Both kept all hearts. In Championship at ranks 1/1/2, a first-star clear earned 10,350 with four hearts. The square needed three openings and kept three hearts for 8,270. Both rushes lock separately. A new chime distinguishes the star from the brake.
- **Viability.** Seven direct cold runs with a crystal-seeking controller cover all seven third-pick distributions and all six final configurations. Totals ranged from 84,930 to 88,710. The fixed 40-tick square with independent 72-tick ability presses also cleared both late waves on all six builds. Its Last Call results left only one or two hearts. Timing, rank choice and route still matter. These deterministic trials cannot predict first-time player enjoyment.

## Measurements and boundaries

The table describes the 256 KiB **local direct cartridge**. Its three game banks use 35,330 bytes, with 745 bytes in ROM0. The direct build keeps a session high.

| Resource | Used | Remaining in allocation |
| --- | ---: | ---: |
| Bank 2, code and tables | 13,748 B | 2,636 B |
| Bank 5, tiles, shutters, colors and music | 11,214 B | 5,170 B |
| Bank 12, nine maps and attributes | 10,368 B | 6,016 B |
| WRAM0 game span | 3,648 B, including 1,000 B padding | 192 B before the common stack |
| WRAM bank 1 | 576 B card colors, 16 B call routine, 205 B state, 256 B stack | 3,043 B |
| VRAM bank 0 | 4,048 B for 253 tiles, 1,152 B for maps | 2,992 B total |
| VRAM bank 1 | 4,096 B for 256 tiles, 1,152 B for attributes | 2,944 B total |

The [integrated collection](../arcade/README.md#quiet-screens) uses 12,322 bytes of bank 2, leaving 4,062 bytes. The shared cards live in fixed ROM. Bank 5 contains 11,017 bytes and bank 12 matches the direct build. Three more unsigned background patterns fit in VRAM bank 0. All unsigned object slots in bank 1 are in use. The collection reserves the next 2,048 bytes of each bank for pause and result cards. Keep the bank call at $d240, the 16-byte DMA routine in HRAM and the stack starting at $dfff.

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
