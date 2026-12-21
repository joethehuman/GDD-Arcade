# Clockwork Triplicate and character refinements

The 005B tests below compare `faa7ff8` with `362081d`. See [007](007-integration.md) for the combined cartridge. The [art direction guide](../arcade/Art%20direction.md), [Court art guide](../survival/Art.md) and [Puddle art guide](../crossing/Art.md) describe the editable sources, tiles and palette assignments.

## What to look for

- **Royal Court Chaos.** LV1 retains one Mongo. At MAX the original and two identical copies take 64 updates per turn. Each can find a different target. One enemy can still take only one two-point bite every 16 ticks before its usual defenses or bonuses. The orbit shifts inward near the rails. A Mongo passing behind Donut waits to bite until it emerges.
- **Mongo Approves.** The first trophy on the Goals shelf uses a 16×16 portrait with a swept crest, an open pink snout and a raised tail. Clear Puddle stage 3 to see it in color. The card doubles the same pixels. Compare the eye and lower jaw with the costumed guest at Best in Show. The companion and the second rescue badge keep their original poses.
- **Princess Puddle Jumper.** Look at the gold band when the third gate closes. The same two purple pixels stay lit while the highlight moves. The sight returns to gold on the next board.
- **Jikininki.** Look for the low hands, lift and two sprint poses in Night Shift or Championship. The suit and cap are navy. The face and long hands stay pale. The Magic and Puddle Jikininki poses remain unchanged.
- **Goblin.** In the Hatchery the ear and nose span the same 22 columns in both directions. Moon Court shows the four-step walk and the small silhouette inside each seal. In Feed Run, look for both narrow poses under a bolt. Green Room shows the crouched arrival and both strides. The Engineer, Dozer crew and Copper Chopper are unchanged.

## Late-stage comparison

The test used the Book 5 controller with four play styles, two fixed seeds per style and stages 7–9. Each row covers 24 attempts from disposable saves. The controller responded to displayed sprites and tiles. The paths diverge as soon as a bite changes a target. Human play on the handheld remains untested.

| Loadout | Pen Break | Championship | Hunting Grounds | Total | Bites per 1,000 active updates |
| --- | ---: | ---: | ---: | ---: | ---: |
| Main Mongo MAX | 4/8 | 1/8 | 6/8 | 11/24 | 18.95 |
| Triplicate | 6/8 | 4/8 | 6/8 | 16/24 | 24.93 |
| Fast Cast MAX on both builds | 6/8 | 6/8 | 6/8 | 18/24 | — |

The third raptor contributed 916 of 2,816 bites. The other two contributed 983 and 917. All 24 Fast Cast input sequences and final saves matched main. Triplicate closed most of the gap while Fast Cast kept an advantage in Championship. Keep the cooldown and reach as they are for handheld review.

MAX gives one of the four decorative spark slots to the third Mongo. Across 112,953 active updates, peak OAM use reached 40 objects and ten on one scanline. All expected companions and missiles appeared in the display list. Nova and at least one missile shared 3,751 updates, including six with all three missiles. The latest sampled logic finish was LCD line 94, down from 114 on main. The collection still uses 512 KiB of ROM and 8 KiB of save RAM.

The foreground pass keeps Mongo visible as it crosses a boss unless another enemy, shot or warning needs that space. Every sampled bite had visible pink pixels. At one VRAH contact only two pink pixels showed for a frame. Check those crossings, the corners and the short tiara glint on hardware.

## Verification and integration

Run `make check-court check-colors` after building the collection and direct games. Use the project Python for `survival/check.py`, `survival/oam_check.py` and `survival/dock_check.py`. The three Mongo replays in `arcade/court-inputs.json` and the MAX portion of `survival/clear.json` follow the new encounters. The Stage 3 replay still earns 10,530. The two late replays earn Bite Club below the existing bests.

**Integrated interface.** [Upgrades](../arcade/Menu-review.md#upgrades) previews three matching Mongos at LV1 and shows three at MAX. Controls shows the active rank. The direct editor describes the same effect. The [new prices and older-save rules](Court-economy.md) use the existing Mongo rank.

Use [Mongo Approves](../arcade/trophies.py) for the primary Mongo glossary portrait. Use the original 8×8 companion for a gameplay icon and show that same companion three times for the spell. Keep Carl’s shorts and the second rescue badge. Replace both third-rescue tiara frames and the four Court runner poses. Use **Goblin** for the shared character, with the new Puddle, Magic and Court artwork. Keep the Engineer separate. The separate review folder includes transparent, cartridge-derived PNGs and the packaging handoff.
