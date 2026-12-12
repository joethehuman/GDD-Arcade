# Magic Platformer

Clear the room by landing on every sealed enemy. The first move, jump or cast starts the action. The campaign is still the default build.

| Input | Action |
| --- | --- |
| Left / Right | Run, face a target and steer in the air. |
| A | Tap to hop. Hold for the next ledge or a taller rebound. |
| B | Cast horizontally. Hold to keep firing through existing seals. |
| Down | Drop through a shelf or accelerate a descent. |
| Start | Pause or resume. |
| A after a loss or clear | Retry the stage, advance, or play another round. |

Jump through a blue orb from below or enter from the side safely. Descend onto its top to burst it. A star glint marks a pair close enough to detonate together. The pulse can travel through more trapped enemies. Purple flashes warn that an orb is about to open.

A first pop earns 100. The next earns 200, then 400 and so on. A hit or an empty gold gauge breaks the chain. Each remaining second is worth 10 at the clear. The clock can run out without ending play. Each room restores three hearts. A retry restores the entry score. The best score lasts until reset or power-off.

## Three rooms

- **Moon Court** leaves a wide landing lane for a first ground pair. The two shelf targets reward casting during a rebound.
- **Furnace** alternates 24- and 32-pixel steps. Horned runners stop and point before dashing. A player can take the upper route or attack from below.
- **High Keep** staggers the center shelves and mixes hopping bats with runners. A late shot during a drop can join the opposite shelf to a chain already in motion.

## Build and replay

Use RGBDS 1.0.4, Aseprite CLI and Python with Pillow and PyBoy. The Makefile accepts the same `RGBDS`, `ASEPRITE` and `PYTHON` settings as the campaign. `RGBDS` is a directory prefix with a trailing slash.

```sh
make magic
make check-magic
```

The ROM is `build/magic/Magic Platformer.gbc`. The check writes `build/magic/clear.json` with a cold-boot list of frame counts and complete held keys, and `build/magic/checks.json` with timing and score observations. Run `python magic/check.py path/to/copy.gbc` to replay a byte-identical copy.

The arena data in [stages.py](stages.py) drives both the visible ledges and their contacts. [art.py](art.py) packs the editable project [Dungeon Tiles](../art/Dungeon-Tiles.aseprite) for Donut, Mongo, the wisp, hearts and type, along with the arcade-specific pixel grids and poses. Mongo joins Donut on each results card. The build reuses the original pad and impact drivers. [Upstream credits](../CREDITS.md) · [License](../LICENSE)

## Feel passes and verification

1. The first jump could catch a shelf over the intended pounce. Widened the opening lane, buffered casts, protected upward passes through higher ledges and limited the drop cue to a target directly below. Replaced the small letter marks with filled keycaps.
2. A three-frame A press already reached the next shelf. Retuned release velocity. One to five frames now give an 18–23 pixel hop. Nine frames reach the 32-pixel shelf, with a 39-pixel maximum. Added the chain gauge, a longer combo window, direction cues before a charge and staggered tiers in the last room.
3. Close traps could look equally connected on either side of the range limit. The glint and chain use the same distance test. Longer score bursts show the order. A held continue or retry press now leaves the new arena safely idle.

PyBoy 2.7.0 cleared all three rooms without damage using only ordinary joypad input. The 1,884-frame demonstration produced chains of 4, 5 and 7 and a final 18,360. A faster opening reached 18,370. The check also covers natural death in the second room, held retry, pause, buffered jumping, late takeoff, dropping, side entry, expiry, score rollback and same-session replay. At peak the demonstration used 23 visible objects and eight on a scanline. The frame counter advanced every active frame. The latest sampled simulation finish was scanline 43.

These are short deterministic rooms. Holding B makes catching isolated targets easy. The challenge is routing several into one score chain. The demonstration and controls checks are emulator evidence. Physical controls, speaker balance and a first-time player's reaction are unverified.
