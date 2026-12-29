# Royal Court Chaos

Clear 33 waves and four boss fights in nine arenas. Auto-cast buys space, crystals refuel Nova and the four bosses reward a well-timed change of direction. Read the [stage specifications](Waves.md) for layouts and timings, and the [art inventory](Art.md) for editable masters, silhouettes and palette rules.

## Controls and decisions

| Input | Effect |
| --- | --- |
| D-pad | Move in eight directions. Donut’s single auto-cast aims for the nearest enemy. Cross a cyan crystal to collect it. |
| A | Dash up to 32 pixels through a crowd. A neutral tap uses the last heading. A flush hit into a wall spends nothing. Turn within five ticks to redirect it. Recharge in 64 ticks. |
| B | Nova starts ready and bursts around Donut. Recharge in 240 ticks, shortened by 12 per crystal. |
| Start during play | Pause on Resume. In the collection, B closes pause. Down then A opens the map. Down twice then A opens Controls and shows the active power. B returns to pause. A or Start resumes from Controls. |
| Select | Return to the same picker row. The standalone build returns to its own opening. |
| Court map | A plays the selected stage. Start opens Upgrades. B returns to games. |
| Royal Favor | After wave 2 in stages 4–9, use Up and Down to preview the three free choices and A to take one. |
| Clear or loss | A advances or retries a loss. After a Stage 9 win, A returns to Games or opens the [ending](../arcade/Menu-review.md#grand-champion). Start opens Upgrades. B returns to the current map stop, where A replays the stage. |
| Upgrades | Up and Down move the arrow. A buys one level. Start equips a power you own. B returns to the same screen you came from. Purchases and equipment save immediately. |

**One power across all nine stages.** The Court total adds the best score from each cleared stage. Each [milestone](../docs/Court-economy.md#milestones) pays one upgrade point, up to 15. A better replay can earn points. A tie, lower clear or loss cannot. Buy two levels per power in any order. Dash Blast costs 1 then 2, Mongo 2 then 3 and Fast Cast 3 then 4. Your first purchase equips automatically. Switching is free. You can keep unspent points and play whenever you like.

The collection goes straight to the first bell. Each stage starts with three full hearts and fresh score, crystal and chain counters. [The automatic save](../arcade/Menu-review.md) keeps the best clear of each stage. The direct build restores the cumulative entry score, crystals, chain record and powers on retry. It keeps a session best and offers another run after the win.

Dash and Nova show a gold button when ready and an outline with a filling bar while charging. Every sixth crystal fills Nova and starts a Surge. It halves the spell interval and doubles ordinary kill and crystal points for 156 ticks in stages 1–7 and 96 ticks in stages 8–9. The two late stages offer extra crystal trails. Pass within 11 pixels of a crystal on foot or 23 while dashing. The clear screen gives trophies and upgrade points separate rows. In Upgrades, the arrow previews the highlighted power. At LV1, the preview compares the first and second levels.

A short release guard filters out Nova taps before B can leave a result for the map. A six-tick guard keeps a last dash from skipping the clear. Release held inputs before pressing again. The direct build still offers choices after stages 1, 2, 4 and 6 and combines the selected effects.

The top row shows hearts, the current wave and a count of seconds, enemies or crowns left. In a duel, the boss name, health bar and armor or damage symbol take the place of the objective. The lower row holds Dash, Nova, multi-kills, Surge and six crystal sockets. Pause to see your score. A gold 2× means double ordinary points. In Hunts and duels the bolt indicates faster casting.

**Recovery.** When you are hurt, a red heart can take the place of a crystal or crystal stack. It restores one heart up to three, with all the same crystal rewards. The crowd clears between waves. You can still move and collect remaining drops. The [scheduled recovery stops](Waves.md#stage-routes) restore a missing heart on top of the pickups. A free Royal Favor gives you a quicker dash, longer reach on foot or another second of Surge for this attempt.

**Points and retries.** See [Court points](../arcade/Menu-review.md#court-points) for every award. If you lose the last heart in any wave or at a boss, press A to start at Wave 1 of that stage. Purchased upgrades, equipment and previous records stay with you. Stage points, charge, Surge, Royal Favors and temporary trophy progress start fresh.

**Powers take effect as soon as you play.** Fast Cast reduces the 20-tick spell interval to 14. At MAX it takes 12 ticks in waves and 10 in boss fights. Surge halves each interval. The collection map shows the equipped rank or **NO POWER** if you have points and no power equipped. One Mongo orbits and bites at LV1. At MAX, Clockwork Triplicate sends three matching Mongos around Donut. Each can choose a different target. Dash Blast detonates at the end of a dash, making the landing point a tactical choice. Level two doubles the damage and widens the radius. An active full Nova takes precedence.

## Reading a boss

When the score freezes, watch the boss. In Stages 3, 6 and 8, a badge and alarm announce a charge. The boss keeps tracking Donut during the windup. When the flash holds steady the direction is set. Step across the charge or dash through it. The boss always travels in a straight line once moving.

| Stage | Dodge | Counterattack |
| --- | --- | --- |
| 3 · Murder Dozer | Sidestep one direct rush. | Close in after the wall crash. The gold star gives **2×** damage. |
| 6 · The Keeper | Let the shield turn toward you, then cross behind the lunge. | The shield absorbs half of front damage. Follow the arrow around back. During recovery the arrow turns into **2×** when you reach the opening. |
| 8 · Championship | Dodge the first charge, then change direction on the second. It leads your movement. Below half health, expect a faster third charge straight at Donut. | The shield blocks automatic bolts. Nova, Mongo and Dash Blast still work. Wait for the **gold star** after the final crash for **3×** damage. |
| 9 · Hunting Grounds | Dodge VRAH’s landing when the corners thicken. Red hooks warn of a second mark. Cross the line of the three thorns. | The open shell and gold star mean **2×** for every attack. Grab the two drops at the sides. |

The stripes on the Champion’s shield show which rush is coming. A short brake between rushes leaves the armor closed. Only the star starts the 54-tick window for triple damage.

In [Hunting Grounds](Book5.md) the orange raptor crouches before springing along the direction it expected you to go. Changing course beats it. Try the same turn against VRAH. Keep casting as you dodge. With Mongo, brush past the open shell. With Dash Blast, finish a dash alongside it. Save Nova for the star if you can.

## Build and reproduce

Use RGBDS 1.0.4, Aseprite CLI, Pillow and PyBoy 2.7.0. The top-level Makefile accepts the campaign's `RGBDS`, `ASEPRITE` and `PYTHON` overrides.

```sh
make -j1 check-court
python survival/check.py --variants
python survival/button_check.py
python survival/dock_check.py
python survival/score_check.py
python survival/oam_check.py
python survival/corner_check.py
python survival/campaign_check.py
```

The direct cartridge is `build/survival/arcade-survival.gbc`. The map and symbols are alongside it. `check.py --rom PATH` can verify a copied image. `make arcade` assembles those gameplay sources with the collection save and cards. See the [master inventory](../arcade/Masters.md) for the editable art sources. Use the relevant checks for the change. The optional `--pressure` sweep in `campaign_check.py` is for a wider balance study.

The [collection check](../arcade/check_court.py) starts with a blank test cartridge, buys Fast Cast after stages 2 and 5, clears all nine stages and replays Murder Dozer with Mongo. A second pass independently counts all rewards, checks cast intervals, Nova refills and the wave HUD, and compares the final save. Four boss losses check a fresh Wave 1. The routes cover buying and equipping Mongo, keeping that choice through power-off and re-earning the full Stage 6 and 9 scores. The reference clear takes 35,587 gameplay ticks and earns 112,290 points. On earlier records, Mongo can still earn Bite Club in Stage 8 or 9 without improving a best. See `build/arcade/court.json` for each objective and its totals.

The direct recordings start from power-on with held-button sets. Route discovery used game state for observation. Playback uses no memory edits or saved states. [Mixed](clear.json) takes Mongo, Dash Blast, Fast Cast and Mongo. [Fast](fast-cast.json) takes Fast Cast twice and Dash Blast twice.

| Direct recording | Frames | Final score | Crystals | Hearts left |
| --- | ---: | ---: | ---: | ---: |
| Mixed | 37,854 | 114,560 | 1,635 | 2 |
| Fast | 37,033 | 114,560 | 1,525 | 3 |

[A third recording](no-wave3-xp.json) checks the Dozer without collecting any crystals during its stage.

The [corner check](corner_check.py) tests both headings at every corner, including a change of direction after the Champion commits. The [visibility check](oam_check.py) compares each rush against its original straight path and checks the actual shield, star damage and warning badges on two complete routes. It also checks all nine hunter tiles, every landing corner, thorn and star, including the bottom edge. It reconstructs Mongo’s orbit from the clock and compares the hit centers, bank, pose and facing with physical OAM.

## Historical Batch 2A play observations

These earlier routes describe the build before the cartridge feedback. See the [earlier trials](Playtest.md) for comparison.

- **Space and timing.** The Dock keeps its side switches and vent warnings. The last two Night Shift runners signal their lane before entering. Pen Break kept the earlier Surge duration after a shorter version squeezed a close-range build. Last Call uses the opposite half of the floor as a way around four marked pairs of enemies. Each lane offers three stacked pairs of crystals.
- **Last Call.** At Fast Cast 1, Mongo 1 and Dash Blast 2, a fixed square with alternating buttons collected 102 crystals, spent 74.3% of the wave in Surge and finished with one heart for 10,950. Chasing drops every five ticks earned 13,660 with three hearts and 87.4% Surge. A steered return through all four warnings kept four hearts for 12,730.
- **Boss incentives.** At two Mongo ranks, a matched Dozer entry of 5,770 and four hearts paid 10,670 on a 125-tick finish and 9,170 on a 527-tick detour. Both kept all hearts. In Championship at ranks 1/1/2, a first-star clear earned 10,350 with four hearts. The square needed three openings and kept three hearts for 8,270. Both rushes lock separately. A new chime distinguishes the star from the brake.
- **Viability.** Seven direct cold runs with a crystal-seeking controller cover all seven third-pick distributions and all six final configurations. Totals ranged from 84,930 to 88,710. The fixed 40-tick square with independent 72-tick ability presses also cleared both late waves on all six builds. Its Last Call results left only one or two hearts. Timing, rank choice and route still matter. These deterministic trials cannot predict first-time player enjoyment.

## Measurements and boundaries

The table describes the 256 KiB **local direct cartridge**. Its three game banks use 42,524 bytes, with 745 bytes in ROM0. The direct build keeps a session high.

| Resource | Used | Remaining in allocation |
| --- | ---: | ---: |
| Bank 2, code and tables | 15,649 B | 735 B |
| Bank 5, tiles, shutters, colors and music | 13,535 B | 2,849 B |
| Bank 12, maps, attributes, hunter code and art | 13,340 B | 3,044 B |
| WRAM0 game span | 3,648 B, including 1,000 B padding | 192 B before the common stack |
| WRAM bank 1 | 576 B card colors, 32 B call routines, 211 B runtime, 157 B encounters, 256 B stack | 2,864 B |
| VRAM bank 0 | 4,064 B for 254 tiles, 1,152 B for maps | 2,976 B total |
| VRAM bank 1 | 4,096 B for 256 tiles, 1,152 B for attributes | 2,944 B total |

The [integrated collection](../arcade/README.md#quiet-screens) uses 14,575 bytes of bank 2, leaving 1,809 bytes. The shared cards live in fixed ROM. Bank 5 contains 13,350 bytes and bank 12 matches the direct build. Two more unsigned background patterns fit in VRAM bank 0. All unsigned object slots in bank 1 are in use. The collection reserves the next 2,048 bytes of each bank for pause and result cards. Keep the bank calls at $d240 and $d250, the 16-byte DMA routine in HRAM and the stack starting at $dfff.

The [rendering budget](https://github.com/gbdev/pandocs/blob/master/src/Rendering.md) is 4,560 dots in VBlank. At double speed, [two 576-byte DMA transfers](https://github.com/gbdev/pandocs/blob/master/src/VDMA.md) take 1,152 machine cycles, before setup, palette work and [OAM transfer](https://github.com/gbdev/pandocs/blob/master/src/OAM_DMA_Transfer.md). Rearm the ten dynamic shutter tiles during a preceding card. Avoid adding new tile transfers to that first gameplay blank. Hunting Grounds transfers 112 patterns in its own VBlank before the stage opens. Live play replaces only changed cells, warnings, HUD, Donut's ramp, objects and occasional shutter poses.

## Batch 2A verification history

The figures and hashes below describe the earlier build. See the [Batch 3 results](../docs/Roadmap.md#batch-3-verification) for the integrated cartridge. [Current arrangements](arrangements.py) add 12 answer phrases and leave space for warnings.

- The 13,671-frame reference advanced on every play tick. All 18 contacts had a displayed enemy in range. Peak occupancy was 38/40 and ten per line. Latest sampled finish including transitions was LY 97.
- The debugger checks the physical object table after transfer. Across 24,630 live updates on two routes, every enemy occupied the expected object, pose and position. The then-current Mongo MAX route reached 40/40. Aim, movement to the predicted stop, stars, shield arrows and ordinary point freezes were checked. The six sockets stayed in place during 4,146 chain updates, including 577 with five crystals.
- `dock_check.py` verifies actual hatch pattern bytes and 18 retries. `score_check.py` uses a separate RAM-initialized arithmetic fixture for 99,990 + 30, the 104,340 checkpoint, retry, record comparison, the 9,999,990 score cap and 9,999 crystal cap. No injected totals appear in the recordings.
- Channel 3 plays three 64-pulse bass lines and a separate boss pattern, with rests around attacks and a 12–15 tick pulse. The two square channels separate casts from chimes and warnings. Noise accents impacts. Pause and loss mute the bass. Victory and loss use short endings. Emulator audio was checked at opening, shield duel and championship.

| Reproducibility | Value |
| --- | --- |
| Gameplay source | `2ded074fb38cba5af5eb23d7bd3167afecb133d7` |
| Batch 2A collection SHA-256 | `de6fad3ce4e33abbf7719584c59e840b1151c4bba9ad3464ac66115be4460230` |
| Direct ROM SHA-256 | `919f6bc2b9d1b8244f4eb5f20ac177d49d2bb5bf6ef4f58e0ed526cbc48d45f3` |
| Hand trace SHA-256 | `2508fd6e1bd2ea3667f0ac1a679b628bd37b94b970f0eb7ddfa2fcec38751158` |
| Fast Cast trace SHA-256 | `f3be64305fed8710f7b07eedeb732be0f8dd51895b22610a597795f70989e545` |

The ROM rebuilt byte-for-byte from a clean source archive. These are emulator observations. The LV1 orbit can cross the edge. MAX shifts the ring inward. Optional effects give way on a full row. A crystal can temporarily cover one door cell. Physical speaker balance, unprompted comprehension and replay appeal still need the Chromatic playtest. No cartridge was written.
