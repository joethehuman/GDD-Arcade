# Arcade · interface review

This report covers an earlier build. For current full-stage retries, permanent upgrades and save behavior, use the [gameplay reference](Gameplay.md).

Local review of the December playtest. The visual baseline is the collection built from `d9e31ae`, SHA-256 `19cce58c873b0caa819e1e420140694261aa09cbf6d5e1baa7cb4aa0a7c3b7f6`. Continue the existing playtest branch. The three games, rules, controls, timing, sprite masters, sound, profile format and artwork are fixed for this pass. Joe reviews before any merge or cartridge work.

## Stage scores · December 16

Use **STAGE** for the attempt and **TOTAL** for the selected game on every saved clear, even when both scores match. **NEW STAGE BEST** appears for a first clear or improvement. A replay that ties or falls short leaves the record line empty. Keep the arithmetic in the [booklet notes](../arcade/Menu-review.md#scores-and-replays). Keep the three totals separate.

The numbered map stops and card headings use stage across all three games. Rooms, waves and boards still describe how each game plays. The record line has its own space above Court’s power choices. A failed save takes precedence over a celebration.

Against the earlier interface build from `46f9acb`, five controller runs in PyBoy reached the same 63 clears at the same frames with matching scores and final saves. Of 49,991 compared frames, only 16 outgoing Court cards changed, eight in each Court run. All object tables matched. The checks read both rows of each tall number, exercise a tie and a lower replay, and cover failed saves and seven-digit totals.

## Working list

First look at the complete 160 × 144 screen, then inspect details enlarged. Follow actual controller routes in motion and check alternate progress, selections, losses, saves and retries with throwaway profiles. Each row records the issue seen in the original ROM and the intended check after layout work.

| Surface and variants | Finding and plan | Status |
| --- | --- | --- |
| Dedication, title, transition | The portrait, signatures, two clear actions and waiting crown already work. Preserve the art and timings. | Identical frames |
| Game picker · all three selections, blank, progress, full, old record, unread awards, save fault | Three boxes compete with the highlight. Zeroes, totals and a formula take more space than the choice. Simplify the framing, retain distinct badges and progress, surface meaningful scores and any warnings. | Revised in ROM |
| Three illustrated maps · all 36 stops | Art and navigation are clear. Instructions, a save note, the key, status and stage caption fill the bottom. Separate the destination, state and actions. | Revised in ROM |
| Maps · first visit, locked, done, next, replay, pending rank, resume, old record | Keep first-use help specific, give current progress or a blocking reason priority. Preserve the map's visible state differences. | Revised in ROM |
| Trophy room · goals, skills, unread stars, locked and earned | Repeated criteria, status, counts and a packed footer dilute focus. Let the shelf identify a trophy and the open card explain it. | Revised in ROM |
| Trophy detail · all 18 before and after earning, multiple new items, final dedication | Keep personal text, unlock criteria, and unread navigation. Check long lines, locked progress and back actions. | Revised in ROM |
| Shared pause · each game, mid-boss, final stage | Three totals and bonus lessons obscure the current game and resume action. Group stage and score, keep immediate controls. | Revised in ROM |
| Clear and final cards · 36 stages, first, higher, equal, lower, multi-trophy | The same score can appear three times amid arithmetic. Lead with the result, record context and one useful highlight. Keep visible award notices. | Revised in ROM |
| Loss and retry · hearts and waves | Repeated explanations distract from recovery. A reason and next action should stand out. | Revised in ROM |
| Restart board · entry, cancel, confirm, interrupted/failed write | Group what is at risk. Preserve cancel default, release guard, protected best, error priority and exact restart logic. | Revised in ROM |
| Save and migration states · failed gate, miss, unrecorded result, map, picker | Errors and earlier scores must survive simplification. Test under an induced failure on disposable data. | Revised in ROM |
| Court · first wave lesson, pending choice and next power | Several near-identical headings, ranks and rules compete. Keep the objective, the buttons and the selected benefit. | Revised in ROM |
| Court · replay allocation, spent, refunded, incomplete, full | Make the active row, remaining ranks, refund and play/cancel actions obvious. Preserve the allocation gate. | Revised in ROM |
| Magic live · opening, trapping, links, pop window, warnings, close | Seven score digits crowd hearts, multiplier and clock. Repeated captions compete with targets. Keep the active timing cues visible. | Revised in ROM |
| Court live · ready, recharge, refills, Surge, chains, bosses | Touching labels and repeated button text join into one string. Separate abilities and charge. Keep attack tells and vulnerability readable. | Revised in ROM |
| Puddle live · roads, rafts, diving, gates, misses, rescues | Two seven-digit scores and incidental point messages fill the sign. Prioritize party, rescue progress, current score and immediate hazards. | Revised in ROM |
| Manual handoff | Record moved scoring, bonuses, controls, symbols and save details against the current source. | Recorded below |
| Review and isolation | Rebuild the three direct cartridges and collection. Check real frames, input/release, audio, scores, saves, timing and unchanged art. Provide a local comparison and a playable copy with separate storage. | Verified locally, awaiting Joe’s review |

## Layout rules

- Make the current decision the most legible thing on a quiet screen. Use the existing dark ground, warm type, gold focus and cool secondary information. Give adjacent button groups breathing room.
- Keep the place, live status and current score in consistent positions. Let urgent information replace less important text. Leave the playing area intact.
- Put explanations and point tables in the booklet. Keep controls, consequences and the feedback that changes the next move on the device.
- Check a fresh start as carefully as an established profile. Preserve Select as the escape from a game and use only disposable progress during checks.

## Baseline record

The original selector checks passed. Inspected the routes, both trophy shelves and individual cards, first-use states, power selections, saved crossings and representative warnings. Captured five complete input runs including a different Court build and an alternate approach to Magic. Their score, save, object and playfield records are the comparison for the new cartridge.

## Navigation

- The active game owns one total next to a trophy count or new-prize notice. Stage segments, fractions, motion and pointer still identify the selected route. The archived high retains its own OLD label. A failed write takes priority.
- The map's path already shows checks, diamonds, locks and saved flags. A first visit uses the free line for a single objective. Replays show the stage best. Unfinished boards and pending powers take precedence. A save warning can replace the status without silently renaming the action.
- Each shelf now pairs its name with one count. The selected trophy and state sit above the same bottom action line as the maps. The opened case carries the goal, progress or personal inscription. New stars and Next retain their original meaning.

## Cards and powers

- Two fixed columns keep the score for this attempt and the game total in the same place on first clears, replays and finales. Only a new stage record gets a gold message.
- One performance highlight replaces the bonus table. The end-of-game laurels and messages remain. The cup, full trophy name and NEW or rotating counter share one row. A failed check uses that space for a cartridge warning.
- The map names also identify pauses, retries and ordinary results. Pauses show the current attempt and an earned best. Court bosses retain an opening cue and live prize. Restarting Puddle still shows the stakes and requires separate confirmation.
- Court's opening lesson, power choice, cold-boot pending choice and replay editor now use the same lettering and footer as the other cards. The editor shows the current split. A new pick previews the rank on offer. The cursor drives a single effect line.
- During review a short restart amount covered the end of POINTS LOST. The corrected renderer writes the value before the label. The restart check reads both lines back from the signed map. The card checks read the two large scores, record message, trophy rotation and pause fields. They verify the credited points internally.

Magic's clock affects its time bonus. Running it down does not end a room. The separate tool cartridges keep their own development-only flows. The complete shared menus are on the three-game cartridge.

## Live play

- The top row keeps a right-aligned score with one visible zero at the start. Seven digits still fit. Magic shows the room in the gold slot until the timed scoring chain takes over. The blue linked count below means a single landing can pop that group.
- Magic's lower line gives priority to break, drop, climb and lure cues. In the first three rooms Jump stays visible if a player holds Trap immediately. In Feed Run, holding Trap with three linked must still identify the knight. Checked both 18-room input routes, the full Feed Run alternatives, overflow, warnings, death and recovery.
- Court separates the two button readouts. A solid key and name mean ready. Outlines and bars show recharge. A live chain replaces the wave number. The separate gold 2× chip now has space on both sides, even for a chain of 12. In duels, health and attack cues retain the whole top strip after the hearts. A bolt replaces the score chip for faster casts and any links share its location. All six refill cells remain visible. Tested the two builds, cooldown boundaries, wall feedback, pickups, alternate ranks, every boss and isolated high counts.
- Puddle groups board, filled gates and the current attempt above the route. The clock and the full rescue award never appear together. A miss clears the lost bonus. Precision glints, chimes and score changes stay intact without replacing the route. The first ride, linked traffic, dipping decks and gate corrections still get words when useful. A failed write survives the short rescue animation and stays on the bank until the next hop. A failed miss keeps the retry action. Confirmed all 54 gate orders, both partial resumes for each, each separate warning priority, retries, failed verification and recovery with disposable data.

## Second inspection

The power offer originally previewed three simultaneous 1/2 values on a fresh wave. It now shows each possible change with an arrow. Setup alone uses fractions. MAX still skips selection. The Perfect Balance case describes the two centered rides and a gate now that score flashes no longer interrupt the route. The map test showed exactly one 8 × 8 lock lighting up per blocked tap. Dedication, title and the waiting crown matched the prior playtest.

## Manual handoff

See [the collection guide](../arcade/Menu-review.md) for the controls, all trophies, ranks, retries and legacy behavior. These details have a permanent home off the playfield.

| Topic | What to explain |
| --- | --- |
| Records | Only a completed stage can improve its best. Each game adds its own bests. A replay adds only the improvement. A trophy can still be new on a tie or a lower score. An older imported high is separate. |
| [Magic](../magic/Rooms.md) | Stars mark the largest linked group. The 120-step gold meter can span separate landings. Points double from 100 through 6,400 on the seventh pop. A one-pounce room adds 500. Each remaining second adds 10. Zero on the clock is safe. |
| [Court](../survival/Waves.md) | The nearest foe draws the automatic cast. A dashes and B triggers Nova. Crystals shorten its wait, six refill it and trigger Surge. Ordinary enemies pay 30 and crystals 20. Surge doubles both and halves the cast interval. A blast adds 20 for its second kill, 40 for the third, then another 20 per extra step. A clear pays 100 per remaining heart. |
| Court duels | At the bell ordinary points stop. Crystals still refuel Nova and speed up casts. The multiplier by the boss bar applies to damage. A fast win pays 4,500. Each expired star costs 500 down to a minimum of 1,000. Start shows the current award. |
| [Puddle](../crossing/README.md) | Donut escorts Carl, Mongo and finally herself into any open gold arch. New rows are worth 10. A close departure or centered landing can add 20. A gate pays 100 plus the remaining speed award, which starts at 150 and loses 10 per second after the first hop. Crossing all three without a miss adds 100. A fall forfeits the climb and the clean bonus. Lit gates survive only while a heart remains. |

## Comparison method

Use the December 15 playtest’s same five controller recordings on both images with fresh in-memory RAM. Sample each game at its own input read, before it changes simulation state. Separately compare the visible rectangle below the top eight pixels and above the bottom eight for Magic and Court, or all pixels below the two top rows for Puddle. Include the complete physical object table. Court changes display mode while the previous card is still on screen for one frame per wave. Count those 18 frames as outgoing menus in the visual comparison.

The first integrated pass covered 64,030 display ticks, 61,732 game input reads, 49,973 matching playfield frames, 49,991 identical object tables and 63 stage clears. Tracked controls, positions, scores, timers, health, results, card arrival frames and final save bytes matched. Readable sound settings matched at the input checks. The instantaneous channel-on bit in PyBoy differed at three reads in Magic room 12. These are emulator measurements. Only Joe can judge the physical display and the final feel.

## Earlier interface handoff · December 16

The reviewed collection comes from `46f9acb023efb37cd66d3401edce2e992caf6cf1`. Its SHA-256 is `c3f213a27aec51a006e2f6885f10aa74983c36351b1b16ed9f34f948486e6747`. A clean source rebuild reproduced the collection and each of the three direct images. The delivered 512 KiB ROM and offline player contain identical cartridge bytes. The playtest branch stays local pending Joe’s review.

The second core, Binjgb, ran all five controller recordings against both ROMs. Its 63 result checks, playfield comparison and final save digests agreed with the PyBoy findings. Binjgb also measured five differences in instantaneous sound channel status and three in sampled sound settings. Listening checks on recorded excerpts found no missed cues. Audio timing is not sample-identical. No audio source changed.

The private review folder contains a 12-stop tour through 323 paired views, two comparison sheets, an offline player with separate progress, a normal-speed recording, draft booklet text and the comparison records. The 36 map stops each have a gameplay and result view. All 18 trophies have locked and earned shelf and card views. The player and gallery controls were checked with local command-line tests. Browser presentation and the physical device remain outside these checks.
