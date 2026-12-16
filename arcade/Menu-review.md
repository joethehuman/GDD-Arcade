# Playing Goddamnit Donut Arcade

Jessie has one automatic profile. Every unlocked room, wave and board stays open. Beat a stage to unlock the next one. Return to any checked stop for a better score or a trophy.

| Screen | Controls and progress |
| --- | --- |
| Dedication and title | A or Start skips the dedication. Release, then press A or Start at the title to choose a game. B opens the trophy room. |
| Choose a game | Each row shows stages cleared and a progress bar. **TOTAL** belongs to the selected game and adds up its stage bests. The cup counts trophies across all three games. Gold **NEW** shows how many still need opening. Move with the D-pad. A or Start opens the map, Select opens trophies and B returns to the title. |
| Map | Follow the winding path with the D-pad. The crown starts on the next open stop, or the final stop once all are clear. Checks mark completed stages. The diamond marks the next one. Locked stops flash when approached. Highlight a check to see its best and choose Replay. A flag marks each unfinished board, even on replay. Press A on a flag to resume. Hold a direction to cross a long row. |
| Launch | A plays. Start opens powers on waves 2–9 and otherwise plays. Release to launch. B or Select returns to the picker. Select also cancels a held launch. |
| Playing | Start pauses and resumes. The pause card shows the stage name, current score and any recorded best. The picker keeps the game total. Select returns to the same game in the picker. A retries a loss. A missed crossing keeps banked gates. |
| Restart Board | Pause Princess Puddle Jumper with Start. Press Down, release and tap A to see the gates and points at risk. The choice starts on Cancel. Press Down again, release and tap A alone to restart. B backs out. Start resumes. |
| Clear | **STAGE** shows your score for this attempt. **TOTAL** shows your running score for this game. **NEW STAGE BEST** marks your first clear or an improved score. Cups and laurels mark each finale. A advances or returns to the map after the last stage. B retries. Start goes to the map at this stage. |
| Trophy room | Use the D-pad to select, Start to switch between Goals and Skills, A to open a case, and Left or Right to browse cards. B steps back. Select returns to the title or picker. A new trophy notice leads to the latest prize. Stars mark unopened cases, including after a power cycle. A on a card jumps to the next new trophy until all have been viewed. |

## Scores and replays

Each game keeps its own total. A stage is one room in Magic, one wave in Court or one full board in Puddle. Each completed stage contributes its best score. Beat that score on a replay and the new score takes its place.

For example, 740 in Moon Court and 3,980 in Furnace give Magic a total of 4,720. Improve Moon Court to 2,390 and the card shows **STAGE 2390** and **TOTAL 6370** with **NEW STAGE BEST** underneath. Match that record or score less and the total stays at 6,370. You can still win a trophy on a replay.

- **Magic Missile Mayhem** starts every room at zero with three hearts. Stars show one linked group that will pop on a landing. The gold chain replaces the room number while its timer runs. It can span several landings. Add 500 for clearing in one pounce and 10 per second left. The record commits on a surviving clear before the celebration.
- **Royal Court Chaos** starts each wave with four hearts, fresh score, crystal meter and chain. DASH and NOVA mean A and B are ready. Each crystal shortens the wait for B. Six crystals refill Nova and start a temporary Surge. During Surge, Donut casts twice as fast and earns double points for ordinary kills and crystals. A gold 2× marks that score bonus. In a duel, the bolt means faster casting and the multiplier near the boss bar refers to damage. The blast count borrows the wave position or appears beside the bolt during a duel.
  - Clears of waves 1, 2, 4 and 6 grant a rank. The arrow previews the change for each power. Use the D-pad to choose one and A to accept. The setup editor shows current ranks as fractions.
  - On the map, A replays the remembered setup or reopens a pending pick. Start opens the editor on waves 2–9. Up and Down select a power, Left refunds and Right invests. Spend all points to play with A. B cancels. Each power caps at two. Waves 1–9 allow **0, 1, 2, 2, 3, 3, 4, 4, 4** ranks. Earlier clears preserve later setups. Advancing directly carries the chosen powers forward.
  - During a boss fight, crystals still fuel attacks. Reinforcements and pickups stop awarding points. Finish quickly for up to 4,500 points. Each time a star fades, the bonus drops by 500 to a minimum of 1,000. Pause to see the current bonus.
- **Princess Puddle Jumper** banks each distinct gate and its actual points. Donut escorts Carl, Mongo and herself in that order. Fill any gold gate to see the next badge. A gate earns 100 plus up to 150 for speed. A clean board earns 100 extra. Each board can have its own unfinished attempt, including on replay. A miss discards only the climb and forfeits the clean bonus. Once a gate is banked, misses also persist. A lit gate cannot pay twice. The third gate replaces the checkpoint with a completed attempt in the same save. Only then can it change the board record.
  - The top row shows the board, occupied gates and live points. The second row leads with the next crossing or a hazard. The number by the clock is the remaining speed bonus. A rescue replaces it with the whole award. Glints mark precision points.
  - Restart Board clears just this attempt, including gates, points, misses and quick rescues. All bests, trophies, unlocks and other boards’ checkpoints survive. A failed save keeps you paused with your attempt intact.

## All 18 trophies

Goals count unique stages. Skills can be earned on any attempt that meets the condition, including a replay. A locked case shows the best progress so far. When one clear earns several prizes, their names cycle on the result card. You can leave immediately and still find them all in the trophy room. Opening one card clears just its star. A power cycle restores the remaining stars without repeating the unlock chime. Clearing all 36 still reveals Jessie's original message, independent of skill trophies.

| Shelf | Trophy | Unlock |
| --- | --- | --- |
| Goals | Spellbound | Clear room 3. |
| Goals | Dozer Dodger | Defeat the Murder Dozer in wave 3. |
| Goals | Mongo Approves | Clear board 3. |
| Goals | Triple Threat | Clear one stage in each game. |
| Goals | Halfway to Royalty | Clear 18 different stages. |
| Goals | Best in Show | Clear all 18 rooms. |
| Goals | Long Live the Queen | Clear all nine waves. |
| Goals | Puddle Queen | Clear all nine boards. |
| Goals | Grand Champion | Clear all 36 stages. |
| Magic | Chain of Command | Clear a room with a chain of at least five. |
| Magic | Flawless Coat | Clear a room with all three hearts. |
| Magic | One and Done | Clear a room with a single successful pounce. |
| Court | Crowd Control | Win a wave after defeating at least five enemies with one blast. |
| Court | Velvet Rope | Clear wave 3 or later with all four hearts. |
| Court | Bite Club | Win a wave in which Mongo damages the boss. |
| Puddle | Dry Clean Only | Rescue all three gates on a board without a miss. |
| Puddle | Express Delivery | Rescue three different gates on one board, each before the third clock deduction. The clock starts on the first hop of each successful crossing and counts 180 active ticks. |
| Puddle | Perfect Balance | Land near the center of two rides on new rows and reach a gate on the same crossing. |

## One automatic save

[Save code](save.asm) keeps separate copies for each game inside one 8 KiB battery RAM bank. It reserves the original 192 bytes for import and leaves a 64-byte gap. The three 256-byte pages at `$a100–$a3ff` each contain two 128-byte slots. Batch 4 uses 54 bytes at `$a400–$a435` for optional unread markers. The remaining 7,114 bytes are free.

Each slot holds an 80-byte payload, CRC-16/CCITT-FALSE and a final commit marker. The [layout](api.inc) includes a contiguous clear count, recomputed total, archived high, three skill records, per-stage bests, game-specific fields, format, game ID and wrapping generation. Court packs three ranks and a pending or chosen flag per wave. Puddle keeps the score, gate mask, miss count and number of fast gates per unfinished board. Payload bytes 73 and 74 hold nine order bits. In a two-gate save, a set bit puts Carl to the right of Mongo. An older zero-filled slot places him on the left. The order changes the badges only. [Unlock rules](pages.asm) derive both shelves from these fields. The current ribbon is temporary. An unread star never grants a trophy.

The inactive copy is invalidated, written, read back and marked valid last. Only then is the other copy refreshed. An interrupted update leaves the prior or new complete record. Loading checks marker, format, game, bounds and CRC and chooses the newer valid generation. On a failed write, the result says **NOT SAVED** or the checkpoint screen warns **SAVE FAILED!**. At the starting bank a failed gate or miss keeps its warning until the next hop. The last verified save is still the safe point. Neither copy can protect against total loss of battery RAM.

### Unread trophies

[Save code](save.asm) records each newly earned trophy only after a profile write verifies. Three 18-byte arrays hold the one-based award order, its complement and a check byte tied to the trophy ID. The order goes last. Opening a card zeroes only its order byte. The two score copies, CRCs and generations stay untouched. Cold boot reads and validates existing stars only for earned trophies, then rebuilds the list in order. Earlier saves need no conversion and get no new stars for old awards.

A power loss during this optional write can lose a star. A failed dismissal can leave a star visible after reboot. All earned cases remain available from either shelf. The [recovery checks](check_menus.py) cover out-of-order reads, stale and damaged markers and several prizes from one clear.

### Older cartridges

The approved `90b5613` format stores cumulative highs. The loader imports unlocks, progression trophies, pending powers, gate masks and misses. **OLD** shows the selected game’s former high beside its total. No historical high is divided among stages or included in the new total. A completed stop without a known score says **NO SCORE YET** until cleared again.

An unfinished first board has a known gate subtotal. On later old boards the prior boards' points cannot be separated, so only the remaining gates and any legitimate finish bonus count toward that first record. Replaying the board can replace it. The original bytes stay untouched. Import is per game and the new format is written only when progress changes.

## Verification

Use the [build instructions](../README.md#build-and-verify). `make check-menus` runs the integrated controller routes, [isolated recovery cases](check_profiles.py) and [Restart Board checks](../crossing/check_restart.py). To check a review copy after building, run `"$PYTHON" arcade/check_menus.py "path/to/copy.gbc"`. It checks byte identity before using the linked symbols. Captures go to `build/arcade/selector/`. Never supply a player's save. Emulator checks do not establish physical cartridge persistence.
