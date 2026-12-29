# Princess Puddle Jumper

Lead Carl, Mongo and finally Donut to three different gold gates. Choose the gates in any order. Each rescue replaces a gold arch with the heart boxers, Mongo's pink crest or a tiara.

## Controls

| Input | Action |
| --- | --- |
| D-pad | Hop one square. Queue one more turn while airborne. |
| A or Up | Hop toward the gates. |
| B or Down | Hop back toward the dock. |
| Hold | Repeat after 16 ticks, then every ten. Tap again to leave a moving deck. |
| With hearts left | After any miss you return to the bottom dock with the full countdown. Lit gates and their points stay put. |
| Last heart | A retries the whole stage with three hearts, zero stage points and 0/3 rescues. B on the collection loss card opens the map. Retries are unlimited. |
| Start | Pause or resume. Pause opens on Resume. In the collection, press Down then A for Stage Map. B resumes from pause. |
| Select | Return to the collection picker. In the direct build, return to stage 1. |
| Collection clear | A advances through Stage 8. After Stage 9, A returns to Games or opens the [ending](../arcade/Menu-review.md#grand-champion). Start replays the stage. B returns to the map. |

**Restart Stage** is the last row in pause. In the collection, press Down twice and A to open the question. It starts on Cancel. To restart, press Down, release and tap A alone. B backs out. Start resumes. Saved records, trophies and permanent stage unlocks stay safe.

## Timing and score

Three hearts last across all three rescues. The clock starts at the dock for every crossing. Stages 1–9 allow **18, 17, 16, 15, 14, 13, 12, 11 and 11 seconds**. Pause freezes it. At three seconds a warning appears and the last seconds tick aloud. A jump launched before time expires gets to land.

Use a bank to wait and change columns while the clock runs. All six lanes of Iron Tangle are active. Use the gap behind the slow janitor to check the next three. The final lane of every stage is traffic or a ride.

Look for moving ripples or wind behind rides. The ground behind hazards stays still. Let vehicles, tails and visible links clear your path. The red rail signal warns of an arriving train. Aim both central paw pixels at the mint lip of a raft. On stages 7–9 red and white stripes mark temporary pontoons. Their clock starts when you land. The ends dip and bubbles appear. At the second low note, look for two red exclamation marks. Hop off before the surface disappears. B from a striped pontoon always leads back to a bank. Plain decks stay up. A flashing marker at the edge warns that the current is about to carry you off the screen.

Flooded Pens, Over City and stages 7–9 each have four starting arrangements. Timing on the stage map affects the first one. Restarting or retrying after the last heart gives a new arrangement. Ordinary misses and rescues keep the same one. The controls and timer sit below the full dock. The score and count remain above the gates while the footer shows a rescue award.

Each new furthest row earns 10. Earn 20 extra for a close departure or a centered landing. A gate pays 100 plus a speed bonus starting at 150 that drops 10 every 60 ticks from the first hop. A clean stage adds 100. The live score includes the current climb. Any miss costs the clean finish and all points and centered landings from that crossing. Claimed gates keep their points while hearts remain. A new attempt restores eligibility for the clean bonus and all skills. The next trip starts with the full speed award. The collection saves only when the third gate lights up. The direct build updates its session best after each gate and shifts opening positions on each new run.

**[River Palace](Boards.md#9--river-palace)** follows Gnome Fortress and The Akula. Dodge the fish pair, flying skiff and blue-green Naiad. Wait on the jungle bank, board a pontoon and transfer to timber for the final jump. The [Book 5 handoff](River%20Palace.md) covers art, references, packaging and integration.

See [stage layouts and timings](Boards.md), [source art](Art.md) and [review notes](Review.md).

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
python crossing/check_rides.py
python crossing/check_palace.py
make check-colors arcade-report
```

The first line builds `build/dungeon-crossing.gbc`, a direct-boot 512 KiB CGB MBC5 ROM, and matching RGBDS symbols and map. The collection assembles the same sources with its own launcher, stage records and unlocks. Keep the [shared bank and score contracts](../arcade/README.md). Run cross-game checks and the resource report at the integration revision with matching game and reporting code.

- [playtest.py](playtest.py) reads lane state to plan legitimate moves, writes button durations to `build/crossing-clear.json`, events to `build/crossing-frames.json`, and images to `build/crossing-evidence/`. It replays those buttons after a cold boot. Pass `--rom path/to/copy.gbc` to check a matching review copy. Images from previous builds can remain in the same folder. Use the current frame manifest to select them.
- After building the collection and the direct cartridges, [check_restart.py](check_restart.py) checks both pause menus, the crossing clock, repeated misses on the final rail, button aliases, failed save feedback and the standalone score reset. [check_party.py](check_party.py) tests all six gate orders on each of the 24 stage and arrangement combinations, plus power cycles and reserved save fields. [check_rides.py](check_rides.py) covers all starts, both escapes, loss, edge travel, a sidestep, a dependable deck and all three possible final gates before a defeat and after a fresh retry. [visibility.py](visibility.py) compares lane graphics with contact positions.
- For a focused finale check, run [check_palace.py](check_palace.py) after building the collection and three direct targets. It exercises the four starts, every gate order, both sides of the swimmer, retreat, restart, last-heart retry, previous saves and the Puddle ending. Pass the collection and a copy of pre-palace main to [visibility.py](visibility.py) with `--dock` for a comparison of retained art and contact data.
- [carry.py](carry.py) seeds two counters to test otherwise unreachable score limits. Leave this separate from play footage. [timing.py](timing.py) reads contact and lane data from the linked ROM. It writes the all-phase model to `build/crossing-timing.json`.
- [dive_test.py](dive_test.py) and [sound_test.py](sound_test.py) use the current cold tape to reach each stage. [probe.py](probe.py) checks the prefetch, incoming lamps, diving decks, aim and rewards. Its two optional flags exercise all gate orders at varied timings and one uninterrupted 32-round session. Results go to `build/crossing-probes.json`.

## Editing

[tiles.py](tiles.py) has the six lanes per stage in `STAGES`, in **top-to-bottom** order. Grouped rows use GROUPS for deck positions and widths, and STARTS for phases and marked deck indices. The generated pitch byte is zero for a 256-pixel loop. Keep each marked lane immediately above a bank. Put a stationary bank in `SCENES` whenever a lane is `None`. Update the corresponding 16-pixel stamps in [art](art/). The build checks pose counts, indexed ramps, stamp partitions, VRAM packing, phase bounds and palette limits. The generated `build/crossing.inc` is disposable.

[main.asm](main.asm) owns lifecycle and bounded transfers. [play.asm](play.asm) handles input, motion, contact and scoring. [pause.asm](pause.asm) holds the pause menu, loss preview and stage reset. [dive.asm](dive.asm) keeps the disappearing deck, collision and cues on one clock. [render.asm](render.asm) composes lanes and actors. [audio.asm](audio.asm) and [music.asm](music.asm) coordinate the plucked melody, answering pulse, hop and bubble cues, and the changing gate chords. Keep the original [Valkir Dungeon credits](../third_party/valkir-dungeon/CREDITS.md) with the shared input, transfer conventions and hit cue.
