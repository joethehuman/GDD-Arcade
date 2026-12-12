# Goddamnit Donut Arcade

**Current branch** • [Active selector, saves and test instructions](Menu-review.md). The original collection below describes main only. Use `make check-menus` on this branch.

A private three-game cartridge for Jessie. [Design decisions and sources](Design.md) · [Art direction](Art%20direction.md) · [Editable artwork](Masters.md)

After the dedication and title, choose a row with the D-pad and press A or Start. A or Start skips the cold opening. The highlighted icon moves, then settles. Release the pad to launch. **Select returns to the same highlighted game** during play, pause, retry and results. Starting again from the menu starts a fresh game. The three session records last until power-off or reset.

| Game | Play | Retry and mastery |
| --- | --- | --- |
| [Magic Platformer](../magic/README.md) · [Rooms](../magic/Rooms.md) | Move left or right. B seals enemies. Tap A for a short jump, hold for height. Land on a seal from above. Down drops through a ledge. | A retries the room. Aim for linked seals, plan a rebound and beat the bonus clock. A single landing can be worth more than a series of quick pops. |
| [Arcade Survival](../survival/README.md) · [Waves](../survival/Waves.md) | Move in eight directions. Magic fires automatically. A dashes and B releases Nova. Collect six crystals for Surge. Choose upgrades with Up, Down and A. | A retries the wave with its original score and build. Plan a return through crystals, exploit the exposed boss and use the next upgrade to change the route. |
| [Dungeon Crossing](../crossing/README.md) · [Boards](../crossing/Boards.md) | Tap the D-pad for one hop or hold to repeat across an opening. After boarding, tap again to leave a ride. Fill the three gold gates in any order. | A retries the current crossing. Lit gates remain. Look for close departures, centered ride landings, a faster time and a clean board. |

Start pauses during play. In the local Chromatic player the standard bindings are arrows, Z for A, X for B, Enter for Start and P for Select. The direct builds skip the menu and Select restarts their game with the current session best.

## Build a revision

Use RGBDS 1.0.4, Aseprite CLI, Python with Pillow 12.3 or later and the ModRetro toolchain’s PyBoy 2.7 runtime. Set `RGBDS` to a directory prefix ending in a slash, `ASEPRITE` to the executable and `PYTHON` to the Python executable if these tools are outside the normal path. Nothing is fetched by the build. A bare `make` builds the collection. A game change generally needs just its own target and targeted checks first.

```sh
make arcade
make arcade-report
make arcade-inventory
make check-arcade
make check-arcade-scores
make check-arcade-transfers
make check-arcade-routes
```

- [Resource accounting](resources.py) verifies CGB and MBC5 flags, cartridge and header checksums, section ownership, room resources and unlinked fill. The live numbers are in `build/arcade/resources.json`. Recompute on a new link instead of carrying a table forward.
- [Artwork inventory](inventory.py) opens every master in Aseprite and compares the layer, dimension and frame index with [Masters.md](Masters.md). Review the changes in `build/arcade/Masters.md`, then run `python arcade/inventory.py "$ASEPRITE" --write-update` to accept an intentional change.
- [Opening check](check_opening.py) validates the entire tile sets and maps for both plates, the title sound and silent selector, both skip buttons and individual animation frames on the selected badge.
- [Integration run](check.py) reads the direct symbols because names can repeat in separate address contexts. It executes the same held buttons on a direct ROM and through the selector. Only the direct cold start is shortened. It compares pixels, OAM, readable audio registers, clocks, modes and scores frame by frame, plus both VRAM banks after transitions settle. Independent assertions catch a hidden player pose, a missed gameplay update, a changed payout or an overloaded line even if the same error occurs in both builds. The test also exercises loss and completion exits, pause, every ordered pair of games including the same game, and short Select taps during transfers.
- [Launch test](check_launch.py) earns three scores without memory edits. It tests Select together with A or Start, then cancels a highlighted launch or a blank transition on every game. It verifies the restored records and selection, normal clock speed, silent APU, cleared work areas and empty OAM.
- [Transfer test](check_transfers.py) plays a second continuous tour in the opposite order, starts each game again from its final card and checks both the reset score and retained best. For the extra one-frame Select tests a separate emulator loads snapshots taken on the uninterrupted run. Each fork checks the menu, all records, sound, OAM and cleared working areas. An award that finishes on the exit tick must also occur at that instant in the uninterrupted run. Run after `make check-arcade`.
- [Counter test](test_records.py) is the only one of these checks that seeds scores in emulator memory. It verifies actual carry across 99,990, seven-digit display, saturation and return to the menu. It has its own target and is separate from gameplay evidence.
- [Alternate routes](check_routes.py) tests another C, B, A run. Rotate through all six gate orders, take two ranks of Fast Cast and two of Dash Blast, then mix high chains with cautious rooms. A separate cold run finishes all Magic rooms one enemy at a time. `build/arcade/routes/` contains the second set of direct button files and frame comparisons.

For an exact local review copy run `python arcade/check.py "/path/to/review.gbc"` with the same linked output present. The script requires a byte match. The input traces in `build/arcade/` are JSON pairs of frame count and held buttons. Run independent review on the exact delivered bytes again after any change.

## Cartridge and banks

This is a native 160 × 144 color-only cartridge with an [MBC5 mapper](https://github.com/gbdev/pandocs/blob/master/src/MBC5.md), type `$19`, color flag `$c0` and no cartridge RAM declared. The [Codex cartridge product description](https://openai.com/supply/product/modretro-codex-cartridge/) supplies the 4 MB planning limit. The build limits addressing to 256 banks of 16 KiB. It leaves the ninth bank bit clear and pads only to a standard ROM size that covers the highest assigned bank. Padding is not allocated content.

| Banks | Responsibility |
| --- | --- |
| 0 | Header, [boot and dispatcher](main.asm), input, [selector](menu.asm), [cold opening](opening.asm), copy and transfer helpers |
| 7 | Dedication and title plates, tile lettering, palettes, badge animation and selector maps |
| 1, 4, 8–11 | Magic home, common art and room-local maps, colors and patterns |
| 2, 5, 12–15 | Survival home, actor sheet and wave assets |
| 3, 6, 16–27 | Crossing home, common tiles and per-board data |
| 28–255 | Available for later allocation, subject to the cartridge size limit |

The ranges are planning boundaries. Check the map for the banks that actually contain sections. The size limit for each home bank is 16 KiB even if most of the cartridge is empty. Move infrequently used tables and art into data banks first. Keep the hot simulation in the mapped home bank. A future code overlay must call through fixed code and restore the correct bank on every exit.

[The assembler interface](api.inc) defines game IDs and bank IDs. A game keeps its home bank at `$4000–$7fff`. The `BANK_COPY` macro passes the source bank, HL source, DE destination and up to 8,191 bytes to fixed ROM. `ArcadeCopy` switches banks only from ROM0 and restores the home bank before returning. HL and DE advance to the end. There is no interrupt-driven bank switching. All games poll the display and keep interrupts disabled. Any future interrupt-driven audio will need to preserve this contract.

## Transition contract

1. Only cold boot clears the session records. A zero initial choice requests the dedication and title from the existing Aseprite masters. The menu uses the original character pixels and [four-frame badges](Channel-Badges.aseprite). Navigation changes a background attribute map and selected badge tiles. Select takes priority over confirmation, including a simultaneous press. The row turns gold on confirmation and launch waits for a neutral pad. A separate press held into the first game frame is live input.
2. The dispatcher resets the stack, mutes audio, waits for VBlank before turning off an active LCD, and restores normal CPU speed. It clears both active work RAM windows with an empty stack, working HRAM, both VRAM banks, OAM, wave RAM and palettes. It reinstates WRAM bank 1 and leaves cartridge RAM disabled.
3. The destination restores its own best, uploads its graphics, installs its DMA routine, initializes sound and starts a fresh run. Magic and Crossing use normal speed. Survival uses double speed. Select is sampled in long loads as well as the game loop. A canceled launch before the local best is restored leaves the HRAM record untouched.
4. `ArcadeExit` stores only the active game's best, then uses the same cleanup path. The selector remembers the last choice, skips the opening plates, waits for release and accepts a fresh press. Each game's score and checkpoint rules stay local to that game.

Three little-endian packed decimal bytes store six digits in tens, displayed as seven digits. The maximum is 9,999,990. `hArcadeBest` has nine bytes in menu order, with `hArcadeGame` zero for the selector or 1–3 for active games. `hArcadeReady` is one only when fresh menu input is accepted. No save data or cartridge battery is assumed. A record that survives Select is a **powered-session record**. Confirm the actual cartridge's nonvolatile storage separately before designing a save format. Hardware writes, erases and save tests need Joe’s specific authorization.

## Timing and memory

The games share a `SECTION UNION` at `$c000` and a DMA routine at `$ff80`. Only the active game owns those bytes, tile banks, palettes, OAM and sound channels. The badge timer at `$ffef` clears on a switch. The session occupies `$fff0–$fffd`. Magic and Crossing start SP at `$d000`, Survival at `$dfff`. Reserve the top 256 bytes of each active 4 KiB window. The stack numbers in tests are sampled lower bounds. Six additional switchable WRAM pages remain unused. Give any new pages explicit ownership and cleanup.

Treat 40 total objects and ten per scanline as hard limits. Prioritize Donut and live hazards, then decorative feedback. Changing the color palette or moving art to another VRAM bank does not create sprite slots. [Pan Docs on object selection](https://github.com/gbdev/pandocs/blob/master/src/OAM.md)

A [normal blanking interval](https://github.com/gbdev/pandocs/blob/master/src/Rendering.md) is ten lines of 456 display dots. Double speed gives Survival more CPU time without lengthening this interval. Budget [synchronous VRAM transfers](https://github.com/gbdev/pandocs/blob/master/src/CGB_Registers.md) separately. A low sampled LY in one emulator can understate the cost. Verify the busiest transfers in a timing-aware second core, including the first frame of a board, full card maps, sprite uploads and the frame that restores gameplay.
