# Magic Missile Mayhem · A night at the masquerade

| Map | Room 1 | Room 2 | Look for |
| --- | --- | --- | --- |
| 8 · Trophy Hall | Hump Town | Trophy Hall | A mask among the prizes |
| 9 · The Masquerade | The Masquerade | Best in Show | The guests in the two high boxes |

**Best in Show** remains the sixth trophy, earned by clearing all nine Magic stages. The final scorecard prints the map name above the feat and gives the trophy its own ribbon. The other games, Grand Champion and the credits keep their existing screens.

## What Jessie might recognize

Stage 8 opens under the familiar crescent above the domes of Hump Town, a Book 4 location. The next room belongs to Donut’s show-cat past. Her big cup stays where it was. Four ribbon tails and a tiny gold mask set up the next stop. The mask appears again on the illustrated route and above the high Vespa. [Penguin · Book 4 opening](https://cdn.penguin.co.uk/dam-assets/books/9780241829912/9780241829912-sample.pdf#page=19) · [Penguin · Book 1 opening](https://cdn.penguin.co.uk/dam-assets/books/9780241816264/9780241816264-sample.pdf#page=14)

Book 5 ends the sixth floor’s Hunting Grounds with a dangerous party. The festivities include dancing, a costume contest, a pet beauty contest and a talent show. The ballroom and its stage suggested two different rooms. The first is a dance floor seen through the curtains. The second puts Donut directly under the lights. [Matt Dinniman · The Butcher’s Masquerade](https://mattdinniman.com/books/the-butchers-masquerade/) · [DCC Fan Site · The party, chapter 8](https://www.dccfansite.com/entry/butchers-masquerade/) · [Royal Archives · Book 5, chapters 56, 63 and 67](https://dcc.nospoilers.wiki/book-5)

The small pink crest and red claws recall Mongo’s crab costume. Across the stage, five white beads suggest Kiwi’s oversized bubbles. The costumes come from the performance. Seating the two in private boxes and turning the bubbles into a necklace are choices for this game. The arcade awards its own trophy. [Royal Archives · Book 5, chapter 72](https://dcc.nospoilers.wiki/book-5)

## Composition at 160 × 144

- **Trophy Hall.** Keep the wine-colored gallery, cup, original trim and broad alternating climb. The little mask replaces the fan. The new ribbon tails stop short of the next shelf.
- **The Masquerade.** A single central chandelier against tall blue windows crowded the high Vespa. Paired chandeliers leave its arc open. The quieter first curtain study gained a violet window, masked silhouettes and reflected light across the parquet. The split at the bottom remains the quickest way back to the center.
- **Best in Show.** A shared low box looked like another landing. Moving the same pair straight up put them in the top knight’s silhouette. Separate high boxes give them a place to watch each other across the crown. Gold rims mark the real floors. The rosette and short cup plinths stay darker. The right spectator sits six pixels farther out than in the first moving trial to keep the beak clear of the common right-side bolt.
- **Cast.** The goblet and brace already suit a party and still tell the player when a knight will rush. A hunting dinosaur on a fighting deck would give the same silhouette two meanings. Keep the familiar threats and the full routes through the center and both flanks. The spectator study used the project’s [Mongo tiles](../art/Dungeon-Tiles.aseprite) and the larger [trophy profile](../arcade/trophies.py). The blue companion, crest and costume details were drawn for these boxes.

## The gallery reaction

The editable [gallery](art/Best-in-Show-Gallery.aseprite) has two 160 × 128 frames. The first is at rest. The second has both guests cheering. The [packer](art.py) checks both frames against one ramp per cell. It permits changes only in the top three 8-pixel rows of the two four-cell boxes. It bakes each existing flip into the second pose and emits four tables of 12 background indices.

The [lighting pass](lighting.asm) writes one box per cue during the normal clear. The left rises at countdown 33 and the right at 27. They settle at 17 and 11. That gives each guest 16 frames, with ten together. A pending storm restoration takes the earlier blank. No extra object, timer, palette upload or end screen is needed. The existing waltz and clear fanfare supply the music.

## Integration

The notes and sizes below describe the Magic branch at `a42dbfa` relative to `a27eae3`. See the [integrated figures](../arcade/README.md#cartridge-and-banks) and [print handoff](../docs/Book5-packaging.md).

| Shared surface | Keep when combining the three branches |
| --- | --- |
| [routes.py](../arcade/routes.py) | Magic’s last entry in `NAMES[0]`, the half-mask grid and the last band of `spires`. Leave all nine stop coordinates intact. |
| [scorecards.asm](../arcade/scorecards.asm) | In `MagicClear.last`, call the existing `ResultName` and leave its row free of the old greeting. Keep the normal feat and trophy path. |
| [check_menus.py](../arcade/check_menus.py) | Assert the name in row 10 of Magic’s last result. Retain the room-name exception on the loss card. |
| [Masters.md](../arcade/Masters.md) | Regenerate the index after combining artwork with `python arcade/inventory.py "$ASEPRITE" --write-update`. Magic has 24 masters, including the three previous paintings. |
| [Gameplay](../docs/Gameplay.md), [glossary](../docs/Sprite-glossary.md), [roadmap](../docs/Roadmap.md), [stage pairs](../docs/Nine-stages.md) and [heart rules](../docs/Three-hearts.md) | Merge just the Magic cells, name references, gallery entry and M16–M18 sources. Preserve the other threads’ Stage 9 columns. |
| [Project guide](../README.md), [art guide](../arcade/Art%20direction.md) and [bank notes](../arcade/README.md) | The index owns the combined master count. Refresh linked totals from the combined `arcade-report`. Keep the Magic check and 228 / 256 tile use. |

The Magic-only build adds 2,005 linked bytes relative to main. Bank 1 has 3,663 bytes available and room bank 11 has 9,280. The launcher's fixed bank has 2,026 bytes after the vector reserve. Save fields, stage numbers, trophy IDs and score arithmetic are unchanged. See [verification](Verification.md#book-5-finale) for commands and limits.

For the private manual, prefer the map and a full ballroom frame. A line such as “Keep an eye on the boxes after the last pounce” preserves the discovery. The [gallery pair](../docs/Sprite-glossary.md#the-gallery-pair) is an optional glossary entry. Use screenshots from the combined build when finalizing print material.
