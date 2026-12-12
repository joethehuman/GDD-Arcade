# Arcade Survival

A standalone 32 KiB Game Boy Color prototype. Survive 20 seconds, pick a power, survive another 24 seconds, then take a second power into the final wave. The Dozer enters after 12 seconds. Defeat it to finish. All three arenas use the full 160×144 display.

| Input | Effect |
| --- | --- |
| D-pad | Move in eight directions and run over blue XP crystals. Magic seeks the nearest enemy automatically. |
| A | Dash through a crowd. A tap with no direction uses the last heading. The cyan bar refills in 64 frames. |
| B | Nova damages a circle around Donut. The violet bar refills in 240 frames, shortened by 12 per crystal. |
| Start | Pause or resume. During the last wave, the pause card explains the Dozer. |
| After a wave | Up or down picks Fast Cast, Mongo or Dash Blast. Press A to take it. Choose the same power twice to strengthen it. |
| After losing | A retries the same wave with full hearts and the entry score, XP total and powers. B starts a new run. |
| After winning | A plays again. The best score survives until the game resets or powers off. |

A six-crystal Surge doubles kill and collection points for 156 frames, speeds up casting and instantly refills Nova. Dash has a wider pickup radius. A single blast that catches multiple enemies awards increasing bonuses, so drawing a crowd together is worth the risk. Each remaining heart at a wave clear adds 100 points. Every wave begins with four hearts.

Fast Cast reduces the 20-frame spell interval to 14, then 10. Mongo orbits and bites, with a second companion on the next upgrade. Dash Blast adds an explosion at the landing point. A second upgrade increases its radius and power. A full Nova takes priority while active. Wait for the Dozer to mark its line, step out of the way and close in after it hits the wall. The star over its head marks 35 frames of double damage.

## Build and verify

Use RGBDS 1.0.4, Aseprite CLI, Pillow and PyBoy 2.7.0. The top-level Makefile accepts the same `RGBDS`, `ASEPRITE` and `PYTHON` overrides as the campaign.

```sh
make survival
python survival/check.py --variants
```

The cartridge is `build/survival/arcade-survival.gbc`. The matching map and symbols are alongside it. The check accepts `--rom PATH` to verify a copied cartridge with those same symbols. It reads memory to observe the game and uses only joypad input to play. [The hand-steered clear](clear.json) is a sequence of frame counts and complete held-button sets from cold boot. The checker also writes it to `build/survival/clear.json`.

The cartridge uses the campaign's [Dungeon Tiles](../art/Dungeon-Tiles.aseprite), [pad reader](../src/input.asm) and [sound routines](../src/sound.asm). Editable new 8×8 patterns, colors and layouts are in [assets.py](assets.py). The adventure, its default build and [upstream credits](../CREDITS.md) remain intact.

## Playtest notes

- **Original build, `ea5be48`.** Standing still could clear the first wave. Firing Nova from the center could beat the entire game. Crystals accumulated at the edges and hid the movement incentives.
- **First pass, `b12c67f`.** Staggered enemy packs replaced the steady trickle. Spawns are separated from Donut by at least 48 pixels on one axis. A smaller Nova, timed crystals, longer pickup reach during a dash and cooldown refunds encourage an active route. The revised first wave defeated the idle player in about eight seconds.
- **Second pass, `5817137`.** The initial walk test also exposed free pickups from holding a direction against the edge. Collection now requires displacement. Distinct tints show a hit, invulnerability and Surge. A denser Nova ring and multi-enemy bonus reward risking a close cast. The game ignores accidental purchases, resets and score dismissals for 16 frames after changing cards. A retry is immediate.
- **Final pass, `14f8cd1`.** Axis-only charges often missed without a dodge. The boss now freezes a visible target for 35 frames, rushes along the marked line and takes double damage at the wall. Five observed charges passed within two pixels of the marked point.

The final hand-steered replay chose Mongo and Dash Blast, took four visible contact hits, and scored **19,760** with 176 XP and two hearts. It finished without retries. State changes occur at emulator frames 222, 1,423, 1,577, 3,018, 3,204 and 4,096. The Dozer appears at 3,925. The final score remains visible through 4,253. Active play advanced every frame. Peak object counts were 36 for a frame and 10 for one scanline. Checks also covered eight-direction movement, cooldowns, pause, input guards, retries, score restoration and a new game retaining the session best. Automated input routes cleared all nine ordered power combinations. Idling, holding a single direction, and repeatedly casting Nova from the starting tile lost wave one. Idling with each first upgrade also lost wave two.

The [no-pickup finale](no-wave3-xp.json) tests whether the boss can be beaten after missing every crystal in wave three. Fast Cast and Mongo entered the last wave with 110 cumulative XP. The run finished with the same 110 XP, two hearts and 17,500 points. This route was planned by exploring alternative inputs from emulator checkpoints and verified from a fresh boot with buttons alone. Run `--variants` to reproduce this check and the other build choices.

| Artifact | Identifier |
| --- | --- |
| Gameplay source | `14f8cd10df52f8a0e8ea4c0d681a3e1260c2cf67` |
| Cartridge SHA-256 | `06e37e8c441f4966fcc56fef2c3a44f3a0efdcbb50f939b4616b61e9dc4748c5` |
| Clear tape SHA-256 | `173672515dc4fca345cd27e131e8b302501de21b3a128a175d855a0eb5a6dd98` |

Only emulation was tested. At full scanline capacity the renderer favors Donut, the Dozer and live enemies over decorative sparks. Mongo can orbit past a screen edge. The arena layouts are open and enemy entry patterns repeat. The upgrades, timing and score chase provide most of the replay variation. First-time human readability, speaker sound and physical controls still need a Chromatic playtest.
