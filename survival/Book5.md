# Royal Court Chaos · The last two stops

[Full stage rules](Waves.md) · [Silhouettes and tiles](Art.md) · [Booklet and integration notes](Book5-handoff.md)

The original Court review used `49d4851` on `a27eae3`. The [combined play review](../docs/Book5-review.md#royal-court-chaos) adds the three-game measurements. See the [main handoff](../docs/Roadmap.md#final-handheld-acceptance) for physical checks.

## From Championship to Hunting Grounds

The arena show ends one stop earlier. Stage 8 gives the crowd two of its best late events, Feeding Frenzy and Last Call, after Roll Call, The Night Shift and Royal Guard. Shorter packs leave room for the full 88-HP title bout. The reinforced Dozer still leads its second charge, adds a third below half and exposes its visor for 54 ticks of triple damage. Cups, laurels, speaker boxes and checked trim share the crown floor.

The last stop breaks out of the tournament. Foliage frames a split stone gate, a scratched floor and a dim mask. Entry warnings keep their familiar edge positions. Listen for a 3 + 3 + 2 bass pulse and a separate duel melody. Silence the sound and the cues still change shape.

A new orange raptor teaches the final move. Watch for its folded crest. It has already chosen a point ahead of Donut. Cut across its path. The first pack introduces that dodge, the side switches make it harder and the crowned runners tempt Donut to chase straight through the escorts. The last two waves reward saving a dash for a blocked lane and picking up the sixth crystal on the way out.

VRAH stalks, marks the floor and leaps. The mark starts thin and thickens when fixed. Clear it on foot or dash. The cut only hits on landing. Red outer hooks call for another jump before the shell opens. A higher double chirp and a fresh mark announce the return. At the star, close in with Mongo, time a Dash Blast landing or keep Fast Cast firing. Every attack deals double damage. Turn sideways for the three thorns after the retreat. A full [timing table](Waves.md#encounters) describes the safe intervals.

## Book 5 references

| Detail | What the book supplies | What the arcade adds |
| --- | --- | --- |
| HUNTING GROUNDS | The sixth floor, a jungle full of dinosaurs and visiting hunters whose prey can fight back. [Penguin · The Butcher’s Masquerade](https://www.penguin.com.au/books/the-butchers-masquerade-9780241829820) | The ruined ring, Quill species, side gates, crowns and five-wave sequence. |
| HUNTER KILLER | A red dagger accompanies Donut’s mark for killing a hunter with her spell. [Royal Archives · Book 5 index](https://dcc.nospoilers.wiki/book-5) | The dagger sits on the wave introduction. The existing gold crowns count targets. This adds no trophy or permanent ability. |
| A mask in the floor | The masquerade in the title. [Penguin Random House · Book 5](https://www.penguinrandomhouse.com/books/788552/the-butchers-masquerade-by-matt-dinniman/hardcover/) | A low-contrast stone inlay, repeated on the map arch. |
| VRAH | The name and hunting premise. [Penguin · Book 5](https://www.penguin.com.au/books/the-butchers-masquerade-9780241829820) | An original mantis fighter, hook signals, leaps, thorns, recovery, purse and “WHO HUNTED WHOM?” The duel is an arcade invention. |

Jungle Patrol, Hunting Season, Ambush and The Last Hunt are descriptive wave titles. The Championship is the arcade’s own televised rematch with the Book 1 vehicle. The new art uses original pixel clusters. The reference boundary is the end of Book 5.

## Timing and pressure

The Stage Attempts comparison at `cec4612` measured about 110 seconds to reach the old final boss. That lead-in was expensive to repeat. For this pass, time starts with the first active wave tick, includes intermissions and the Royal Favor choice and stops on the first active boss tick. The controllers differ between studies.

| Stage | Reached the duel | Clears by Fast Cast / Mongo / Dash Blast | Lead-in | Duel on clears | Full clear |
| --- | ---: | ---: | ---: | ---: | ---: |
| 7 · Pen Break | — | 3 / 1 / 1 | — | — | 97–101 s |
| 8 · Championship | 7/9 | 2 / 1 / 1 | 82–87 s | 11–18 s | 94–100 s |
| 9 · Hunting Grounds | 8/9 | 3 / 3 / 2 | 68–72 s | 13–23 s | 82–94 s |

Each column for a power has three attempts at MAX per stage. The PyBoy controller uses exact on-screen positions, visible attack phases, marks and readiness. It samples every 9 ± 3, 12 ± 3 or 16 ± 4 ticks, continues the previous input for four of those ticks and sometimes misses an action or turns 45 degrees wide. These are small deterministic comparisons. They do not predict Jessie’s chances.

At the middle cadence all three MAX powers beat Stage 9 when reacting to the marks. A simpler chase-and-circle response with the same three starting routes won once. In four further single attempts at that cadence, Mongo LV1 and Dash Blast LV1 cleared, Fast Cast LV1 reached VRAH and lost, and the run without a power ended in Ambush. Two further delayed runs without a power ended in Feeding Frenzy and Hunting Season. A separate controller with precise crystal routing, decisions every 8 ± 2 ticks and no extra four-tick hold cleared both stages unequipped, with two hearts at the cup and one in the hunt. This checks feasibility. It takes unusually accurate play.

The first landing gives 30 ticks after lock. The faster return gives 25. Each has its own tell.

**What to judge in hand.** Championship was the tougher clear. VRAH is a longer fight but becomes much safer once you recognize the second mark. Check that turning from the edge feels fair, that the two chirps cut through casts on the speaker, and that the orange raptor reads separately from Mongo. If the return feels too quick, revisit its 27-tick warning before changing the waves. Keep the shorter journey to the fight.

## Rewards and continuity

Three hearts and empty stage resources at Wave 1. A after any defeat starts there. Both stages restore a missing heart after Waves 2 and 5. Take a fresh Royal Favor after Wave 2. Regular hearts are still available and both final duels can offer a heart. No checkpoint, save field, equipment rule or trophy ID changed.

The Champion starts at 6,500 and VRAH at 9,500. The first two expired stars in the hunt are free. The other purses and the 500 decrement to a 1,000 floor stay intact. This puts the shorter stages in reach of existing records without paying players to farm extra attackers. The original Book 5 Fast Cast clear totaled 113,420 compared with 114,250 before that integration. Separate successful MAX runs posted 19,130 and 20,920 against earlier 18,690 and 20,680 bests. The [current upgrade campaign](../docs/Court-economy.md) reaches 73,750 after Pen Break and 112,290 after VRAH, passing all 15 marks.

The [collection test](../arcade/check_court.py) checks all four boss losses and Wave 1 resets, equipment, point accounting, old records, healing and Bite Club on lower replays. The original final-stage record also survived a load from a disposable main save, improved to 20,920 and survived another cold boot. Ordinary and 27th-stage Court finishes retain Grand Champion and the credits.

Across two direct clears the [visibility check](oam_check.py) checked 73,185 active updates. The late-stage sample separately checked 130,462 active collection frames, with no missed updates and no missing in-bounds companions among 76,180 checks. Peaks reached **40 objects and 10 per line**. The budget is full on those frames. Donut, threats, landing marks and thorns precede optional glints. A full Nova takes precedence over Dash Blast. In the collection the player equips one power at a time.

See [build and test instructions](README.md#build-and-reproduce). This is emulator evidence only.
