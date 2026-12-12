# Goddamnit Donut Arcade

[Player guide and automatic saves](Menu-review.md) · [Design decisions](Design.md) · [Art direction](Art%20direction.md) · [Editable artwork](Masters.md)

GitHub main includes the illustrated launcher. A advances from dedication to title, picker, map and game. Start on a later wave opens its power setup. Select returns from a game to the same picker row. Start pauses during play.

- [Magic Missile Mayhem](../magic/README.md) · [18 rooms](../magic/Rooms.md)
- [Royal Court Chaos](../survival/README.md) · [9 waves](../survival/Waves.md)
- [Princess Puddle Jumper](../crossing/README.md) · [9 boards](../crossing/Boards.md)

## Build and verify

Use the [project environment](../README.md#build-and-verify) and run `make arcade arcade-report` and `make check-menus`. The integrated build assembles each game with `COLLECTION` defined. The direct development ROMs build from the same sources with a standalone shell and session scoring. Their recordings supply controller inputs for the integrated menu checks.

[Resource accounting](resources.py) verifies cartridge flags, checksums, bank ownership, tile limits and unused ROM fill in `build/arcade/resources.json`. Use `make arcade-inventory` when editable masters change. The older `check-arcade*` scripts describe `v0.2-collection` and assume the former selector and session scoring.

## Cartridge and banks

This is a native 160 × 144 color-only cartridge with an [MBC5 mapper](https://github.com/gbdev/pandocs/blob/master/src/MBC5.md), type `$1b`, color flag `$c0` and 8 KiB battery RAM. Only the standalone builds use type `$19` without RAM. The [Codex cartridge product description](https://openai.com/supply/product/modretro-codex-cartridge/) supplies the 4 MB planning limit. The build limits addressing to 256 banks of 16 KiB. It leaves the ninth bank bit clear and pads only to a standard ROM size that covers the highest assigned bank. Padding is not allocated content.

| Banks | Responsibility |
| --- | --- |
| 0 | Header, [boot and dispatcher](main.asm), input, [selector](menu.asm), [cold opening](opening.asm), copy and transfer helpers |
| 7 | Dedication and title plates, tile lettering, palettes, badge animation and selector maps |
| 1, 4, 8–11 | Magic home, common art and room-local maps, colors and patterns |
| 2, 5, 12, 15 | Survival home, actor sheet and wave assets |
| 3, 6, 16–27 | Crossing home, common tiles and per-board data |
| 13–14 | Trophy labels, progress text and inscriptions |
| 28–31 | Illustrated maps and trophy room art |

The ranges are planning boundaries. Check the map for the banks that actually contain sections. The size limit for each home bank is 16 KiB even if most of the cartridge is empty. Move infrequently used tables and art into data banks first. Keep the hot simulation in the mapped home bank. A future code overlay must call through fixed code and restore the correct bank on every exit.

[The assembler interface](api.inc) defines game IDs and bank IDs. A game keeps its home bank at `$4000–$7fff`. The `BANK_COPY` macro passes the source bank, HL source, DE destination and up to 8,191 bytes to fixed ROM. `ArcadeCopy` switches banks only from ROM0 and restores the home bank before returning. HL and DE advance to the end. There is no interrupt-driven bank switching. All games poll the display and keep interrupts disabled. Any future interrupt-driven audio will need to preserve this contract.

## Transition contract

The dispatcher resets the stack, sound and display state before handing control to a game. Magic and Crossing run at normal speed. Survival uses double speed. The menu uses two pattern banks and two maps for page turns with the LCD active. Launch waits for neutral input. Select takes priority and is sampled during long transfers. The picker waits for release on return. Cold boot loads the automatic profile and shows the dedication. The dispatcher preserves its three WRAM bank 1 pages at `$d400–$d6ff` across game launches. Direct builds skip the launcher.

Three little-endian packed decimal bytes store six digits in tens with an implied final zero. The maximum display is 9,999,990. See [the profile guide](Menu-review.md) for save boundaries. Never test against a player's save. Hardware writes, erases and save tests require Joe's authorization.

The [profile](save.asm) loads the previous best on stage entry, compares only a successful attempt and recomputes the total from the individual records. [Court](../survival/powers.asm) validates each saved combination against the stage budget. [Puddle](../crossing/play.asm) commits each distinct gate and retires the checkpoint on the third. The [trophy master](trophies.py) supplies both shelves and all 18 inscriptions.

### Score capacity

Magic's [room bounds](../magic/Rooms.md) total 128,000. Puddle's [board bounds](../crossing/Boards.md) total 11,940. Two perfect gates fit in a single packed byte at 840 points.

Court also fits the seven-place display. A deliberately loose ceiling allows one ordinary admission per timed tick (10,800), four initial attempts per wave, six extra dock calls and 38 boss reinforcements. A ten-tick ring can see at most 14 ordinary enemies, a boss, ten normal arrivals and two dock extras. Even paying every ordinary kill and crystal at double value plus the largest such chain bonus, then adding all boss and heart awards, gives 6,752,260. Actual runs score much less. XP starts at zero per wave.

## Timing and memory

The games share a `SECTION UNION` at `$c000` and a DMA routine at `$ff80`. Only the active game owns those bytes, tile banks, palettes, OAM and sound channels. The selector and dispatcher reserve HRAM above the DMA stub. Magic and Crossing start SP at `$d000`, Survival at `$dfff`. Reserve the top 256 bytes of each active 4 KiB window. The stack numbers in tests are sampled lower bounds. Six additional switchable WRAM pages remain unused. Give any new pages explicit ownership and cleanup.

Treat 40 total objects and ten per scanline as hard limits. Prioritize Donut and live hazards, then decorative feedback. Changing the color palette or moving art to another VRAM bank does not create sprite slots. [Pan Docs on object selection](https://github.com/gbdev/pandocs/blob/master/src/OAM.md)

A [normal blanking interval](https://github.com/gbdev/pandocs/blob/master/src/Rendering.md) is ten lines of 456 display dots. Double speed gives Survival more CPU time without lengthening this interval. Budget [synchronous VRAM transfers](https://github.com/gbdev/pandocs/blob/master/src/CGB_Registers.md) separately. A low sampled LY in one emulator can understate the cost. Verify the busiest transfers in a timing-aware second core, including the first frame of a board, full card maps, sprite uploads and the frame that restores gameplay.
