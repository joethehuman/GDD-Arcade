# Magic Missile Mayhem

Trap a moving enemy with B, jump with A and land on top of the blue seal. A fresh catch waits for your jump, then floats up and in. Stars pick out the biggest group that will burst together. The blue number below counts that group. The gold meter above counts down to your next scoring pop. Take an easy pair now or try to connect a whole stage before the first trap breaks.

| Control | What it does |
| --- | --- |
| Left / Right | Run, face a target and steer in the air. |
| A | Tap for a low hop. Hold for a high shelf. Keep holding through a pounce for a tall rebound. |
| B | Cast horizontally. Hold to fire again through seals you already made. |
| Down in the air | Fall faster. Donut still lands on the next shelf. |
| Down on a shelf | A fresh press drops through that shelf. If you held Down on the way in, release it first. |
| Start | Pause or resume. In the collection you can pause before the first move, too. Press Down then A in pause to open the current stage on the map. |
| A after losing the last heart | Retry this stage at zero. Start returns to the map. Late B presses are harmless. |
| Results | A advances or returns to the map after stage 18. Release B, then press again to retry. Start opens the map. |
| Select | Return to the arcade selector. The direct development ROM reopens Moon Court after button release. |

Take a moment to read each stage. A fresh Left, Right, A or B starts it. Donut can jump through blue seals and approach from the side. Purple warns that a trap will break soon. If the last enemy is high above you, two short hops that miss the climb can bring up a brief reminder to hold A. The Tuskling Knight raises its goblet and braces before charging. The purple Brindled Vespa takes off in short arcs. A gold detail marks the Jikininki’s ledge. When it crouches, step aside and turn back to catch it on landing.

Clear all enemies to advance. Each stage gives three hearts. A hit or an empty gold meter breaks the combo. The first pop pays 100, then 200, 400 and so on through 6,400 for the seventh. Separate quick landings can earn the same rising combo. Bursting the entire stage in one pounce pays another 500. Each second left is worth 10. Play continues at zero. Each stage keeps its [best clear](../arcade/Menu-review.md). The game total adds those 18 records. The direct build keeps its cumulative session score, restores the entry score on retry and starts another run after the last card.

## When the sky turns gold

Starting at stage 5, moving enemies speed up and traps expire sooner. At stage 7 the first gold line pins down where lightning will strike. Move a little to one side, even on a high shelf. The line stays behind. Cross again when the red bolt fades. Later stages shorten the warning from one second to just over half a second. Letting the 40-second bonus run out brings strikes closer together. The warning stays just as long. Press Start for a reminder of the controls.

## Six sets of three

Start with a low hop, a held rebound and a deliberate drop. Tap Down directly above a blue seal for a shortcut. In the collection the stage number briefly gives way to the scoring chain. The bottom line shows how many enemies are left or which landing is available. A clear card highlights one result. The development cartridge retains the first three end-of-room tips.

| Stages | Try this |
| --- | --- |
| 01–03 · Moon Court to High Keep | Hold B for the floor pair. Learn when to release A to stay under the next shelf. |
| 04–06 · Hatchery | Stop casting before the knight. Walk close, wait for the rush and drop onto the linked seals. |
| 07–09 · Over City | Let the line mark your old spot. Sidestep and trap the enemies on the balconies. |
| 10–12 · Iron Tangle | Race above a whole platform of traps, then use a falling enemy to connect two tiers. |
| 13–15 · Sand Castle | Use a Vespa for a shortcut. Leave yourself a way out of the bowl. |
| 16–18 · Broadcast finale | Choose your flank. A seven-link finish can cascade down both sides of the crown. |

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

Both builds assemble the same game sources with different score and results code. The direct ROM is `build/magic/Magic Platformer.gbc`. Use `python magic/check.py path/to/copy.gbc` to check an identical copy after building. The direct tests produce `clear.json`, `singles.json`, `checks.json` and native pictures under `build/magic/`. Each input pair gives a frame count and the complete held-button set. The separate arithmetic fixture seeds only the running score. Both full plays start at cold boot with controller inputs alone.

[stages.py](stages.py) defines every contact plane and spawn. [art.py](art.py) compiles the Aseprite sources, small effect grids and shared type with [scenery.py](scenery.py). [lighting.asm](lighting.asm) updates the room lights. [storm.asm](storm.asm) sets movement, trap life and the lightning sequence. [main.asm](main.asm) handles boot, transitions, attempts and scores. [donut.asm](donut.asm) handles movement, [foes.asm](foes.asm) actors and trapping, and [display.asm](display.asm) drawing. [audio.asm](audio.asm) carries the effects, fanfares and lower response on large chains. [Paws in Three](waltz.asm) uses six wave timbres. Preserve the [upstream credits](../CREDITS.md) and [license](../LICENSE).
