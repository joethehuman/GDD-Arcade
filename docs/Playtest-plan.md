# After the cartridge playthrough

Local review branch from v1.0-rc1, 2bf3fbb. Preserve that release. Stop for Joe's hands-on and art review before integration, distribution or cartridge work.

## What success feels like

A first attempt should make the next attempt better. The player gets a clear action, a perceptible consequence, and enough breathing space to make another choice. Let a good player take risks for records. Use a pattern of introduction, test, relief, then combination. Simple inputs may get a player started. Repetition alone should run out of answers. Detailed lessons belong in the booklet.

## Work ledger

The numbered items map to the eleven rows in the local RC1 audit’s Priorities and acceptance table. Reopen each game after a change. Compare a first encounter, a recovery and a deliberate scoring attempt on the revised ROM. Review adjacent effects on other levels, direct builds, frame time, the player's view and player records. Record what actually worked below.

### A. Magic Missile Mayhem

- [x] 2. Replace impossible advice. Distinguish the local linked burst from a continuing score chain, including pause and result cards.
- [x] 4. Resolve low ceiling jumps, intentional climbs, the released bounce, drop-through recovery and repeated pounces. Measure the two different platform gaps.
- [x] 7. Study how arcade bubbles rise and gather. Make it possible to see and plan a group through movement. Test float timing, bounds, upper access, live threats and skill routes in every room. Revisit the narrow patrols and single-pixel Bell Tower setup. Avoid a single winning pattern.
- [x] 10. Rework the shared charging and flying families in motion and in the seal. Check player, Goblin, janitor, indicators and backgrounds against native footage. Reassess the opening, later climbs and finale.

### B. Princess Puddle Jumper

- [x] 6. Compare launch windows, long waits, taps, holds, side steps and transfers. Tune the first three lanes of Flooded Pens and the broader nine-board rhythm. Preserve red end-cap warnings, the deliberate tap off a ride and quicker scoring routes.
- [x] 5. Make three openings read as holes in a solid wall. Show progress for Carl, Mongo and Donut in any gate order without changing existing checkpoint meaning. Check both partial saves, return, misses, restarts and the result.
- [x] 9. Give each crossing role an identity and motion. Separate the ride profiles and materials while preserving recognizable safe tops. Recast the weak lanes, including Over City, repeated rail units and sea hazards. Recheck every edge, pair, surface, direction, bank and backdrop.

### C. Royal Court Chaos

- [x] 1. Make normal fire, dash and a ready Nova apparent before any crystals. Correct the lesson, loss, pause and refill cues. Check both buttons and buffers, the first build decision, six-crystal strategy and editor.
- [x] 3. Remove the payoff for repeated blocked dashes. Preserve genuine escapes. Compare idle, button loops, wall play, varied movement and active pickups across builds. Review nine waves as a sequence, including weak builds, easy fallbacks and score incentives.
- [x] 8. Give the three bosses distinct entry, attack, recovery and damage cues. Make the second lock and the rear opening legible. Test the stars, boss duration and strong upgrades before tuning durability.
- [x] 10. Revisit the 8-pixel cast, Keeper, both Dozers, shots, companions, drops and entry warnings. Inspect the fullest frames and each venue at speed.

### D. Whole cartridge and handoff

- [x] 11. Preserve controls, retries, credits, names, portrait, personal ending, profile format, trophies, bests, map navigation and Select release. Check the collection and direct builds. Keep original masters available and all new art editable.
- [x] Compile an illustrated glossary with a name, visual tell, role, source and limits of the connection. Include signals and props. Distinguish book material from arcade interpretation. Record the detailed instructions for later manual writing without burdening the screen.
- [x] Rebuild from the committed local branch. Verify the exact review bytes, input routes, all 36 stages and 27 gates, difficult alternatives, audio, saves made only in emulators, budget and normal speed playback. Deliver a self-contained local player, review ROM, revision and checksum, before/after art, observations and open questions for Joe. No publishing, merging or flashing.

## Evidence and decisions

The primary checkout remains on the frozen build. The task worktree's first clean build matched SHA-256 42c77e23cd68fe1760bad8ad743edfb5bb69452cf2f4277616fcdd4ac21e8612. The previous illustrated analysis is under Review/RC1 - Cartridge audit in the outer project. New tests use private local tools, existing source artwork and disposable progress only. Emulator results establish behavior. Human play and panel judgments remain Joe's.

### A · Magic Missile Mayhem

The [room notes](../magic/Rooms.md), [art inventory](../magic/Art.md) and [controller results](../magic/Verification.md) cover this pass. The four linked-star cases were a visibility problem as well as a level problem. The most useful improvement came from letting a trapped target gather toward its neighbors while keeping its first moment still. The star count now follows one connected group. A fresh landing, including a late incoming cast, can clear every room. Taking every target alone also works. The special Feed Run guard raises its drink, so it is possible to learn to wait for a rush. The revised goblin, Tuskling Knight, Brindled Vespa and Jikininki have matching seal faces.

A second pass caught unwanted shelf landings after an orb rose, an unthreatening charge at the far end of Feed Run and a requested spell sharing a row with a rising score. Retested both heights, two no-damage tours, the packed row, burst notes, profiles and 1,026 varied inputs. Keep the Watchtower sprint challenging. The alternate sweep and a patient line are also playable. The handoff below records the complete collection replay.

### B · Princess Puddle Jumper

Read the [route chart](../crossing/Boards.md), [visual directory](../crossing/Art.md) and [test report](../crossing/Review.md). One missed opportunity in the first plan was to check the *longest gap between good openings* in addition to their average share. Freight, the circus, the first station and the Akula all benefited. We kept the tight Pens launches alongside three more forgiving ones, preserved the last rail sprint and left both red warning poses in place.

The broad Over City hazard became a circus giraffe carrying lemurs. Together with the life stages of the janitor grub, three recognizable trains and four very different late hazards, this gives individual lanes a story and silhouette. The five moving footholds share only the support rule. Solid walls and the order of rescues remain legible after returning to any checkpoint. Retested the older format and a failed write. A second look at the award frame removed the duplicate time amount. No new input or compulsory tutorial.

### C · Royal Court Chaos

Read the [balance and input record](../survival/Playtest.md), [cast](../survival/Art.md) and [wave notes](../survival/Waves.md). A blocked dash could pay for a full landing blast while Donut stood still. Preserve the inward escape but spend A only when it can go somewhere. Pair the solo opening target with readable ready buttons, separate the two ring shapes, let the boss take the frozen score space and put the unusual rules in the booklet.

Playback includes all 48 map configurations, the first six-gem reset, both boss finishes, 7,488 steering and button probes, 135 variations on the planned route, all four walls and corners, and a second pass through the weaker configurations. A faster base spell made stationary play too successful in the first wave. Keep the current timing. Fast Cast is a friendly first choice. Moving with Mongo and steering Dash Blast reward practice. The [current MAX upgrade](007-integration.md#upgrades) gives Donut three companions. A nearly full row of effects and the fifth gem after the Keeper are good points for human review.

The full Magic sprite bank initially added one launch frame. Reusing the map transfer interval for object colors restored the six-frame crown. The integrated checks passed 36 stages, 27 goals and 18 trophies with the new records and unchanged profile format. The packaged copy passed the same checks.

### D · Ready for private play

**Game source** `d9e31ae398c84941a4b1f5d90238f4ce2aabd08b` · 524,288 bytes · SHA-256 `19cce58c873b0caa819e1e420140694261aa09cbf6d5e1baa7cb4aa0a7c3b7f6`. The later documentation commit leaves the game bytes alone. The source build, clean Git archive rebuild, review cartridge file and player agree. Rebuild directions are in the [project guide](../README.md#build-and-verify). All three direct builds reproduced as well. Keep the frozen tag and the original editable sources in `2bf3fbb`.

The outer project's `Review/Playtest/` holds the offline player, illustrated review, printable field guide, five recordings, Aseprite sources and review evidence. The raw ROM and its checksum are in `ROMs/Review/`. Use a fresh test profile. The convenience entrances are ordinary map visits or recorded input sequences with disposable progress. They leave the title's local profile separate.

| Review question | What we observed | What Joe should judge |
| --- | --- | --- |
| Can I choose between surviving and setting up a burst? | All 18 rooms in one landing each for 130,820, or all 102 targets separately for 15,640. Waiting for three rewarded bigger groups. The quicker pop cleared more often. | Tap and hold under the two shelves. Watch the sentry and decide whether to wait. Try Watchtower at both speeds. |
| Can I learn the traffic without one winning rhythm? | All 27 rescues at 10,270. The Pens now have five openings in a cycle. The two short ones can still punish a late start. Changing one column can bring a wider gap sooner. | Read the wall and party on sight. Try a sidestep, the Tangle finish and two different speeds of transfer on the water. |
| Can I read my options in the crowd? | The two full builds finished at 82,060 and 84,110. One improved result takes the latter to 85,160. Button-only patterns still won 7 of 120 Pen Break trials and none of 120 on Last Call. | Spend B before the first crystal, again just before the sixth and notice the change. Check the Keeper's back and both locks in the Championship. |
| Is the collection intact? | Replayed all 36 stages, both trophy shelves, 18 awards, checkpoints, power changes, wrong inputs, losses, failed saves and returns. Two emulator cores agreed on all 63 recorded result pictures. The busiest first crossing results still transferred in blank. | Review legibility, pacing, interesting failures, repeated play and sound. These need human judgment. Physical controls, panel and battery retention are untested. |

The [booklet directory](Sprite-glossary.md) covers 76 subjects, adaptations, props and signals, plus the trophy key. The [master index](../arcade/Masters.md) tracks 72 Aseprite sources. The illustrated review pairs old and new pixels, lists all 54 lane positions and separates named source material from invented parts of the race or fight. Keep detailed rules in the [player notes](../arcade/Menu-review.md) and future manual. Do not add a compulsory demonstration.

The button recordings, CSV definitions, cycle tests, screen comparison, decoded film and build checks are in the local review's `Evidence/` folder. The cartridge stays untouched pending Joe's own review.
