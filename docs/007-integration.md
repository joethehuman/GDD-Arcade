# 007 · Court upgrades and Clockwork Triplicate

**December 21, 2026 · Ready for the [Chromatic playtest](Roadmap.md#final-handheld-acceptance).** The collection combines 005A (`dfeca2e`) and 005B (`faa7ff8`) on the Book 5 cartridge (`362081d`). The original 007 review at `cf1df04` used the game data from `a859f43`. See `ROMs/Current Main/Build.md` on the project Mac for the main revision and checksum.

## Upgrades

[Prices, marks and older saves](Court-economy.md) · [Menu controls](../arcade/Menu-review.md#upgrades) · [Cast and bite rules](005B-characters.md)

The shop lists **Dash Blast** (1 then 2), **Mongo** (2 then 3) and **Fast Cast** (3 then 4). The first purchase equips itself. Start changes powers for free, even at zero points. The 15th point comes at **112,000** across nine stage bests.

Mongo LV1 has one companion. At LV1 the shop previews **1 → 3 MONGOS**. At MAX it reads **THREE MONGOS**. The pause guide shows the equipped level. The same gold crest occupies stops 0, 3 and 5 on the eight-stop menu orbit, the closest thirds available. Combat keeps its 21/22/21 spacing. The direct Court editor also describes three at MAX.

- The five shop and Controls states passed a 64-frame, full-screen pixel check apiece, including the list, footer and palette. The two branches' Court input sets survived the merge, including the improved early scores and the lower-scoring Bite Club replays.
- Disposable profiles covered all 90 purchase orders, 540 purchases, insufficient funds, free equipment changes, interrupted writes, cold starts and clears crossing several marks. Ties, lower scores and losses did not pay again.
- We reopened nine points in a previous-main campaign, saves from both review builds and an earlier 27-stage profile. Ranks, equipment, progress and trophies survived. Existing points stayed available, with extra credit only where the new prices required it. The complete profile kept 18 trophies and 17 unread stars through a switch and reboot.

| Fresh campaign | Stage 9 total | How the run reached all 15 points |
| --- | ---: | --- |
| Mongo first, kept equipped | 111,610 | Murder Dozer improved from 9,930 to 10,530 for **112,210**. |
| Dash Blast first, then Fast Cast | 111,020 | The Keeper improved from 10,070 to 12,020 for **112,970**. |
| Fast Cast reference route | 112,290 | The last clear crossed the mark. |

## Late Court stages

These are targeted controller checks. The [larger comparison](005B-characters.md#late-stage-comparison) remains the better balance reference. All 14 overlapping Mongo and Fast Cast runs matched 005B on inputs, hits, bites, scores and results. No encounter or power tuning changed during integration.

| MAX | 7 · Pen Break | 8 · Championship | 9 · Hunting Grounds |
| --- | ---: | ---: | ---: |
| Dash Blast | 2/2 | 0/3 | 1/2 |
| Mongo | 2/2 | 2/3 | 1/2 |
| Fast Cast | 2/2 | 2/3 | 1/2 |

**Championship is the key handheld check.** Eight of nine reached the Champion with two or three hearts. All four wins left one. In a separate comparison, each power repeated the same first five waves and entered with three hearts. Backing off when the star appeared turned a Dash Blast loss into a two-heart win and left Mongo with an extra heart. Fast Cast lost with six boss HP remaining. Check the shield, final crash and contact damage. In Hunting Grounds, watch the early swarm and both VRAH landing marks. The Mongo-first campaign cleared the game without equipping Fast Cast.

The seven Mongo runs recorded 317, 287 and 283 bites, including 89 boss hits. Every bite had visible pink pixels. A separate forced case confirmed three different targets in one update, a 16-tick cooldown and skipping a recovering target. With Mongo, Nova overlapped shots on 1,120 updates, five with all three shots in flight. Peak use reached 40 sprites and ten on a line. No expected companion, enemy or shot went missing from the checked lists. A companion could pass behind Donut for up to three frames or another sprite for one. Judge that overlap and the corner turns on the handheld.

## Cartridge checks

The combined ROM passed `check-court`, `check-colors`, `check-book5`, `check-menus` and `check-ending`. The standalone Court run also passed. These covered 27 stages, 18 rooms, 27 gates, 18 trophies, game switching, pause, held input, whole-stage retries, each possible last game, credits and return. The local Binjgb player reproduced PyBoy save data on 16 button routes. No player save or physical cartridge was used.

## Packaging handoff

**Keeper correction · December 21.** For the glossary on page 23 of Booklet Edition 15, the replacement is `Packaging/Native/c-keeper-pose.png` in the 007 handoff. Use the full transparent 16 × 16 PNG. The 16× file in `Enlarged/` is a preview. The printed profile uses the second stride, tiles 64–67 with OBJ4 above OBJ7. The two strides now have a continuous gold visor and a clean shadow below it. The shield rim is level in both strides and the raised stance. The same tiles face left by reflection. All four directions and four poses were checked in normal and flash colors during Stage 6.

The private 007 review folder includes native captures, transparent sprites, artwork and screen registers, plus a separate handoff in `Packaging/`. The original comparisons below use Review 13 and Booklet Edition 14. The separate print project and its approved copy remain unchanged.

- Refresh booklet screens on pages 8 and 10–14, plus the Magic and Court box screens. The page 14 example has three points left and Mongo LV1 selected for the last MAX purchase.
- Page 19 can explain **Clockwork Triplicate** with the original Mongo and two identical copies. The game calls the upgrade **MONGO**.
- Check both tiara glints, the unladen Goblin across all three games, the Court Jikininki and the Mongo Approves portrait. The shelf portrait is 16 × 16 and the card doubles its pixels. Keep the Masquerade guest separate.
