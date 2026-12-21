# Royal Court Chaos · Permanent upgrades

**Collection only · [007 integrated review](007-integration.md).** Buy a level with A. The first purchase equips itself. Later purchases leave your choice alone. Start switches to any owned power for free, even at zero points. B returns to the same map or result. Select exits to the picker.

| Power | LV1 | From LV1 to MAX | Both levels |
| --- | ---: | ---: | ---: |
| Dash Blast | 1 | 2 | 3 |
| Mongo | 2 | 3 | 5 |
| Fast Cast | 3 | 4 | 7 |
| **Total** | **6** | **9** | **15** |

## Milestones

Each new mark pays one point. A clear can cross several. Court adds the nine stage bests, so only the improvement on a replay counts. Losses, ties and lower clears pay nothing.

| Point | Court total | Point | Court total | Point | Court total |
| ---: | ---: | ---: | ---: | ---: | ---: |
| 1 | 2,000 | 6 | 34,000 | 11 | 74,000 |
| 2 | 6,000 | 7 | 42,000 | 12 | 82,000 |
| 3 | 12,000 | 8 | 50,000 | 13 | 90,000 |
| 4 | 19,000 | 9 | 58,000 | 14 | 100,000 |
| 5 | 26,000 | 10 | 66,000 | 15 | **112,000** |

In the [Book 5 tests](Book5-review.md), Fast Cast MAX cleared 10 of 12 late attempts, Mongo 5 and Dash Blast 3. Championship was the hardest stage. A player saving for Fast Cast can buy MAX at 42,000. Buying both Mongo levels first moves that target to 82,000. Adding Dash Blast LV1 moves it to 90,000. All six levels fit the same 15 points in any order.

## Playthroughs

Before Triplicate, six controller runs on 005A (`dfeca2e`) started with blank test cartridges. They used the Book 5 approach to steering, with varied reaction times and retries after losses. These are examples of achievable scores. They cannot predict a player's win rate.

| Purchase order | First Fast Cast MAX | Total after Stage 9 | Better clears to finish |
| --- | --- | ---: | ---: |
| Save for Fast Cast | After 5 | 109,410 | 2 |
| Save for Fast Cast, slower start | After 5 | 108,830 | 3 |
| Dash Blast MAX, then Fast Cast | After 7 | 111,020 | 1 |
| Mongo MAX, then Fast Cast | After 8 | 111,330 | 1 |
| Dash Blast LV1, Mongo MAX, then Fast Cast | After 9 | 110,850 | 1 |
| Both other powers at MAX first | After 9 | 115,270 | 0 |

- Green Room paid 4,430–5,470, enough for Dash Blast. All six runs could afford Mongo by the second clear if they saved. A slower start at 11,390 left Fast Cast one point away. Improving Green Room from 4,430 to 5,530 brought the total to 12,490 before Murder Dozer.
- The Mongo-first run reached 90,800 after Championship. The mixed run reached 89,570. In a second run from that save, replaying Murder Dozer with Mongo raised the total to 90,640 and bought Fast Cast MAX **before** Stage 9.
- Only the last proposed mark changed. At 110,000, four runs could finish buying everything by the finale. At 112,000, one could, and the other five finished within one to three improved clears. The [fixed reference route](../arcade/court-inputs.json) also reaches 112,290 without replaying.

## Existing saves

[Save code](../arcade/save.asm) keeps the old power IDs, rank bits, scores, trophies and equipment. For a valid one-point-per-level save, compute the old unspent balance from the old thresholds. If the new points cannot cover both the repriced ranks and that balance, grant the shortfall once.

- **Example.** Fast Cast MAX at 20,000 used to leave one point. The new curve pays four and the ranks cost seven. Four points of credit preserve the rank and the point left over.
- Opening the menu writes nothing. On the next real Court save with owned levels, byte 48 stores bit 7 and the fixed credit. Future clears add new milestones normally. The budget stops at 15 so MAX owners never receive unusable points. Fresh purchases get no credit.

[Controller checks](../arcade/check_court.py) cover the thresholds, purchases, equipment, saves, full campaign and retries. The [player guide](../arcade/Menu-review.md#upgrades) describes the display.

## Booklet handoff

For page 14, use the current 160 × 144 `Screens/upgrades.png` from the [007 packaging handoff](007-integration.md#packaging-handoff). The following notes describe the game. The separate booklet project owns the copy.

- **Intro** · As your Court total grows, you earn up to 15 points to spend on powers. Press Start on the map or a results screen to open Upgrades.
- **Buy** · Press A to buy a level or B to go back.
- **Equip** · Your first power equips itself. Highlight a power you own and press Start to switch for free. Prices show LV1, then MAX.
- **Dash Blast** · 1 + 2 points. Each dash ends with a blast. MAX adds range and damage.
- **Mongo** · 2 + 3 points. Mongo circles Donut and bites. At MAX, Clockwork Triplicate gives him two identical copies. All three can bite.
- **Fast Cast** · 3 + 4 points. Donut fires faster. At MAX, she’s even quicker against bosses.
