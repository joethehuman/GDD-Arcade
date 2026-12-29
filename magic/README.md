# Magic Missile Mayhem

Trap a moving enemy with B, jump with A and land on top of the blue seal. A fresh catch waits for your jump, then floats up and in. Stars pick out the biggest group that will burst together. The count below shows how many enemies remain. The gold meter above counts down to your next scoring pop. Take an easy pair now or try to connect a whole room before the first trap breaks.

| Control | What it does |
| --- | --- |
| Left / Right | Run, face a target and steer in the air. |
| A | Tap for a low hop. Hold for a high shelf. Keep holding through a pounce for a tall rebound. |
| B | Cast horizontally. Hold to fire again through seals you already made. |
| Down in the air | Fall faster. Donut still lands on the next shelf. |
| Down on a shelf | A fresh press drops through that shelf. If you held Down on the way in, release it first. |
| Start | Pause or resume. In the collection you can pause before the first move. B closes pause. Press Down then A in pause to open the current stage on the map. |
| After losing the last heart | A retries the pair from Room 1 with three hearts and zero stage points. In the collection, B returns to the map. |
| Between rooms | A skips the two-second break. Room 2 opens with the points from Room 1 and one heart restored, up to three. |
| Collection results | A advances through Stage 8. After Stage 9, A returns to Games or opens the [ending](../arcade/Menu-review.md#grand-champion). Start replays both rooms. B opens the map. |
| Select | Return to the arcade selector. The direct development ROM reopens Moon Court after button release. |

Take a moment to read each room. A fresh Left, Right, A or B starts it. Donut can jump through blue seals and approach from the side. Purple warns that a trap will break soon. The Tuskling Knight raises its goblet and braces before charging. The purple Brindled Vespa takes off in short arcs. A gold detail marks the Jikininki’s ledge. When it crouches, step aside and turn back to catch it on landing.

Clear all enemies in both rooms. Each stage starts with three hearts. A hit or an empty gold meter breaks the combo. The first pop pays 100, then 200, 400 and so on through 6,400 for the seventh. Separate quick landings can earn the same rising combo. Bursting an entire room in one pounce pays another 500. Each second left is worth 10. Play continues at zero. Each stage keeps its [best clear](../arcade/Menu-review.md). The game total adds those nine records. The direct build keeps its cumulative session score, restores the entry score on retry and starts another run after the last card.

## When the sky turns gold

Patrol speeds and trap lifetimes vary by room. Crowded rooms and split approaches give a little more time to connect seals. Lightning first appears in Bell Tower, the opening room of Stage 4. A gold line marks the target. Move a little to one side, even on a high shelf. The line stays behind. Cross again when the red bolt fades. Later stages shorten the warning from one second to just over half a second. Letting the 40-second bonus run out brings strikes closer together. The warning stays just as long. Pause shows the room, score and number of foes left.

## Nine stages

The map names each stage after one of its landmarks. The gold stage number briefly gives way to the scoring chain. The room fraction, timer and score stay visible. The bottom row keeps A Jump, B Trap and the enemy count in place.

| Stage | Room 1 | Room 2 | What changes |
| --- | --- | --- | --- |
| 1 | Moon Court | Furnace | Four moving targets give way to five around the furnace. |
| 2 | High Keep | Feed Run | A seven-foe climb gives way to a four-foe chase along the floor. |
| 3 | Open Cages | Hatchery | Split patrols and a charging knight put more pressure on landings. |
| 4 | Bell Tower | Sky Market | Lightning starts over the balconies. |
| 5 | Rooftops | Platform 83 | A fast approach leads to a long lower run below four targets. |
| 6 | Transfer | Iron Tangle | Six enemies, then seven, with less space between strikes. |
| 7 | Sand Castle | Watchtower | Fewer targets leave room to breathe as the patrols speed up. |
| 8 | Hump Town | **Trophy Hall** | Follow the cup and ribbons up the alternating ledges. |
| 9 | **The Masquerade** | Best in Show | Cross the ballroom, then climb the crown past the fastest patrols and shortest lightning warnings. |

The last two map names are in bold. In [the finale](Book5.md), the two guests high above the competition are spectators. Best in Show is both the final room and the trophy for all nine Magic stages.

The 40-second bonus and chain restart in Room 2. Finish both rooms in one attempt to save your score and skills. Losing the last heart or leaving ends the attempt. [Earlier saves](../docs/Nine-stages.md#bringing-an-earlier-save-forward) keep the value of an unmatched room best in the total. The direct cartridge carries forward the run total through the last completed pair.

[Room specifications](Rooms.md) · [Art direction and inventory](Art.md) · [Verification and limits](Verification.md) · [Feed Run timing and original experiment](Feed%20Run.md)

## Build and replay

Use RGBDS 1.0.4, Aseprite CLI and Python with Pillow and PyBoy. The Makefile accepts the adventure’s `RGBDS`, `ASEPRITE` and `PYTHON` settings. Give `RGBDS` a directory prefix with a trailing slash. Run the Python commands in the same environment.

```sh
make magic
make check-magic
python magic/feed_trial.py
python magic/pressure.py
python magic/score_bounds.py
```

To check the collection finale, run `make -j1 arcade magic survival crossing` and then `python magic/check_finale.py`. The check uses only disposable in-memory progress.

Both builds assemble the same game sources with different score and results code. The direct ROM is `build/magic/Magic Platformer.gbc`. Use `python magic/check.py path/to/copy.gbc` to check an identical copy after building. The direct tests produce `clear.json`, `singles.json`, `checks.json` and native pictures under `build/magic/`. Each input pair gives a frame count and the complete held-button set. The separate arithmetic fixture seeds only the running score. Both full plays start at cold boot with controller inputs alone.

[stages.py](stages.py) defines every contact plane and spawn. [art.py](art.py) compiles the Aseprite sources, small effect grids and shared type with [scenery.py](scenery.py). [lighting.asm](lighting.asm) updates the room lights. [storm.asm](storm.asm) sets movement, trap life and the lightning sequence. [main.asm](main.asm) handles boot, transitions, attempts and scores. [donut.asm](donut.asm) handles movement, [foes.asm](foes.asm) actors and trapping, and [display.asm](display.asm) drawing. [audio.asm](audio.asm) carries the effects, fanfares and lower response on large chains. [Paws in Three](waltz.asm) uses six wave timbres. Preserve the [upstream credits](../third_party/valkir-dungeon/CREDITS.md) and [license](../third_party/valkir-dungeon/LICENSE).
