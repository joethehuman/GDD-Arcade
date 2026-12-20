# River Palace · Princess Puddle Jumper

The original Puddle review compares `e472622` with `a27eae3`. Its integration notes and measurements below refer to that comparison. See the [combined review](../docs/Book5-review.md) and [packaging handoff](../docs/Book5-packaging.md) for the current cartridge.

## Packaging handoff

Keep **07 Gnome Fortress** and **08 The Akula**. Use **09 River Palace** on the stage list, map key, captions and any references to the last board. The map is the stage introduction. Pause and defeat show **RIVER PALACE**. The finish still reads **27 GATES LIT** and the trophy is still **Puddle Queen** for clearing all nine boards.

Suggested booklet copy

> Watch the skiff between the fish and the Naiad. Let the horns, fangs and last curl of foam go by. Catch your breath on the leafy bank. For the far right arch, stay on the pontoon a little longer before you hop to the timber.

Illustrate the [Naiad](art/Naiad.aseprite) beside the [Young Octo-Sharks](art/OctoShark.aseprite) from The Akula. Show the whole wake and both horns. A useful second pairing is a striped [pontoon](art/Pontoon.aseprite) beside the [timber](art/Plank.aseprite). Point to the straight mint lip. Two of the three pontoons here are temporary. B retreats to the bank while the deck is still up. A little inset of the [chipped window or three-toed print](art/RiverPalace.aseprite) can reward a second look. Neither is a pickup.

For print, capture the approved **integrated** ROM again. Keep lossless 160 × 144 PNGs with the HUD and all edges intact. Use nearest-neighbor scaling by a whole number for enlargements. Keep the map on Stage 9 with the palace visible. For the full board, show all three gold arrows open, a complete swimmer, both kinds of deck and Donut on the dock or bank. For a second gameplay image, catch the two rescue emblems and final open arch. Use the clear card only if the layout calls for the ending. The study sheet and enlarged movie are review material.

## Reading the references

The following are chapter guides to *The Butcher’s Masquerade*. The drawings and crossing are original arcade staging.

- **Naiad.** The river encounter supplies the blue cast, horns and fangs. Our swimmer stays above water and telegraphs the whole dangerous span. The webbed fins, bright eyes, stroke and wake are ours. [Chapter 10](https://crawler4122.com/book-5/ch-1-10-okay-do-you-understand-don-t-touch-it-until-it-s-t/)
- **Fort Freedom.** The Naiad palace stands partly submerged, with damaged stained glass and a battered flag. The map shows its towers rising from the river. The name River Palace, round window, vine-covered piers and three gold doors compress the approach into a single screen. [Chapter 25](https://crawler4122.com/book-5/ch-2-25-clint-found-us-as-i-fished-samantha-out-of-the-mud/)
- **The shore.** Green stone and a single print in the bank recall the algae and the enormous three-toed track reported across the river. We moved the mark onto the safe bank. [Chapter 28](https://crawler4122.com/book-5/ch-2-28-new-achievement-premature-questjaculation/)
- **Rides.** The approach and fighting in the water offered no clear vessel to match either existing ride. Keep the pontoons and timber as arcade footholds. The fish and skiff carry the previous board’s maritime setting into the jungle. [Chapters 25](https://spoilerfreecarl.com/book-5/chapter-25/) [and 26](https://spoilerfreecarl.com/book-5/chapter-26/)

## Art and play

The coiled study left a misleading gap and the long profile looked too much like the shark. The selected face keeps two ivory horns and separated fangs readable in all four poses. The fins, arm and foam move within one connected 22-pixel silhouette. The single shark used the same four cels as the pair on Stage 8. The pair faces left and adds spray between the two animals. All earlier masters remain editable.

No rules or difficulty changes. Lane 3 uses the old 24 × 16 cell, 88-pixel repeat, starting phase 56, one pixel right per tick and the same contact table. Enemy backgrounds stay still. The ripples move with the two ride lanes. The [six lanes, four arrangements, clock and retreats](Boards.md#9--river-palace) are unchanged. Each ordinary miss returns to the dock with 11 seconds. A last-heart retry or confirmed restart begins at 0/3 with three hearts and zero points. Permanent progress, skills already earned and best scores survive.

## Integration

- In [arcade/routes.py](../arcade/routes.py), keep the third game’s Stage 9 title and final landmark at x120–159, y64–79. Preserve the other two games’ changes to their own names and maps. The Puddle page symbol is now `Puddle` in the generator, [page loader](../arcade/pages.asm) and [resource report](../arcade/resources.py). Keep these three in sync. Page order, controls and save IDs stay fixed.
- Regenerate [arcade/Masters.md](../arcade/Masters.md) from the combined Aseprite sources. Keep both new files and the archived finish. The new wall has three color ramps. It shares glass with the claimed gates and wood with the timber. The final board has **one free pattern in each VRAM bank**.
- Combine the **Puddle column** of the ninth row and the Puddle tip in [Gameplay](../docs/Gameplay.md), the Book 5 scope and Puddle entries in [Sprite glossary](../docs/Sprite-glossary.md), and the Puddle name in the final handheld checklist in [Three hearts](../docs/Three-hearts.md). All other edits are inside `crossing/`. Historical playtest reports retain the names of their builds.
- Build the combined cartridge and direct games. Run `make arcade-inventory arcade-report check-colors`, `python crossing/check_palace.py` and `python crossing/visibility.py build/arcade/arcade.gbc path/to/a27eae3.gbc --dock`. Use disposable saves. Compare the selected and locked landmarks, pause, death and completion on the combined cartridge. Physical play and audio still need Joe’s review.

## Emulator checks on this branch

All four starts cleared in all six gate orders. Checks covered both edges of the swimmer, jump forward and B retreat, a sideways hop, sinking, riding offscreen, pause, a dependable deck, three choices of final gate at defeat, deliberate restart and an A retry after two rescues. The slowest modeled route used 550 of 660 ticks. The first eight board banks matched main byte for byte.

Replaying the same inputs on main and this build through all 27 rescues produced the same nine save images. The recorded finale paid 350, 340 and 460 for a clean 1,150. On a separate main save, 1,160 replaced 1,150 and a later 1,050 left the higher score intact after reboot. Prior partial records, Puddle Queen, Grand Champion and the ending were checked separately.
