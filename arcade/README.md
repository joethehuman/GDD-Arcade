# Goddamnit Donut Arcade

The collection boots straight to three challenges. Up and Down choose a game. A or Start turns the row gold. Release the pad to play. **Select returns to the menu from anywhere in a game**, including pause, a loss and a score screen. The menu keeps your selection and each game's best. Starting a game from the menu begins a fresh run. Reset or power-off clears all three records.

| Challenge | How to play | What earns another try |
| --- | --- | --- |
| [Magic Platformer](../magic/README.md) | Left and Right steer. B traps. Tap A for a short hop or hold for height. Land on the blue orbs. Down drops through a shelf. | Set up a chain across several heights. |
| [Arcade Survival](../survival/README.md) | Move in eight directions. Auto-cast targets enemies. A dashes and B fires Nova. Collect XP and choose a power between waves. | Change the build and time a counterattack after the Dozer hits a wall. |
| [Dungeon Crossing](../crossing/README.md) | Hop with the D-pad. Tap again after boarding a raft. Light three gold gates in each yard. | Get all nine without a miss, then take faster lines. |

Start pauses in play. A retries a loss. In the local preview use the arrows, Z for A, X for B, Enter for Start and P for Select. The individual ROMs keep their original controls. In the collection, use Up and Down for Survival upgrades because Select always leaves.

## Build and verify

Use RGBDS 1.0.4, Aseprite CLI and Python with Pillow. Use the ModRetro Python environment with PyBoy 2.7.0 for the scripted checks. As with the adventure, make accepts `RGBDS` as a directory prefix ending in a slash, `ASEPRITE` as an executable path and `PYTHON` as the Python executable. From the source root run the commands needed for the change.

```sh
make arcade
make arcade-report
make check-arcade
```

- `make arcade` builds `build/arcade/arcade.gbc`, its map and symbols. A plain `make` still builds the [adventure](../README.md). No gameplay assets or code are fetched at build time.
- `make arcade-report` checks the combined header and writes [the resource accounting](resources.py) to `build/arcade/resources.json`. It measures occupied linker sections, including alignment holes inside a section. It reports unoccupied bytes separately from unaddressed cartridge capacity.
- `make check-arcade` links all four targets, then runs the focused [integration check](check.py). The three standalone checks can also run independently using `make check-magic`, `python survival/check.py` and `python crossing/playtest.py --checks`. Their input traces are separate files.
- To check a review copy against this exact link, run `python arcade/check.py "/path/to/copy.gbc"`. It requires the same bytes and symbols. The full combined joypad trace, menu snapshots, win screens and measurements stay under `build/arcade/`.
- For keyboard play on the local ModRetro setup, use `node tools/preview.mjs build/arcade/arcade.gbc` with the same environment as the adventure. The player prints its loopback URL and cartridge digest. Keep an active player's previous session open until they finish.

## How the cartridge works

[The fixed dispatcher](main.asm) owns the CGB header, cold boot, menu, reset, score slots, and MBC5 writes. [The interface](api.inc) is pre-included with RGBDS only when building the collection. Each game is its own object file. The linker places code at its actual execution address. Game-private names such as `wStage` may occur twice in the combined symbol listing. Use the matching standalone symbol file for private RAM labels. The integration test verifies their addresses against the combined link.

The image is CGB-only (`$c0`), MBC5 (`$19`), 128 KiB (`$02`) with no cartridge RAM (`$00`). The dispatcher keeps the high ROM bank bit clear and uses the low eight bits for banks 1–255 on a 4 MiB layout. Bank 0 stays mapped. Changing the switchable window while running from that window would replace the next instruction. All changes happen in fixed code. Each launch jumps to an exported entry point. A return discards the previous stack.

| Bank | Contents | Occupied bytes | Free bytes |
| --- | --- | ---: | ---: |
| 0 | Header, reset, bank transfer, input, menu logic | 938 | 15,446 |
| 1 | Magic program, maps, palette and encounter data | 9,891 | 6,493 |
| 2 | Survival program, boards and live tables | 9,999 | 6,385 |
| 3 | Crossing program, lane phases and colors | 11,979 | 4,405 |
| 4 | Magic tiles | 3,392 | 12,992 |
| 5 | Survival tiles | 4,352 | 12,032 |
| 6 | Crossing tiles and three stages | 8,233 | 8,151 |
| 7 | [Menu artwork](menu.py), maps and palettes | 3,920 | 12,464 |

The linked content totals **52,704 bytes**. Shared and menu content uses 4,858, Magic 13,283, Survival 14,351 and Crossing 20,212. Of the 131,072-byte file, 78,368 bytes are padding. A 4 MiB target has another 248 complete banks outside this image. The fixed-bank free count includes the 256-byte vector area. Keep that available for entry points and interrupt handlers. The contiguous free tail in bank 0 is 15,190 bytes.

Each game keeps per-frame tables in its home bank. The `BANK_COPY` macro passes a source bank, a source pointer in HL, destination in DE and a compile-time length to ROM0. The routine restores the active game's bank before returning. Transfers are synchronous and limited to 8,191 bytes per call. Split larger resources. Crossing copies its gate and lane data, then its maps, into separate work areas from a single contiguous stage record. Sample Select even across frame-spanning loads. Keep large live transfers outside the rendering deadline.

### Boot, game and menu boundaries

1. Boot disables interrupts and clears the session bytes. The menu selects Magic initially. It waits for all controls to be released before treating any input as new. Navigation alters the background attributes. A and Start give immediate palette and sound feedback, then wait for a neutral pad.
2. The dispatcher mutes the APU, waits for VBlank before disabling an active LCD, resets registers, and restores normal CPU speed. It empties both active WRAM windows with an empty stack, the working HRAM, both VRAM banks, OAM, wave RAM and both color palette sets. It selects WRAM bank 1 and leaves external cartridge RAM disabled.
3. The destination reloads its own tiles, palette, DMA code, sound setup and initial scene. Magic and Crossing run at normal speed. Survival switches to double speed. The programs poll the display directly with interrupts disabled. No interrupt can enter a game through a bank that has already been replaced.
4. Each game restores its own two-byte high score after clearing its local state. A game observes Select in its normal frame loop. Magic and Survival also sample Select during multi-frame loads, without modifying the game's edge-triggered pad history. `ArcadeExit` copies only the native best back to the game's slot, resets the stack, and takes the same cleanup path as launch.
5. In HRAM, `hArcadeGame` is zero in the menu and 1–3 in a game. `hArcadeChoice` retains the selected row. `hArcadeBest` holds three little-endian words in menu order. Magic and Survival use packed decimal tens. Crossing uses binary tens. The menu converts those values only for display. `hArcadeReady` is one when the menu accepts fresh input.

There is no persistent save path or battery assumption in this prototype. Retaining a record across game switches proves only powered-session retention. Verify the specific cartridge's mapper and nonvolatile storage independently before designing save data. Treat any physical write, save test or erase as a separate decision.

### RAM and display budgets

The programs use the same `SECTION UNION` for their work at `$c000` and DMA code at `$ff80`. Only the active game owns those bytes, the tile banks, palettes, OAM and audio channels. The table uses the three-stage routes. Data counts exclude page alignment. The WRAM0 span includes that alignment. Tile counts are 8×8 patterns in VRAM banks 0 and 1. VRAM counts include the visible map and attribute rows the game initializes.

| Active module | WRAM0 data / span | WRAM bank 1 data | Tiles 0 / 1 | VRAM bytes 0 / 1 | Peak objects / line |
| --- | ---: | ---: | ---: | ---: | ---: |
| Menu | 0 / 0 | 0 | 96 / 0 | 2,112 / 576 | 0 / 0 |
| Magic | 440 / 536 | 0 | 135 / 77 | 3,312 / 2,384 | 23 / 8 |
| Survival | 2,648 / 3,648 | 709 | 128 / 144 | 3,200 / 3,456 | 36 / 10 |
| Crossing | 1,417 / 1,664 | 0 | 94 / 192 | 2,080 / 3,648 | 9 / 6 |

- The largest overlaid area ends at `$ce3f`. The linker protects 256-byte stack regions at `$cf00` and `$df00` in WRAM bank 1. After those reservations, 192 bytes are free in WRAM0 and 3,131 in WRAM bank 1. Six more switchable 4 KiB WRAM banks remain unused. New state in those banks needs explicit ownership and clearing.
- A and C start SP at `$d000`. B starts at `$dfff`. On the demonstrated runs, nonzero stack bytes reached at least 14, 12 and 8 bytes deep respectively. These are sampled lower bounds. Protect the reserved regions when adding nested calls.
- HRAM reserves 16 bytes for the active OAM transfer routine and 11 bytes for the session. 100 bytes remain. This is separate from the 160 bytes of hardware OAM.
- The busiest Survival line already reaches the ten-object limit. Keep hostile hitboxes visible and use backgrounds for more effects or scenery. Recheck the active layout against the 40-object limit after each art change. Free VRAM alone does not add sprite or scanline capacity.

## Regression evidence

The clean PyBoy routes require ordinary controller inputs. After matching the boot delays, the check compares every 160×144 framebuffer from standalone frame 80 through the final card, plus enabled OAM, readable sound controls `$ff10–$ff25`, phase and scores. It also checks the active tick counter and RAM cleanup. It confirms all nine ordered pairs of launches, every same-game relaunch, cold boot with held buttons, a held choice, normal play, pause, natural deaths and returns from all three finales. Eleven short Select probes cover the loading gaps and the Dozer.

| Game | Compared frames | Final best | Latest sampled active logic line |
| --- | ---: | ---: | ---: |
| Magic | 1,805 | 18,360 | 43 |
| Survival | 4,174 | 19,760 | 69 |
| Crossing | 3,434 | 3,390 | 54 |

All 9,413 compared pictures matched. No active update was skipped. The latest Crossing stage change reached line 117, before VBlank at 144. Sound controls and menu silence are checked in emulation. Physical speed changes, sound, display contrast, controller feel and the urge to play another round still need a Chromatic playtest.

## Continuing development

The import bases are Magic `9db4b78`, Survival `9f8ea2a` and Crossing `e80b812`. Keep development on the individual branches and the combined work on `arcade/integration`. The adventure remains intact in the same repository. To integrate new work, inspect the change since the last imported commit in that game's directory. Apply the relevant changes to the integration worktree while retaining its menu hooks, overlay declarations, asset bank sections and distinct replay paths. Record the new import point in the commit. Preserve [upstream credits](../CREDITS.md) and the [license](../LICENSE).

Build the affected standalone inside the integration checkout and compare it byte for byte with its intended independent revision. When changing a level, record a new legal route and update the corresponding expected score. Re-run the collection check and resource report. Review the exact resulting ROM and keep its source ID, hash and evidence together.

The first expansion step is more switchable data for new stages or songs. Keep the active simulation local. If a home bank fills, move infrequently used setup data into an asset bank or use a fixed-bank call that restores the caller's bank. A future interrupt-driven music player must preserve the active bank as well. If the ROM grows past eight banks, add the new sections to the ownership table in `resources.py`, then check the new size code and padding.

The menu uses the existing type, gold, violet and mint with both characters from the editable dungeon master. A later shared dedication, title and short broadcast cue can sit before the menu without changing the games. Keep future achievements or viewer totals separate from stage checkpoints and the three native score records.
