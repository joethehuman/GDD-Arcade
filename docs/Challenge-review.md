# Challenge review · December 17, 2026

[How to play](../arcade/Menu-review.md) · [Magic](../magic/Rooms.md#stage-pressure) · [Court](../survival/README.md) · [Puddle](../crossing/Review.md)

This local candidate follows the physical playthrough of `62c83fd`. Its gameplay revision is `c74e2eb`. The 512 KiB collection has SHA-256 `796c8eff19a50ef3a419265a362c5fecd7d596cffdb86d7bdf057512f11a3020`.

## What changed

- A new piece, *Nine Lives at the Midway*, begins under the dedication, loops on the title and stops at the picker. The two trophy shelves still use the D-pad. Only Left and Right browse open cards.
- Each game has its own **TOTAL**. Only a higher completed **STAGE** score improves it. Unlocks are permanent and retries unlimited. The existing map shortcuts between open stages remain. Release B briefly before using it to replay a clear.
- [Puddle](../crossing/README.md) adds A and B for forward and back. The clock starts at the dock. You have 22 seconds for each of the first three rescues and nine seconds per rescue in the finale. Traffic tightens, planks shorten and some pontoons dive. A miss keeps lit gates. Leaving, restarting or powering off drops an unfinished attempt. Previous partial saves start fresh. Completed stages, scores and awards remain.
- [Magic](../magic/README.md) keeps the floating seals and the landing rule. The first trap and pause screen teach the pounce. A whole-stage pounce now calls out its existing 500-point award. The later enemies move faster, traps break sooner and lightning forces a sidestep even on the highest ledge. The gold line holds its position. You still have a warning after the clock reaches zero.
- [Court](../survival/README.md) has a short first lesson, animated power choices and an optional guide under Start then B. Auto-cast and Mongo work on their own. A dashes and triggers Dash Blast on landing if equipped. B fires Nova. Getting close to a crystal matters more, especially when a dash can cross the pack to collect the sixth. Later waves put more pressure on escape routes.

## Comparing the builds

These controller experiments compare the old and new collection. They describe specific routes and timings. They cannot predict a player's chance of completing a stage.

| Test | `62c83fd` | Challenge |
| --- | ---: | ---: |
| Magic 1 · pursue seals, clears within 1,500 frames | 23 of 24 | 23 of 24 |
| Magic 18 · same controller | 18 of 24 | 6 of 24 |
| Magic 18 · fixed direction and jump patterns, losses by 900 frames | 8 of 24 | 20 of 24 |
| Court 2 · Fast Cast I, fixed square walk, clears | 6 of 6 | 0 of 6 |
| Court 2 · same walks with repeated B, clears | 6 of 6 | 2 of 6 |
| Puddle 1 · starting ticks that allow a straight sprint through the first traffic group | 45.4% | 45.4% |
| Puddle 9 · same measurement | 15.9% | 7.7% |

The pursuit controller looks at sprites, casts, turns and jumps on a variable beat. It has no lightning detector. The fixed Magic patterns sweep both ways at three speeds and four jump lengths. Neither build let those patterns clear stage 18. The Court controller turned every 36, 60 or 84 frames in each direction, with a second pass tapping B every 12 frames. The Puddle sample uses ten columns and every starting tick of a traffic cycle. The [Puddle notes](../crossing/Review.md) show all nine stages.

The linked ROM passed 36 stage clears, 27 rescues and 18 awards using controller inputs and disposable memory. The routes finished with 130,820 in Magic, 88,010 in Court after a replay and 10,280 in Puddle. Each of the 47 legal combinations of Court stages 2–9 and saved ranks also has a winning controller route. The [direct Magic checks](../magic/Verification.md) cover both one pounce per stage and one landing per enemy. The [save checks](../crossing/check_party.py) covered 54 gate orders, 108 partial attempts that left battery RAM alone and nine old checkpoint cases.

The same 40,494-frame input recording ran in PyBoy and Binjgb. Both reached the same progress and battery RAM at 90 observations, including two observations of the final Puddle clear. A separate Bell Tower run stayed on the floor past zero bonus seconds. Ten successive warnings each lasted 60 ticks. The quiet interval dropped from 210 to 105 ticks and all three hearts survived. In standalone Court, seven upgrade orders reached the end. Standing still and tapping Nova as it became ready lost the first two stages, including all three opening upgrade choices in stage 2.

## Handheld review

1. From cold power, check how long the screen stays blank, the first notes under the dedication, the title loop and the handoff to the picker. Emulator frames and sound cannot establish the physical startup time or speaker balance.
2. Start Court without reading the booklet. After earning a power, see whether its effect is clear in play. In stage 2, compare plain circling with dashing through the sixth crystal. Check whether a rapid Nova tap can unintentionally retry a clear.
3. Try the first marked line in Magic stage 7 and a late attack in 18. Check whether you can see the gold line, nearby foes and the purple seal warning at once. Try a single pounce and separate landings.
4. In Puddle, miss after lighting a gate, retry, then return to the picker. Check the button aliases on a moving raft. Look for time to react to the final dive and for warning sounds at three seconds.
5. Check whether losses suggest another route or simply feel too quick. The aim is a demanding clear without requiring a particular score, trophy or power split.

Leave the release, cartridge and personal save untouched until Joe chooses the next step.
