# Nine stages per game

Each map has nine stops. A stop asks for [two rooms in Magic Missile Mayhem](../magic/README.md#nine-stages), [a series of waves in Royal Court Chaos](../survival/Waves.md) or [three rescues in Princess Puddle Jumper](../crossing/Boards.md). Court keeps its boss fights and Puddle keeps its gates. The shared picker counts stages out of nine for every game.

## Why these pairs

All 18 Magic rooms keep their music, ledges, enemies and timing. The [Book 5 paintings](../magic/Book5.md) lead from Trophy Hall into The Masquerade and Best in Show. Consecutive rooms preserve the choices that give the run its rhythm. High Keep brings seven enemies early in Stage 2, then Feed Run offers a single lane and four targets. Stage 4 introduces lightning in Bell Tower. Stage 7 has two fewer enemies than Stage 6, but the patrols move faster.

Stage 9 puts seven enemies in each room. In Stage 6 the quiet intervals before lightning last 140 and 126 active steps. In Stage 9 they last 78 and 66. The final warning lasts 36 steps, down from 48 at the end of Stage 6. Best in Show also has the shortest trap lifetime. See the [room timing table](../magic/Rooms.md#stage-pressure).

## What carries over

| Moment | Score and hearts |
| --- | --- |
| Start a stage | Zero points and three hearts. The room waits for a new movement, jump or cast. |
| Clear Room 1 | Add the time bonus and 500 for a one-pounce sweep, if earned. A skips the two-second break. |
| Enter Room 2 | Keep the points and restore one heart, capped at three. Reset the clock to 40, start a new chain and wait for fresh input. |
| Lose the last heart | A starts Room 1 of the same stage with zero points, three hearts and a fresh clock. B returns to the map. Select leaves for the picker. |
| Finish both rooms | Post one combined score. Only the amount above the previous stage best increases the game total. Start replays both rooms. A advances through Stage 8. After Stage 9, A returns to Games or opens the ending. |

A first-room victory alone never changes the save. A second-room victory posts the record before the celebration, so Select during the animation keeps the clear. The [collection controller checks](../arcade/check_menus.py) include a one-heart Moon Court finish worth 1,080 points. Furnace opens with two hearts. Each of two losses there at 1,180 sends A back to Moon Court at zero. Completing both rooms on the next attempt scores 5,060. A separate replay verifies that abandoned sweeps and chains never count toward trophies.

## Trophies

The collection still has 18 trophies. Halfway to Royalty requires 14 different stages. Best in Show requires nine Magic stages. Grand Champion and the [replayable ending](../arcade/Menu-review.md#grand-champion) require all 27 stages.

One and Done counts a single pounce that clears either room. Chain of Command uses the longer chain from the two rooms. Flawless Coat checks for three hearts at the end of Room 2. Completing the stage banks these skills, including on a lower-scoring replay. Each room has its own 500-point sweep bonus.

## Bringing an earlier save forward

The [loader](../arcade/save.asm) checks both copies and chooses the newest valid generation before converting anything. It pairs the old Magic room bests in working memory. The first subsequent successful Magic stage writes the paired format. A previous ROM cannot read that new Magic format. Keep an older save separately if you plan to go back.

- Seven old room clears become three complete stages, with Stage 4 open. Stage 4 starts in Bell Tower with three hearts and zero stage points. Clear it and Sky Market together.
- Bell Tower’s old best stays in the total through earlier replays, failures and cold boots. The first full clear keeps the higher of that old record and the new pair score. Only the difference can increase the total. This also applies to a paired save with an unmatched room.
- The format preserves earlier Spellbound, Triple Threat and Halfway to Royalty awards even when the new count is lower. The two trophy shelves, unread markers, Court purchases and Puddle records keep their existing locations.

The [save checks](../arcade/check_profiles.py) cover all 19 possible prior room counts, score saturation, invalid lengths and interrupted updates. Test only with disposable saves. Physical play and battery retention remain to be checked.

## Handheld review

- Take a hit twice in Moon Court. Check that Furnace opens with two hearts and the same points. Hold A through the break. Enemies should wait for a new press.
- Lose in Furnace after scoring. Press A and check Moon Court, three hearts and zero points. After winning, replay both rooms and compare the stage best.
- Compare Transfer and Iron Tangle with The Masquerade and Best in Show. Check whether the lightning warnings, traps and rising numbers stay readable during a chain.
- Use disposable progress for any cartridge test. Confirm that a completed stage survives a power cycle and an unfinished new pair leaves the prior record alone.
