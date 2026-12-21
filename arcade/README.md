# Goddamnit Donut Arcade

[Player guide and automatic saves](Menu-review.md) · [Design decisions](Design.md) · [Art direction](Art%20direction.md) · [Editable artwork](Masters.md)

Press **Start → Down → A** during play for the current stage on its map. Select returns to the picker on the same game. Each game remembers its own last map stop until power-off. B steps back, including from a result to its map. On every Court map and result, Start opens Upgrades. B closes it and restores the original actions. Puddle keeps Restart Stage behind its own confirmation.

- [Princess Puddle Jumper](../crossing/README.md) · [9 stages](../crossing/Boards.md)
- [Magic Missile Mayhem](../magic/README.md) · [9 stages, 18 rooms](../magic/README.md#nine-stages)
- [Royal Court Chaos](../survival/README.md) · [9 stages](../survival/Waves.md)

## Build and verify

Use the [project environment](../README.md#build-and-verify) and run `make arcade arcade-report` and `make check-menus`. The [Makefile](../Makefile) assembles each game twice. The collection links `menu-*.o` with `COLLECTION` defined against one ROM0 dispatcher. Each direct ROM links its own `boot-*.o` and a single game with session scoring. [Menu checks](check_menus.py) reuse direct game routes and symbols, then [restart checks](../crossing/check_restart.py) exercise the collection and standalone board reset paths.

[Resource accounting](resources.py) verifies cartridge flags, checksums, bank ownership, tile limits and unused ROM fill in `build/arcade/resources.json`. Use `make arcade-inventory` when editable masters change. Run [`make check-book5`](check_book5.py) to compare full frames across game changes with cold launches of the same stages and layouts. The older `check-arcade*` scripts describe `v0.2-collection` and assume the former selector and session scoring.

## Cartridge and banks

This is a native 160 × 144 color-only cartridge with an [MBC5 mapper](https://github.com/gbdev/pandocs/blob/master/src/MBC5.md), type `$1b`, color flag `$c0` and 8 KiB battery RAM. Only the standalone builds use type `$19` without RAM. The [Codex cartridge product description](https://openai.com/supply/product/modretro-codex-cartridge/) supplies the 4 MB planning limit. The build limits addressing to 256 banks of 16 KiB. It leaves the ninth bank bit clear and pads only to a standard ROM size that covers the highest assigned bank. Padding is not allocated content.

| Banks | Responsibility |
| --- | --- |
| 0 | Header, [boot and dispatcher](main.asm), input, [selector](menu.asm), [cold opening](opening.asm), [records](save.asm), [map logic](pages.asm), [trophies](awards.asm), [scorecards](scorecards.asm), [ending](ending.asm) and transfer helpers |
| 7 | Dedication and title plates, tile lettering, palettes, badge animation and selector maps |
| 1, 4, 8–11 | Magic home, common art and room-local maps, colors and patterns |
| 2, 5, 12 | Court home, actor sheet, shutters, palette and music routines, wave maps and the Hunting Grounds overlay. |
| 3, 6, 16–24 | Puddle home, common tiles and nine board banks. Banks 25–27 are reserved for Puddle. |
| 13–14 | Launch crown, trophy labels, progress text, inscriptions and the [signed card patterns](scorecards.py) |
| 15 | Rotating trophy titles, Court boss cues, [Ghost Donut](ghost.py), [ending art](ending.py) and both closing scores |
| 28–31 | Illustrated maps and trophy room art |

The [River Palace](../crossing/River%20Palace.md), [Magic](../magic/Book5.md) and [Court](../survival/Book5.md) changes with [Court upgrades](../docs/Court-economy.md) and [Clockwork Triplicate](../docs/005B-characters.md) link 330,942 bytes in the 512 KiB cartridge. The fixed bank has 1,619 bytes free after the vector reserve. The tightest map and trophy banks are 29 and 31, with 706 and 390 bytes free. The home banks have 3,663 bytes free in Magic, 1,809 in Court and 6,797 in Puddle. The build leaves 192 bytes of WRAM0, 896 bytes of WRAM bank 1 and 14 bytes of HRAM unallocated. Court encounter state uses 157 bytes at `$dc00` in WRAM bank 1. Check `build/arcade/resources.json` after changes.

Check the map for the banks that actually contain sections. The size limit for each home bank is 16 KiB even if most of the cartridge is empty. Move infrequently used tables and art into data banks first. Keep the hot simulation in the mapped home bank. A future code overlay must call through fixed code and restore the correct bank on every exit.

[The assembler interface](api.inc) defines game IDs and bank IDs. A game keeps its home bank at `$4000–$7fff`. The `BANK_COPY` macro passes the source bank, HL source, DE destination and up to 8,191 bytes to fixed ROM. `ArcadeCopy` switches banks only from ROM0 and restores the home bank before returning. HL and DE advance to the end. There is no interrupt-driven bank switching. All games poll the display and keep interrupts disabled. Any future interrupt-driven audio will need to preserve this contract.

## Transition contract

Cold boot loads signed type and ornaments, reads the automatic save and shows the dedication. [Nine Lives at the Midway](title_music.asm) opens there and loops under the title. The picker stops the theme. On cold boot it selects Puddle, then cycles through Magic and Court. [Display order](menu.py) maps game IDs 3, 1, 2 to rows and trophy IDs to shelf slots. The cartridge keeps the original game numbers, profile pages, trophy bits and unread IDs. The menu draws into the other map and pattern bank before every page turn. On neutral input [the dispatcher](main.asm) resets the stack and workspaces, preserving the three save pages at `$d400–$d6ff`. The launch note decays until the game initializes sound. Select can cancel even during tile uploads. The picker requires release on return. Magic and Puddle run at normal speed and Court at double speed. Direct builds skip the launcher.

[The transition](screen.asm) uses the signed crown and rules at `$9c00` with objects hidden. Each game uploads only unsigned patterns before switching the display. `BOOT_TILES` asserts alignment, the `$9000` boundary and a maximum of 128 blocks. The largest transfer starts immediately after waiting for VBlank. Reserve the signed patterns in both VRAM banks even when a game has the entire screen.

Three little-endian packed decimal bytes store six digits in tens with an implied final zero. The maximum display is 9,999,990. See [the player guide](Menu-review.md) for save boundaries. Never test against a player's save. Hardware writes, erases and save tests require Joe's authorization.

The [save code](save.asm) loads the previous best on stage entry, compares only a successful attempt and recomputes the total from the individual records. Court and Puddle use `$d2`. Magic accepts both the original `$d2` room records and `$d3` paired records. An empty cartridge starts at stage 1 in each game. Map positions occupy working memory outside the 80 saved bytes. Optional [unread markers](Menu-review.md#unread-trophies) use separate SRAM. The [trophy master](trophies.py) supplies both shelves and all 18 inscriptions.

- [Magic](../docs/Nine-stages.md) uses nine bests at offsets 10–36. In the paired format, offset 37 preserves previously earned goals, 38 identifies a stage with an unmatched room best and 39–41 hold that score. It stays in the total as a historical record. Both formats enter Room 1 with zero stage points. A full clear keeps the higher best and retires the separate entry.
- [Court](../survival/powers.asm) stores three two-bit levels at offset 46 and the equipped power at 47. The old stage choices at 37–45 remain unused. Byte 48 holds the [pricing marker and legacy credit](../docs/Court-economy.md#existing-saves). [CourtEarned](save.asm) compares the total with the same packed-decimal thresholds used by the display. The balance is the capped budget less the cost of all owned levels. Invalid levels grant no power. Only the equipped level is copied into the combat counters on stage entry.
- [Puddle](../crossing/play.asm) commits on the third gate. The first two rescues, order, misses and quick crossings belong to the active attempt. [Restart Stage](../crossing/pause.asm) abandons that attempt without writing to SRAM.

### Grand Champion

The last verified clear count lives at `P_VERIFIED` outside each serialized record. Boot initializes it after converting older room saves. A verified write that brings the three counts to 27 offers the ending on that result. A failed readback leaves the last verified count intact. Starting a stage or leaving the result clears the offer. The earned trophy checks the same three counts on every visit, independently of unread stars.

Both paths use the same [two pages](ending.asm) at normal speed. Their four glints and two accent tiles change in place while the music plays once. Each page requires neutral input and a fresh press. The opening and ending share the bell, wave bass and brush routines. Run `make -j1 check-ending` to exercise the [controller routes](check_ending.py).

### Score capacity

Magic's [room bounds](../magic/Rooms.md) total 131,200. Puddle's [board bounds](../crossing/Boards.md) total 12,120. The speed award and per-crossing deadline use independent clocks.

Court also fits seven places. The [program](../survival/program.asm) has 17,340 timed ticks, at most one admission per tick and 370 finite enemies. Each paid enemy can give 20 for a kill, 20 for a crystal and at most 230 extra in a ten-tick blast with 14 starting enemies and ten arrivals. Budget 300 per paid enemy, nine trails of six crystals at 20, 20 crowns at 300, four bosses worth up to 25,000 combined, 33 waves at 500 and nine stage bonuses at 1,900. The total stays below 5.4 million. Hunt escorts and boss reinforcements carry no ordinary points. A retry clears every wave and boss award from the failed attempt.

## Quiet screens

The [shared cards](scorecards.asm) own the signed backgrounds at `$9000–$97ff` in both VRAM banks. The unsigned game sheets stop below `$9000`. The card uses `$9c00` with sprites hidden. WRAM bank 1 holds both map planes, credited gain, live crossing score, inks, effect address, upgrade state and Puddle card flag at `$d700–$dbaf`. These values never enter SRAM.

Cold boot installs 128 patterns in VRAM bank 0 and 114 in bank 1. The launch flash shares a blank with 39 game-specific patterns in bank 1 and 12 in bank 0, for 87 transfer blocks in total. Bank 0 gets the active emblem and the last six cells of the Stage 9 footer. Bank 1 holds half-row lettering in Magic and compact labels in Court. Its final 14 slots stream a trophy title. The aligned upgrade rows use the ordinary card alphabet and leave these slots alone. On a loss, those same slots hold one [Ghost Donut pose](ghost.py). The background mirrors the face and paws. The four poses advance every 16 ticks without delaying input. B restores the portrait or trophy ribbon on return from Upgrades.

Both map planes cost 72 GDMA blocks. A title adds 14. Court animates the preview in the map buffer. A closing Dock can use ten more blocks. Look up the caption before VBlank.

The [interface guide](Interface.md) describes the shared colors and card slots. [UI_INKS](../art/interface.py) defines the four common ramps. UI_ACTIONS pairs gold keys with cream labels on compact rows. Magic keeps the HUD ramps resident and restores BG7 lighting after a card. Court restores Nova. Puddle returns to the starting dock with a fresh clock after an impact while hearts remain. The final impact leads to the loss card unless the player retries early. Its cards protect BG3–6 during preload. On live frames the top HUD uses BG0 and BG4–6. During the gate wall, HBlank transfers on lines 8–17 restore BG6, 0, 4, 5 and 7 before input on line 18. While the dock is visible, lines 129–134 prepare BG6, 5 and 7 for the bottom HUD. Signed cards skip both transfers.

Run `make check-colors` after any menu or HUD change. A record compares the before and after totals, including the seven-digit cap. The HRAM list holds at most 18 distinct trophy IDs. Opening a case consumes only that ID and clears the matching SRAM marker.

The [menu tests](check_menus.py) check both signed planes and the complete Magic and Court object sheets against the linked build. A pause and resume on the final stage of each game must preserve both tile banks.

| Game | Unsigned tile span, banks 0 / 1 | Transfer constraints |
| --- | --- | --- |
| Puddle | 255 / 256 | Over City uses the last unsigned slot in bank 1. River Palace has one free unsigned slot per bank. Each stage shares five hot contact pages and one alternate page at $cd00 for a second spacing pattern. Banked gates and provisional points remain separate. |
| Magic | 228 / 256 | The collection streams two 128-tile object blocks in separate blanks and loads colors alongside the first map. The direct build uses a short routine in the empty room buffer. |
| Court | 254 / 256 | The last object ends at $8fff. Keep the bank 5 call at $d240 above the card attribute plane and the bank 12 Hunting Grounds call at $d250. Stage 9 replaces unsigned bank 0 patterns 128–239 in one extra VBlank. Return to bank 2 before accessing save data. |

## Timing and memory

The games share a `SECTION UNION` at `$c000` and a DMA routine at `$ff80`. Only the active game owns those bytes, tile banks, palettes, OAM and sound channels. The selector and dispatcher reserve HRAM above the DMA stub. Magic and Crossing start SP at `$d000`, Survival at `$dfff`. Reserve the top 256 bytes of each active 4 KiB window. The stack numbers in tests are sampled lower bounds. Six additional switchable WRAM pages remain unused. Give any new pages explicit ownership and cleanup.

Treat 40 total objects and ten per scanline as hard limits. Prioritize Donut and live hazards, then decorative feedback. Changing the color palette or moving art to another VRAM bank does not create sprite slots. [Pan Docs on object selection](https://github.com/gbdev/pandocs/blob/master/src/OAM.md)

A [normal blanking interval](https://github.com/gbdev/pandocs/blob/master/src/Rendering.md) is ten lines of 456 display dots. Double speed gives Survival more CPU time without lengthening this interval. Budget [synchronous VRAM transfers](https://github.com/gbdev/pandocs/blob/master/src/CGB_Registers.md) separately. A low sampled LY in one emulator can understate the cost. Verify the busiest transfers in a timing-aware second core, including the first frame of a board, full card maps, sprite uploads and the frame that restores gameplay.
