# The arcade menus

The private `feature/menus-and-saves` branch builds one 512 KiB color cartridge. The three direct builds retain their own startup, controls, results and scoring.

## Playing

| Screen | How it works |
| --- | --- |
| Dedication and title | A or Start skips the dedication. The title waits for a fresh press. A or Start opens the game list. B opens Achievements. |
| Choose a game | Move with the D-pad. Each row shows the next stage and a bar for completed stages. The highlighted game shows its best score once started. A or Start opens the map, Select opens Achievements and B returns to the title. |
| Map | The map opens at the saved stage. Follow the winding route with the D-pad. The gold crown marks the selection, the diamond marks the next stage and mint checks show clears. A locked stop lights up briefly if you try to select it. |
| Launch | A or Start plays, continues or replays as shown. Release the pad to launch. B or Select goes back. Select during confirmation cancels the launch. |
| In a game | Select returns to the game list, including during pause and results. The same game stays highlighted. Release the buttons before choosing again. |
| Donut's Trophy Room | Move between the nine cases with the D-pad. Press A or Start for the progress count or Donut's inscription. Left or Right browses the cards. B steps back. Select returns to the screen that opened the room. |

## One automatic profile

The map explains when progress saves and whether a power choice or a partially completed board is waiting. Clears show a save confirmation. A new trophy also appears beside Select when you return to the picker. Open the trophy room to jump to the most recent unlock. The notification is temporary. Earned trophies survive a restart.

- **Magic Missile Mayhem** keeps the score and run chain at room boundaries.
- **Royal Court Chaos** keeps score, XP, chain record and powers at wave boundaries. A pending upgrade reopens before the next wave.
- **Princess Puddle Jumper** keeps gates, points and misses when you bank a gate. An unfinished crossing resumes from the last banked gate.
- **Practice** starts an earlier stage with a practice score. The arena uses a standard loadout based on the stage. Finish one stage or press Select to leave. Your checkpoint and best score stay intact. Finished games remain open for replays.

Checkpoints and Select preserve best scores. Active jumps, live encounters and unbanked points restart from the checkpoint. There is no erase option.

## Source and cartridge

[Opening and picker](menu.py) export the existing Aseprite plates and four badge poses. [Lettering](lettering.py) packs the native two-bit artwork, [routes](routes.py) holds the illustrated maps and names, and [trophies](trophies.py) holds the nine pixel grids, goals and inscriptions. Edit the sources and rebuild to regenerate `build/arcade/menu.inc`.

[Menu display](screen.asm) keeps the visible page intact while filling the other map and pattern bank. The switch and palette transfer happen together at VBlank. A normal return from a running game briefly uses the menu ground color. A cold game launch still blanks the LCD while the existing loader resets both banks. Bank 7 holds the opening and picker. Banks 28–31 hold the maps and awards.

[Checkpoint storage](save.asm) is unchanged from `1e4888f`. The first 192 bytes of the 8 KiB MBC5 battery RAM contain two alternating 32-byte records per game. Each 16-byte payload includes a checkpoint number (0 empty, 255 finished), best score, game fields, phase and generation. A two-byte checksum and a commit marker written last protect the previous copy. [Award rules](pages.asm) derive the nine trophies from those clear counts. The notification and current selection use temporary RAM.

## Verification

Use the [build environment](../README.md#build-and-verify), then run `make arcade arcade-report` and `make check-menus`. The menu check uses a temporary cartridge and disposable saves. It covers both entrances to the trophy room, held buttons and launch cancellation, the three full routes, nine unlocks, displayed records, power cycles, a pending power, a saved gate, completed replays in each game and a torn write. Review the captured frames under `build/arcade/selector/`.

The older `check-arcade` tools target the original collection on main. Verify battery-backed persistence separately on the intended hardware before release. Never use a player's save for tests.
