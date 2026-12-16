# Princess Puddle Jumper

Lead the party through three gold arches on each of nine boards. Choose any open door. Donut leads Carl first, then Mongo, then makes her own crossing. Watch for the heart boxers, pink crest and gold tiara, in that order. The harder boards let you trade a slower, safer approach for a chance to step straight from one moving deck to another. There is no lethal time limit.

## Controls

| Input | Action |
| --- | --- |
| Tap the D-pad | Hop one square. A second direction during the hop queues the next turn. |
| Hold a direction | Repeat after 16 ticks, then every ten. Boarding a moving deck stops the repeat. Tap again to jump off. |
| A | Retry a miss or advance after a clear. After board 9, return to the map. |
| Results | B retries this board. Start returns to the map. |
| Start | Pause on **Resume**, or resume immediately from either pause screen. |
| Paused | Up or Down chooses an option. A accepts. B backs out. Select still exits. |
| Select | Return to the collection menu. In the development ROM, reopen the first board. |

**Restart Board** starts a clean attempt here. Check the gates and points you would lose. The confirmation starts on **Cancel**. Press Down again, release the pad and tap A alone to restart. This clears this attempt’s banked gates, score, misses and quick-gate count. Your bests, trophies, unlocked boards and other checkpoints stay safe. If the save fails, stay paused and retry or resume. In the standalone build the previous boards’ points and session best stay intact.

Let a running creature, machine or train clear the path, including its tail and any visible link. Land on a flat mint top to ride. The pale mark stays on your line through the hop. Both center paw pixels need support. The crate’s lower rail shows exactly where the lid ends. Watch for bubbles and dropping ends on a pontoon. A red signal at the edge of a rail warns of an arriving train. A flashing marker on the outgoing side of a ride says to jump before the current carries you off the screen.

## Score

The top row shows the board, gates filled out of three and live score including the current climb. Check the best from pause or the map. A clock marks the remaining speed bonus. A rescue replaces the bonus with the full gate award, which includes the climb. A glint and chime signal a precision award without covering directions. A failed checkpoint stays visible on the starting bank until the next hop.

A new furthest row earns 10. A close takeoff through traffic or a centered landing on a ride can earn 20 extra. The gate pays 100 plus a time award that starts at 150. It drops by 10 every 60 active ticks after the first hop. Light all three gates on the board without missing for another 100.

A miss costs the current climb's provisional points and the clean-board bonus. The other gates and confirmed score survive. Each unfinished board has its own [automatic checkpoint](../arcade/Menu-review.md). Only the third distinct gate can improve a permanent board best. The standalone build updates a session best on each rescue and shifts the opening positions on the next run.

See [Boards](Boards.md) for exact layouts, timing, scoring and routes. [Art](Art.md) lists the Aseprite sources. [Review](Review.md) covers native screenshots, tests, performance and outstanding questions. [Expansion](Expansion.md) records the earlier four-board checkpoint.

## Build and test

Use RGBDS, Aseprite CLI and Python with Pillow, NumPy and PyBoy. Set `RGBDS`, `ASEPRITE` and `PYTHON` for make if they live outside the normal search path. Use the same Python environment for the checks. Run from the source root.

```sh
make crossing
python crossing/playtest.py --checks --images
python crossing/carry.py
python crossing/timing.py
python crossing/dive_test.py
python crossing/sound_test.py
python crossing/probe.py --matrix --sessions
make arcade magic survival
python crossing/visibility.py build/arcade/arcade.gbc
python crossing/check_restart.py
python crossing/check_party.py
```

The first line builds `build/dungeon-crossing.gbc`, a direct-boot 512 KiB CGB MBC5 ROM, and matching RGBDS symbols and map. The collection assembles the same sources with its own launcher, board records and checkpoint code. Keep the [shared bank and score contracts](../arcade/README.md). Run cross-game checks and the resource report at the integration revision with matching game and reporting code.

- [playtest.py](playtest.py) reads lane state to plan legitimate moves, writes button durations to `build/crossing-clear.json`, events to `build/crossing-frames.json`, and images to `build/crossing-evidence/`. It replays those buttons after a cold boot. Pass `--rom path/to/copy.gbc` to check a matching review copy. Images from previous builds can remain in the same folder. Use the current frame manifest to select them.
- After building the collection and all three direct games, `python crossing/check_restart.py` exercises both pause menus, recovery after an interrupted or failed restart, simultaneous checkpoints and the standalone score reset. It only uses disposable data. [check_party.py](check_party.py) examines all 54 board and gate orders, including both partial checkpoints, earlier zero-order saves, simultaneous boards and a failed restart. [visibility.py](visibility.py) compares every lane and subpixel scroll phase in the collection with the visible contact positions.
- [carry.py](carry.py) seeds two counters to test otherwise unreachable score limits. Leave this separate from play footage. [timing.py](timing.py) reads contact and lane data from the linked ROM. It writes the all-phase model to `build/crossing-timing.json`.
- [dive_test.py](dive_test.py) and [sound_test.py](sound_test.py) use the current cold tape to reach each board. [probe.py](probe.py) checks the prefetch, incoming lamps, diving decks, aim and rewards. Its two optional flags exercise all gate orders at varied timings and one uninterrupted 32-round session. Results go to `build/crossing-probes.json`.

## Editing

[tiles.py](tiles.py) has the six lanes per board in `STAGES`, in **top-to-bottom** order. Put a stationary bank in `SCENES` whenever a lane is `None`. Update the corresponding 16-pixel stamps in [art](art/). The build checks pose counts, indexed ramps, stamp partitions, VRAM packing, phase bounds and palette limits. The generated `build/crossing.inc` is disposable.

[main.asm](main.asm) owns lifecycle and bounded transfers. [play.asm](play.asm) handles input, motion, contact and scoring. [pause.asm](pause.asm) holds the pause menu, loss preview and board reset. [dive.asm](dive.asm) keeps the disappearing deck, collision and cues on one clock. [render.asm](render.asm) composes lanes and actors. [audio.asm](audio.asm) and [music.asm](music.asm) coordinate the plucked melody, answering pulse, hop and bubble cues, and the changing gate chords. Keep the original [Valkir Dungeon credits](../CREDITS.md) with the shared input, transfer conventions and hit cue.
