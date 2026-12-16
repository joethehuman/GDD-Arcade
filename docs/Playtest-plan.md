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
- [x] 10. Rework the shared charging and flying families in motion and in the seal. Check player, scavenger, janitor, indicators and backgrounds against native footage. Reassess the opening, later climbs and finale.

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

- [ ] 11. Preserve controls, retries, credits, names, portrait, personal ending, profile format, trophies, bests, map navigation and Select release. Check the collection and direct builds. Keep original masters available and all new art editable.
- [ ] Compile an illustrated glossary with a name, visual tell, role, source and limits of the connection. Include signals and props. Distinguish book material from arcade interpretation. Record the detailed instructions for later manual writing without burdening the screen.
- [ ] Rebuild from the committed local branch. Verify the exact review bytes, input routes, all 36 stages and 27 gates, difficult alternatives, audio, saves made only in emulators, budget and normal speed playback. Deliver a self-contained local player, review ROM, revision and checksum, before/after art, observations and open questions for Joe. No publishing, merging or flashing.

## Evidence and decisions

The primary checkout remains on the frozen build. The task worktree's first clean build matched SHA-256 42c77e23cd68fe1760bad8ad743edfb5bb69452cf2f4277616fcdd4ac21e8612. The previous illustrated analysis is under Review/RC1 - Cartridge audit in the outer project. New tests use private local tools, existing source artwork and disposable progress only. Emulator results establish behavior. Human play and panel judgments remain Joe's.

### A · Magic Missile Mayhem

The [room notes](../magic/Rooms.md), [art inventory](../magic/Art.md) and [controller results](../magic/Verification.md) cover this pass. The four linked-star cases were a visibility problem as well as a level problem. The most useful improvement came from letting a trapped target gather toward its neighbors while keeping its first moment still. The star count now follows one connected group. A fresh landing, including a late incoming cast, can clear every room. Taking every target alone also works. The special Feed Run guard raises its drink, so it is possible to learn to wait for a rush. The revised goblin, Tuskling Knight, Brindled Vespa and Jikininki have matching seal faces.

A second pass caught unwanted shelf landings after an orb rose, an unthreatening charge at the far end of Feed Run and a requested spell sharing a row with a rising score. Retested both heights, two no-damage tours, the packed row, burst notes, profiles and 1,026 varied inputs. Keep the Watchtower sprint challenging. The alternate sweep and a patient line are also playable. The complete collection will be replayed again after all three batches.

### B · Princess Puddle Jumper

Read the [route chart](../crossing/Boards.md), [visual directory](../crossing/Art.md) and [test report](../crossing/Review.md). One missed opportunity in the first plan was to check the *longest gap between good openings* in addition to their average share. Freight, the circus, the first station and the Akula all benefited. We kept the tight Pens launches alongside three more forgiving ones, preserved the last rail sprint and left both red warning poses in place.

The broad Over City hazard became a circus giraffe carrying lemurs. Together with the life stages of the janitor grub, three recognizable trains and four very different late hazards, this gives individual lanes a story and silhouette. The five moving footholds share only the support rule. Solid walls and the order of rescues remain legible after returning to any checkpoint. Retested the older format and a failed write. A second look at the award frame removed the duplicate time amount. No new input or compulsory tutorial.

### C · Royal Court Chaos

Read the [balance and input record](../survival/Playtest.md), [cast](../survival/Art.md) and [wave notes](../survival/Waves.md). The slowest surprise was how much the landing effect paid when Donut never moved. Preserve the inward escape but spend A only when it can go somewhere. Pair the solo opening target with readable ready buttons, separate the two ring shapes, let the boss take the frozen score space and put the unusual rules in the booklet.

Playback includes all 48 map configurations, the first six-gem reset, both boss finishes, 7,488 steering and button probes, 135 variations on the planned route, all four walls and corners, and a second pass through the weaker configurations. A faster base spell made stationary play too successful in the first wave. Keep the current timing. Fast Cast is a friendly first choice. Moving with the two companions and steering the landing burst pays for practice. A nearly full row of effects and the fifth gem after the Keeper are good points for human review.

The full Magic sprite bank initially added one launch frame. Reusing the map transfer interval for object colors restored the six-frame crown. The integrated checks passed 36 stages, 27 goals and 18 trophies with the new records and unchanged profile format. Repeat against the packaged bytes at handoff.
