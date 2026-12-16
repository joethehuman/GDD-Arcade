# Goddamnit Donut Arcade

[Player guide and automatic saves](Menu-review.md) · [Design decisions](Design.md) · [Art direction](Art%20direction.md) · [Editable artwork](Masters.md)

A advances from dedication to title, picker, map and game. On the Court map, Start edits ranks for waves 2–9. Start during play pauses the game and offers Restart Board in Puddle. Select returns from a game to the same picker row.

- [Magic Missile Mayhem](../magic/README.md) · [18 rooms](../magic/Rooms.md)
- [Royal Court Chaos](../survival/README.md) · [9 waves](../survival/Waves.md)
- [Princess Puddle Jumper](../crossing/README.md) · [9 boards](../crossing/Boards.md)

## Build and verify

Use the [project environment](../README.md#build-and-verify) and run `make arcade arcade-report` and `make check-menus`. The [Makefile](../Makefile) assembles each game twice. The collection links `menu-*.o` with `COLLECTION` defined against one ROM0 dispatcher. Each direct ROM links its own `boot-*.o` and a single game with session scoring. [Menu checks](check_menus.py) reuse direct game routes and symbols, then [restart checks](../crossing/check_restart.py) exercise the collection and standalone board reset paths.

[Resource accounting](resources.py) verifies cartridge flags, checksums, bank ownership, tile limits and unused ROM fill in `build/arcade/resources.json`. Use `make arcade-inventory` when editable masters change. The older `check-arcade*` scripts describe `v0.2-collection` and assume the former selector and session scoring.

## Cartridge and banks

This is a native 160 × 144 color-only cartridge with an [MBC5 mapper](https://github.com/gbdev/pandocs/blob/master/src/MBC5.md), type `$1b`, color flag `$c0` and 8 KiB battery RAM. Only the standalone builds use type `$19` without RAM. The [Codex cartridge product description](https://openai.com/supply/product/modretro-codex-cartridge/) supplies the 4 MB planning limit. The build limits addressing to 256 banks of 16 KiB. It leaves the ninth bank bit clear and pads only to a standard ROM size that covers the highest assigned bank. Padding is not allocated content.

| Banks | Responsibility |
| --- | --- |
| 0 | Header, [boot and dispatcher](main.asm), input, [selector](menu.asm), [cold opening](opening.asm), [records](save.asm), [map logic](pages.asm), [trophies](awards.asm), [scorecards](scorecards.asm) and transfer helpers |
| 7 | Dedication and title plates, tile lettering, palettes, badge animation and selector maps |
| 1, 4, 8–11 | Magic home, common art and room-local maps, colors and patterns |
| 2, 5, 12 | Court home, actor sheet, shutters, palette and music routines, and wave maps. Bank 15 is reserved for Court. |
| 3, 6, 16–24 | Puddle home, common tiles and nine board banks. Banks 25–27 are reserved for Puddle. |
| 13–14 | Launch crown, trophy labels, progress text, inscriptions and the [signed card patterns](scorecards.py) |
| 28–31 | Illustrated maps and trophy room art |

The playtest links 291,346 bytes into a 512 KiB ROM. Home banks have 3,632 bytes free in Magic, 1,488 in Court and 6,883 in Puddle. Bank 31 has 1,106 bytes left. Fixed ROM has 4,636 bytes free after the vector reserve. The build leaves 192 bytes of WRAM0, 1,113 bytes of WRAM bank 1 and 26 bytes of HRAM unallocated. Check `build/arcade/resources.json` after changes.

Check the map for the banks that actually contain sections. The size limit for each home bank is 16 KiB even if most of the cartridge is empty. Move infrequently used tables and art into data banks first. Keep the hot simulation in the mapped home bank. A future code overlay must call through fixed code and restore the correct bank on every exit.

[The assembler interface](api.inc) defines game IDs and bank IDs. A game keeps its home bank at `$4000–$7fff`. The `BANK_COPY` macro passes the source bank, HL source, DE destination and up to 8,191 bytes to fixed ROM. `ArcadeCopy` switches banks only from ROM0 and restores the home bank before returning. HL and DE advance to the end. There is no interrupt-driven bank switching. All games poll the display and keep interrupts disabled. Any future interrupt-driven audio will need to preserve this contract.

## Transition contract

Cold boot loads signed type and ornaments, reads the automatic profile and shows the dedication. The menu draws into the other map and pattern bank before every page turn. On neutral input [the dispatcher](main.asm) resets the stack and workspaces, preserving the three profile pages at `$d400–$d6ff`. The launch note decays until the game initializes sound. Select can cancel even during tile uploads. The picker requires release on return. Magic and Puddle run at normal speed and Court at double speed. Direct builds skip the launcher.

[The transition](screen.asm) uses the signed crown and rules at `$9c00` with objects hidden. Each game uploads only unsigned patterns before switching the display. `BOOT_TILES` asserts alignment, the `$9000` boundary and a maximum of 128 blocks. The largest transfer starts immediately after waiting for VBlank. Reserve the signed patterns in both VRAM banks even when a game has the entire screen.

Three little-endian packed decimal bytes store six digits in tens with an implied final zero. The maximum display is 9,999,990. See [the profile guide](Menu-review.md) for save boundaries. Never test against a player's save. Hardware writes, erases and save tests require Joe's authorization.

The [profile](save.asm) loads the previous best on stage entry, compares only a successful attempt and recomputes the total from the individual records. The profile stays at `$d2`. Optional [unread markers](Menu-review.md#unread-trophies) use separate SRAM. The [trophy master](trophies.py) supplies both shelves and all 18 inscriptions.

- [Court](../survival/powers.asm) validates a byte per wave against its budget. The three ranks take two bits each. Bits 6 and 7 mark a pending or confirmed choice. The editor changes the selected wave only when the player confirms a complete allocation.
- [Puddle](../crossing/play.asm) commits each distinct gate and retires the checkpoint on the third. [Restart Board](../crossing/pause.asm) backs up the four-byte checkpoint and the order bits, clears just the current board and verifies the save before reloading the board. A failed write restores the checkpoint and leaves the attempt paused. A board with no stored progress can restart without a save.

### Score capacity

Magic's [room bounds](../magic/Rooms.md) total 131,200. Puddle's [board bounds](../crossing/Boards.md) total 11,940. Two perfect gates fit in a single packed byte at 840 points.

Court also fits seven places. Allow 10,800 timed ticks, 36 opening attempts, six extra Dock calls and 38 reinforcements. A ten-tick blast can touch at most 14 ordinary enemies, a boss, ten new arrivals and two Dock extras. Even budgeting 620 points per foe (double kill and crystal plus the largest chain increment), 24 extra crystals at 40, three boss bonuses at 4,500 and 36 hearts at 100 gives under 6.8 million. During duels crystals only fuel abilities. Earlier records keep their full value.

## Quiet screens

The [shared cards](scorecards.asm) use the signed background range at $9000–$97ff in both VRAM banks. The dispatcher installs the type and ornaments once at cold boot. The upper 20 patterns in bank 1 hold the current trophy title. The unsigned game sheets stop below $9000. The card uses $9c00, with sprites hidden. Bank 1 of WRAM holds the two map planes, credited gain, live crossing score and inks at $d700–$db89. These values never enter SRAM.

Both map planes cost 72 GDMA blocks. A new trophy name adds 20 blocks. Court can also restore ten dock patterns at double speed. Puddle restores its two HUD accent backgrounds before resuming play. Keep the HUD palette roles stable for [each game](../docs/Batch-3A.md). A record compares the before and after totals, including the seven-digit cap. The HRAM list holds at most 18 distinct trophy IDs. Opening a case consumes only that ID and clears the matching SRAM marker.

The [menu tests](check_menus.py) check both signed planes and the complete Magic and Court object sheets against the linked build. A pause and resume on the final stage of each game must preserve both tile banks.

| Game | Unsigned tile span, banks 0 / 1 | Transfer constraints |
| --- | --- | --- |
| Magic | 178 / 256 | The collection streams two 128-tile object blocks in separate blanks and loads colors alongside the first map. The direct build uses a short routine in the empty room buffer. |
| Court | 253 / 256 | The last object ends at $8fff. Keep the bank 5 call routine at $d240, directly above the 576-byte card attribute plane. Return to bank 2 before using the profile. |
| Puddle | 251 / 251 | Iron Tangle leaves five unsigned slots in each bank. The 16 bytes after the quick-gate count hold landing and audio state. Banked gates and provisional points remain separate. |

## Timing and memory

The games share a `SECTION UNION` at `$c000` and a DMA routine at `$ff80`. Only the active game owns those bytes, tile banks, palettes, OAM and sound channels. The selector and dispatcher reserve HRAM above the DMA stub. Magic and Crossing start SP at `$d000`, Survival at `$dfff`. Reserve the top 256 bytes of each active 4 KiB window. The stack numbers in tests are sampled lower bounds. Six additional switchable WRAM pages remain unused. Give any new pages explicit ownership and cleanup.

Treat 40 total objects and ten per scanline as hard limits. Prioritize Donut and live hazards, then decorative feedback. Changing the color palette or moving art to another VRAM bank does not create sprite slots. [Pan Docs on object selection](https://github.com/gbdev/pandocs/blob/master/src/OAM.md)

A [normal blanking interval](https://github.com/gbdev/pandocs/blob/master/src/Rendering.md) is ten lines of 456 display dots. Double speed gives Survival more CPU time without lengthening this interval. Budget [synchronous VRAM transfers](https://github.com/gbdev/pandocs/blob/master/src/CGB_Registers.md) separately. A low sampled LY in one emulator can understate the cost. Verify the busiest transfers in a timing-aware second core, including the first frame of a board, full card maps, sprite uploads and the frame that restores gameplay.
