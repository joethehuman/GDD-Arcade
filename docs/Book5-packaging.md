# Goddamnit Donut Arcade · Book 5 packaging handoff

**Private gift for Jessie · December 20, 2026.** This handoff covers all three games together. The separate packaging project is unchanged. Use the source and SHA-256 in `ROMs/Current Main/Build.md` for the next proof. Recheck against the accepted cartridge before printing.

[Complete stage index and scoring](Gameplay.md) · [Sprite glossary](Sprite-glossary.md) · [Editable art](../arcade/Masters.md) · [Trophy conditions](../arcade/Menu-review.md#all-18-trophies)

## Changes to Review 10

The current proof uses **Booklet Edition 11** and **Box Four-flap 05**. Keep Joe’s wording elsewhere. The two text changes and one image replacement below cover the required updates found in the current copy and screen registers.

| Location | Next proof |
| --- | --- |
| p. 7 · `hatchery.png` | Replace the full Stage 1 Puddle map. The locked final landmark at the bottom right is now the palace. Use the new frame at the same size and position. |
| p. 12 · `GDD_P12_Section` | `Game 03   /   9 stages   /   33 waves` |
| p. 13 · `GDD_P13_Boss` | Suggested copy — “Dodge Murder Dozer (3), the Keeper (6), and the Champion (8). In Stage 9, dodge VRAH’s marked landings.” |

**What can stay.** The skill introduction on p. 17 already requires finishing the stage. “Have Mongo bite a boss” works with that introduction. On p. 19 keep Mongo and Clockwork Mongo together. On p. 22 keep the full-body Mongo Approves emblem. The two Court tiles, four emblem tiles and emblem palette still match at their recorded cartridge offsets. The Young Octo-Sharks on p. 23 are still in The Akula. The two costumed spectators are a separate illustration opportunity.

The integrated cartridge reproduced **15 of 16** reference screens exactly, including all three carton images. The 12 booklet placements have one change, 469 pixels in the 40 × 16 landmark at x120–159, y64–79. The remaining reference, `hunt.png`, has no placement in these two registers. Keep the three existing back panels. Refresh the source commit and checksum when adopting the new captures. Use the native PNGs in the local review's `Packaging` folder. The 160 × 144 frame includes the HUD and all four edges. Enlarge by whole numbers with nearest-neighbor sampling. The videos are for motion and audio review.

## Route and illustration changes

| Game | Stage 8 | Stage 9 |
| --- | --- | --- |
| Princess Puddle Jumper | The Akula · 11 seconds per rescue | **River Palace** · 11 seconds per rescue |
| Magic Missile Mayhem | Trophy Hall · Hump Town → Trophy Hall | **The Masquerade** · The Masquerade → Best in Show |
| Royal Court Chaos | **Championship** · five waves and The Champion | **Hunting Grounds** · five waves and VRAH |

**Princess Puddle Jumper.** Replace Royal Regatta in any active itinerary or caption. The palace has broken glass, vines and three rescue gates. A three-toed print decorates the safe bank. The horned, blue [Naiad](../crossing/art/Naiad.aseprite) replaces the single Stage 9 swimmer. Show the wake as part of the hazard. Keep the paired Young Octo-Sharks and the dangerous spray between them on Stage 8. The four starting layouts, three rescues, 11-second deadline and score rules stand. The finish reads “27 GATES LIT” and the trophy remains Puddle Queen.

> Let the horns, fangs and last curl of foam pass. Rest on the leafy bank. For the far right gate, ride the striped pontoon a little longer before you hop to the timber.

**Magic Missile Mayhem.** The mask among the ribbons in Trophy Hall leads to the last map stop. Use The Masquerade for the stop and the former Backstage room. Keep Best in Show for Room 2 and the nine-stage trophy. The two guests above the crown cheer on the last pop. Mongo wears crab claws. Kiwi wears five white bubbles. They are spectators. Keep them out of the target key. The [ballroom](../magic/art/The-Masquerade.aseprite) makes a good opener. A small mask lets Jessie discover the [gallery pair](../magic/art/Best-in-Show-Gallery.aseprite) herself. The clear card uses the map name, then the feat and trophy ribbon. No scoring or control changes.

> Follow the little gold mask out of Trophy Hall. Keep an eye on the boxes after the last pounce.

**Royal Court Chaos.** Keep Stages 1–7, including Murder Dozer at 3 and The Keeper at 6. Move the existing armored Champion and cup to 8. Last Call is now Wave 5 of Championship. Use a leafy arch at 9. Refresh any old Court or Magic map, even when an earlier stop is selected. The far end of each route is always visible.

| Wave | Championship | Hunting Grounds |
| --- | --- | --- |
| 1 | Roll Call · survive 14 s | Jungle Patrol · defeat 24 |
| 2 | The Night Shift · defeat 32 | Hunting Season · survive 13 s |
| 3 | Royal Guard · hunt 4 | Hunter Killer · hunt 3 |
| 4 | Feeding Frenzy · defeat 36 | Ambush · survive 12 s |
| 5 | Last Call · survive 22 s | The Last Hunt · survive 16 s |
| Duel | The Champion · 88 HP | VRAH · 160 HP |

- The Champion leads the second rush and may add a third below half health. The crash opens a triple-damage window. Contact still hurts.
- [Quill](../survival/art/Quill.aseprite) is a three-hit orange dinosaur. Turn when its crest folds. The dagger on Hunter Killer is decoration. Hunt counts gold crowns.
- [VRAH](../survival/art/Scythe.aseprite) is a green mantis. When the corners thicken, move clear. Red hooks mean a second leap. Dodge across the three thorns. The open shell under the star is safe and takes double damage. The hunter's design and these moves are arcade inventions.
- Each final stage restores one missing heart after Waves 2 and 5. Take a fresh Royal Favor after Wave 2. Either duel can yield a heart. The four prizes start at 4,500 / 4,500 / 6,500 / 9,500. Expired stars cost 500 down to 1,000. VRAH waives the first two. Upgrade point thresholds stay at 2,000 / 10,000 / 20,000 / 32,000 / 45,000 / 60,000.
- Bite Club requires a Mongo bite and victory in that attempt. Either late boss counts on a replay, even below the previous best. Dozer Dodger still belongs to Stage 3. Long Live the Queen needs nine distinct Court clears. All 18 trophy IDs and their shelf order stay fixed.

## Collection promises to keep

Three games, nine stages each, **27 stages and 18 trophies**. Puddle has 27 gates, Magic has 18 rooms, Court has 33 ordinary waves plus four bosses. Every attempt starts with three hearts, zero stage points and fresh temporary resources. Pause keeps the attempt. On the last heart, A restarts at 0/3 rescues, Room 1 or Wave 1. Voluntary restarts do the same. Earlier clears, records, equipment, purchases and earned trophies stay saved. Magic restores one heart up to three and carries the score between rooms.

Stage 8 advances with A. Stage 9 returns to Games or opens the collection ending on the first verified 27th clear. Any game can finish the collection. Keep Grand Champion, the dedication and the ending surprise out of exterior copy. Keep artwork references within Books 1–5.
