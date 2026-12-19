# Feed Run · At the end of the pen

Three goblins gather in the low lane. The Tuskling Knight waits at the end. Approach with B released until it raises the goblet. Fire when it closes the distance. Jump over, drop from the catwalk or stay below it with a short tap. A violet seal gives little time to finish the setup.

The direct [trial](feed_trial.py) starts with 19,940 from the opening three rooms. Four singles reach 20,680. Firing early and taking two pounces reaches 21,820. The lure and the escape over the knight both reach 22,320 with one pounce. The lure waits 34 frames between releasing Right and pressing B. In the otherwise fixed route, waits of 29 through 43 all finish without damage. That window measures one particular counter. It is possible to fire from another position or choose a different landing. Buttons stay live for the whole 22-step windup.

## Four-room development history

This is the original four-room checkpoint. The [eighteen-room report](Verification.md) records the rerun with the final cast, room art and music.

**Four-room trial at `8b52f9b`**
Direct-boot image SHA-256 `9775b6804aa5cf347f19d9ccbdcb0a4b9742da0cae116430def1bf374d55d9ac`.
[Playable room definitions](stages.py) · [Editable pen master](art/Feed-Run.aseprite) · [Alternative input tests](feed_trial.py) · [Cold-boot clear](check.py)

## Why change a successful room?

The original layout put three slow targets and a standard ram on one floor. Holding Right and B, pouncing early and catching the last target on a second landing earned **20,250** across the four rooms. Waiting for the ram and bursting the whole line once earned **20,240**. The player taking the extra risk lost ten points. The existing combo meter intentionally rewards multiple quick pounces, so reducing its duration would have changed all three earlier rooms.

1. **Give the player control of the approach.** The pen ram waits beyond the rightmost seal’s range until Donut steps in. It turns its horns, signals for 22 steps and then commits. Catch it early to stay safe, or wait long enough to connect the last pair. Any room cleared in one landing gets a visible 500-point bonus. The first three recorded clears still earn 1,870, 5,320 and 18,360. A full timed combo remains possible even when the player splits the physical chain.
2. **Give the catwalk a second job.** A short tap at the end of the tell left Donut in the ram’s path. A held jump from the same approach let it pass under the catwalk. Dropping and firing at the returning ram recovered the bonus. The early build also reversed at full charge speed near the left end, so the ram now walks back to its post. The HUD calls attention to the horns, a chain in progress and expiring seals. The brass feed hopper and dark side pens give the long low lane a reason to be there.

## What the inputs show

Each named run starts at cold boot and clears the accepted first three rooms before testing the pen. All four score totals include the same 18,360 at room entry. The routes came from stepped play, then were repeated in PyBoy 2.7.0 with normal controller presses.

| Play | Hearts | Pounces | Longest combo | End score |
| --- | ---: | ---: | ---: | ---: |
| Catch each separately, wait for the meter to empty | 3 | 4 | 1 | 19,060 |
| Hold B while running, pop twice | 3 | 2 | 4 | 20,250 |
| Hold back the last spell, cross the catwalk, drop onto the leftmost seal | 3 | 1 | 4 | 20,730 |
| Evade on the catwalk first, then drop and countercast | 3 | 1 | 4 | 20,740 |

The deliberate sweep beat the early split by 480 despite spending two extra clock ticks. The alternate counter gained one tick. Standing still with B held could trap and retrap the three near targets but left the ram at its post. A late escape from x111 took a hit with a one-frame tap and reached the catwalk unharmed with a fourteen-frame hold. An intentional loss restored all three hearts and the exact 18,360 checkpoint.

The timing survey saved one neutral emulator state after the stationary opening casts and the same forward run. It tried waits of 1 through 60 frames before the final shot. With the jump, return and drop fixed, every wait from **16 through 36** frames yielded an undamaged one-landing clear. That is 21 working moments, roughly 0.35 seconds. This is one approach, not a measure of all possible player reactions.

## Reproduce and inspect

Run `make check-magic`, then use the same Python environment for `python magic/feed_trial.py` and `python magic/score_bounds.py`. The review outputs are under `build/magic/`. The `evidence` directory contains the in-game pictures. The `feed` directory contains each alternative’s inputs, final image and summary. Only the separate arithmetic test seeds score RAM.

The direct-boot clear took 2,314 emulator frames. Feed Run was ready at frame 1,888. The player started at 1,960. The four pops appeared at 2,130, 2,139, 2,147 and 2,155. The result card arrived at 2,192. All 2,235 frames compared from frame 80 onward matched the corresponding local shared-shell build with the other two original games. That comparison used the four-room count and result. Integration with the other expansions needs a fresh comparison.

The active route reached 22 total objects and ten on a line. A four-seal row and Donut use all ten available slots. The game reserves them for actors, sheds landing dust and the bolt tail first, and rests the wand when every enemy is already trapped. There were no skipped active ticks. The latest sampled end of simulation was LY 55. The game used 12,126 bytes in bank 1, 4,480 in bank 4, 654 bytes of WRAM data in a 936-byte span and 203 background plus 77 object patterns. Plan to bank room scenery for the longer set.

The quick low room feels most interesting as a change of rhythm. It is forgiving if someone ignores the bonus and easy once they know the route. Keep it short. Avoid repeating this arrangement across the next rooms. The prototype wisp, ram and generic frozen face are retained for the comparison. The next art pass should make the frozen species and the charge direction clearer. Human enjoyment, physical controls, contrast and speaker balance remain untested.
