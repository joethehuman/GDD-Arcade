# Survival · Art direction and sprite inventory

## Reading the playfield

The decision is always in front of Donut or behind the pack. Keep both visible. Use dark, quiet floor planes and an intentional rim. No interior illustration should look like a barrier. The key light comes from the upper left. Two or three connected pixels carry a light plane. Dark recesses describe an edge or a joint. Reserve cyan for crystals, pink for Mongo, warm yellow for Surge and gold-on-dark for a confirmed choice. Cues change shape, timing or posture so they survive grayscale and play without sound.

Every frame uses 8 × 8 objects. Most are in VRAM bank 1. The second warning, blue Dash Blast and new hunting sprites are in bank 0. Small actors fit a single object. Most larger silhouettes cost four. The hunter uses nine. The top and bottom eight pixels are background HUD cells. Keep Donut’s center fixed through gait changes. Check the first and last pose together as well as the frame before a collision. An 8 × 8 pose has three visible colors with transparent index 0. Read opaque background ink 3 as crystals on all floor ramps. Flats use ink 0, low-contrast floor cuts 1, rim detail or active door light 2. Animate a broad opening or a narrowing slit to mark an entrance. No unmarked contact or flash-only telegraph.

## Source audit

The prototype references below explain the inherited reductions. [Arcade art direction](../arcade/Art%20direction.md) and the [native master index](../arcade/Masters.md) describe what ships in this checkout. The historical adventure is separate. For the revision, compare the packed poses and actual 160 × 144 pictures across all nine stages.

| Master in [art](../art) | Native extent | Decision |
| --- | --- | --- |
| Dungeon-Tiles | 128 × 96 | Retain the reviewed Donut at tiles 80–103, Mongo at 142–143, hearts at 26–27, alphabet at 31–56 and numbers at 57–66. Replace the round green ghost with a goblin silhouette. |
| Broadcast-Mongo | 30 × 22 | Pointed bill, swept crest and angular tail distinguish the orbiting companion. Keep pink exclusive to the companion during play. |
| Menagerie-Pests | 32 × 8 | Tiny pincer legs, raised tips and a two-pixel light plane are readable at one object. Use a short stride and long ear on the goblin. |
| Hatchery-Fittings, Menagerie-Feed-Room | 56 × 8, 48 × 48 | Reuse the idea of mounted fittings and a flared trough lip along feeding rails. Keep the middle dark. |
| Keepers-Freight-Landing | 80 × 40 | Ribbed shutters, diagonal paint and brass rail are the visual basis for the Loading Dock. Draw two wall apertures instead of a physical fence. |
| Keepers-Guard-Post, Keepers-Pet-Pens | 48 × 56, 48 × 32 | Translate the helmet, shield brace, cage bars and broken gate into guard and pen cues. |
| Murder-Dozer | 32 × 16 | Broad wheels and striped front. The prototype's top-down object comes from Dungeon-Tiles 21–24. Use both as reference for a turning tread and reinforced rematch. |
| Jikininki | 16 × 16 | Preserve the luminous mask and rounded shoulders. Redraw at 8 × 8 with low hands and a visible crouch before a sprint. |
| Rail-Fittings, Station-83-Map, Over-City-Sling | 88 × 16, 144 × 40, 16 × 8 | Compare the two-state signal and the drawn/released arc for timing legibility. Keep literal trains and sling props out of this arena. |

## Book connections

- The [Goblin Murder Dozer and pot-helmeted driver](https://cdn.penguin.co.uk/dam-assets/books/9780241816264/9780241816264-sample.pdf#page=31) suggest the first boss. The wall impact is part of the inspiration. The crowned, reinforced Championship rebuild is an arcade rematch.
- The Keeper is our billing for a [Village Guard](https://www.dccfansite.com/entry/village-guard/) in the [Over City](https://dcc.nospoilers.wiki/book-2). His big plate silhouette fits the role. The lunge, rear star and damage rules are staged here.
- The [Tuskling](https://www.dccdatabase.com/wiki/tuskling/) brings a bright snout and two tusks. The [Brindle Grub](https://crawler4122.com/book-1/the-brindle-grubs/) has a winged stage. The cap and long arms on the [Jikininki](https://cdn.penguin.co.uk/dam-assets/books/9780241816240/9780241816240-sample.pdf#page=23) tie him to the Iron Tangle. All four small roles borrow from the [Magic cast](../magic/Art.md). Their movement is specific to this arena.
- Mongo MAX shows the full effect of Donut casting [Clockwork Triplicate on Mongo](https://cdn.penguin.co.uk/dam-assets/books/9780241829912/9780241829912-sample.pdf#page=20). The original and two identical copies follow one circular path. Donut’s ordinary shots evoke her Magic Missile. The recharge diamonds, Dash, Nova, Surge and changing damage windows are arcade rules.
- [Book 5](Book5.md#book-5-references) supplies the Hunting Grounds, the name VRAH, dinosaurs and the hunt. The Quill, the eight poses of the masked green hunter, the marked leap, the thorn volley and the overgrown ring are original to Court.
- Curtain, feeding rails, hatches and championship fittings dress the televised encounters. Treat venue names, marks and stage dressing as our show production. The little shields, hearts, crosses and digits explain play. They need no fictional item names.

## Runtime inventory and budget

| Asset | Footprint / active hardware objects | Motion or state | Gameplay priority |
| --- | --- | --- | --- |
| Princess Donut | 16 × 16 / 4 | Three four-step gaits, reflected profile, three extended dash poses. Ramp changes for dash, hit, grace and Surge. Keep the original six frames intact. | First |
| Goblin Scavenger | 8 × 8 / 1 | Knotted green sack, outstretched ear and a long nose. Alternating planted foot. | Threat |
| Brindled Vespa | 8 × 8 / 1 | Bright paired wings above a striped, tapered abdomen. Cool periwinkle, separated from cyan diamonds by both hue and outline. | Threat |
| Tuskling Knight | 8 × 8 / 1 | Square red face, ear tips, pale tusks and two widely planted legs. | Threat |
| Jikininki | 8 × 8 / 1 | A dark conductor’s cap and suit frame the pale face and long hands. The cool edge of the brim remains visible on a dark floor. Both knuckles touch down before the two-stride sprint. | Threat |
| Quill | 8 × 8 / 1 | Rust crest, white muzzle, swept tail, two running steps. Fold flat, then extend forward. | Threat |
| VRAH | 24 × 24 / 9 | Triangular head, lit eye slits, scythe arms and plated abdomen. A pair of high hooks becomes a low, wide cut. Red outer hooks on the first windup signal a second leap. | Boss |
| Landing mark / thorn fan | 8 × 8 / 4 or 3 | Four corner brackets thicken when fixed. Three amber blades become separate red projectiles. | Threat |
| Murder Dozer, rematch | 16 × 16 / 4 shared | Green driver, steam stack and red wheel. The rematch has a bright crown, steel tracks and spiked grille. Both brace before a charge and crack open on impact. | Boss |
| Keeper | 16 × 16 / 4 shared | Wide shield and its exposed rear panel. Locked lunge pose gives way to the vulnerable recovery. | Boss |
| Aim | 8 × 8 / 1 | Exclamation or numbered shield at the boss. OBJ 23 marks recovery in gold. Keep the flight path clear of overlays. | Immediately after threats |
| Mongo | 8 × 8 / 1 or 3 | Pink beak facing travel. All three share the original crest, palette and two poses. | Companion |
| Bolts | 8 × 8 / 1 per bolt, max 3 | Horizontal, vertical or diagonal dart. Violet in regular play, gold during Surge. | Friendly |
| Nova / Dash Blast | 8 × 8 / 8 plus optional inlay | Violet arcs for Nova, shorter angular blue cuts for Dash Blast. Delay the optional inner ring until the crown has cleared. | Friendly |
| Impact / dash streak | 8 × 8 / up to 4 | Four impact phases. Streaks point along the dash. Three slots at Mongo MAX, four otherwise. | Optional |
| Crystal | One background tile / 0 | Cut cyan diamond, fuller on stacking. Restore the original surface on pickup. A single optional glint follows the last cell and two celebrate Surge. | Reward |
| Doors and warnings | Background / 0 | Paired rim apertures and floor arrows for runners and flanks. | Timing |
| Buttons, hearts, scores and gauges | Background / 0 | Solid button and DASH or NOVA for ready, outlines and growing bars for recharge. Seven score digits, six fixed crystal slots, nonblinking HP. Full-size project type on cards. | Read at a glance |

There are 40 objects total and ten per scanline. Keep floor actors at five per scanline so Donut, the boss and a warning badge fit on the same row. Optional spark suppression is preferable to losing a projectile. Clock and collision checks take priority over ornamental animation. At Mongo MAX, four Donut cells, four boss cells, 14 enemies, one warning, three missiles, three Mongos, eight Nova arcs and three sparks use all 40 slots. The hunter replaces the pack. Reserve the primary objects and their rows before adding the inner ring. Recheck warning shapes on the actual 160 × 144 image and at 4× with nearest-neighbor inspection.

## Editable sheets and packing

These layered masters use a single cel for comparison across poses. World animation selects individual squares at runtime. Edit the native sheet, preserve the ink values and rebuild with the Aseprite CLI. [assets.py](assets.py) checks extents, converts four ink values to 2bpp and verifies that Donut and Mongo remain byte-identical to the approved master.

| Master | Layers | Layout in reading order |
| --- | --- | --- |
| [Arena-Cast](art/Arena-Cast.aseprite) · 32 × 32 | Named shadows, bodies and lights | Four 8-pixel cells across. Two goblin strides, wings up/down, two Knight strides, Jikininki crouch, lift and two sprint poses. Two passing steps, three arrivals, second-lock shield. |
| [Pit-Champions](art/Pit-Champions.aseprite) · 64 × 80 | Shadow, body and light for each view | Five rows of four 16-pixel poses. Dozer, reinforced Dozer, Keeper profile, shield facing down and back facing up. Two approach cels, locked stance and damaged pose. Mirror profiles in hardware. |
| [Court-FX](art/Court-FX.aseprite) · 64 × 32 | Named shadows, bodies and lights | Eight cells across. Three bolts, single and stacked crystals, glints. Both rings and the first warnings. Star, unused sight, debris. Two reference cells matching the original Mongo, streaks, return and plate. |
| [Scythe](art/Scythe.aseprite) · 96 × 48 | Named shadows, bodies and lights | Four 24-pixel poses across. Stalk pair, brace, spring, cut, open shell, fan and throw. |
| [Quill](art/Quill.aseprite) · 32 × 16 | Named shadows, bodies and lights | Four 8-pixel cells across. Run pair, fold, bound, sight, cut, thorn and blade. |
| [Hunting-Grounds](art/Hunting-Grounds.aseprite) · 64 × 32 | Layered ramps | Eight 16-pixel cells for foliage, broken stone, hunt signs and floor cuts. |
| [Venue-Fixtures](art/Venue-Fixtures.aseprite) · 96 × 64 | Ground, Dark planes, Upper edge | Six 16-pixel cells across. Each venue below gets three adjacent cells. |
| [Loading-Dock](art/Loading-Dock.aseprite) · 48 × 32 | Cast iron and beam, Shutter teeth, Caution lights, Cargo vents | Closed, warning and open door poses above the fixed deck fittings, vent pair and vent warning. Reflect into the opposite wall. |

| Fixture IDs | Venue | Distinguishing features |
| --- | --- | --- |
| 0–2 | Green Room | Tied curtain, pendant light, lower cord |
| 3–5 | Feeding Time | Corner brace, food trough, hanging hook |
| 6–8 | Murder Dozer | Idler hub, striped plate, cut tread marks |
| 9–11 | Night Shift | Service lamp, grate, crescent bay |
| 12–14 | The Keeper | Crenel, split shield, fluted pillar |
| 15–17 | Pen Break | Broken bars, bent latch, claw marks |
| 18–20 | Championship · Last Call fittings | Lamps, star marquee, speaker |
| 21–23 | Championship | Cup, checked pennant, laurel |

Championship uses both sets of arena fittings. The [inlay source](inlays.py) keeps the marquee and moves the crown to Stage 8. Stage 9 uses a dim mask. Its gated art swap replaces unsigned bank 0 patterns 128–239 with eight poses at 128 + 9 × pose, Quill at 200–203, landing corners at 204–205, thorn and blade at 206–207 and the eight scenery blocks at 208–239. Slot 207 doubles as the red dagger beside HUNTER KILLER. Restore the ordinary sheet before returning to earlier arenas.

In Stages 1–8, BG cells 128–137 change together on the Dock. Changing the six shutters and two vents costs one 160-byte transfer. Cells 138–143 hold fixed deck art. Cells 144–239 hold the 24 fixtures. 240–241 are unused. 242–245 alternate lit and dim lane arrows. 246 is the 2× marker and 247 gives 3× for the Championship star. 248–252 contain the new edge treatments. The red skull at 37 gives way to a shield at 34 for the Keeper’s guarded front and the Champion’s closed visor. The original font, scores, pickup, control icons, bars and card symbols fit below 128. The floor silhouettes have low contrast and no collision.

The bottom row uses five mint cells for A, five lilac cells for B, two cream cells for a chain and two gold cells for the multiplier. The six cyan crystals always occupy columns 14–19, counting from zero. Empty sockets use the dim outline at 102. A collected crystal uses 111 with a one-pixel gutter on both sides, so all five remain countable. The floor uses 20 and 21. A linked pair at 38 marks a chain count for 36 ticks. Double-digit chains use the first gold cell for their last digit and the compact 2× at 246 while Surge is active. After the boss bell, use chevrons for haste in place of double points. The ready labels stay lit between casts, including through a Surge. A barred dash replaces its button momentarily with 35. The Keeper’s arrow occupies the skull cell until a rear hit would count double. The row uses the existing 20-cell transfer.

The cast uses OBJ cells 18/11, 19/12/76, 14/15/77 and 22/25/26/27 for G, B, H and J. Boss rows begin at 28, 44, 60, 104 and 120. The approved Donut occupies 80–103 and Mongo 142–143. The new footwork and dashes occupy 216–251. Goblin, Vespa and Knight entrances use 252–254 for five ticks in their normal object slots. Tile 255 is a rising crystal glint. The poses, cuts, fragments and signals are editable in the sheets and [assets.py](assets.py).

Unsigned tiles 36 and 91–93 in bank 0 carry the Champion’s second warning and the three Dash Blast cuts. Bank 0 cells 63–64 are blank. All three Mongos use bank 1 tiles 142–143 and OBJ3. The compiler compares the two Court-FX reference cells with the shared atlas. Always check the bank bit when counting companions or hits.

The 64-step path uses phases 0, 21 and 43. Near a wall the MAX center stays within x 24–136 and y 32–111. A Mongo passing behind Donut waits before biting. If a boss would cover a Mongo, draw the raptor just behind Donut after reserving all higher-priority rows. Keep the normal order anywhere the raptor overlaps a warning, enemy or missile.

The runner now selects OBJ7 for all four poses. The winged Vespa already uses this navy ramp. Keep the warm hit flash on OBJ5, and leave the bolt and Nova ramp on OBJ6.

[Inlays](inlays.py) builds nine 32×32 floor seals from half-width rows reflected in hardware. They occupy 144–215 in bank 1. A crystal replaces just the tile number beneath a warning. Keep cells 20 and 21 identical in both banks so a pickup stays visible on either half of a seal. The faint floor cuts never take the cyan ink. Nova, Surge and the recovery window change two rim colors. During a knockout the hull breaks into a wheel, a tooth and smaller fragments inside the existing 28 ticks.

## Composite review

See the [Clockwork Triplicate comparison](../docs/005B-characters.md) for late-stage runs and the peak sprite budget.

Inspect at native size and enlarged with nearest-neighbor scaling. Distinct eyes, body mass and gait matter where a silhouette meets a crystal. Injuries use a brief warm flash so a struck enemy never flashes pickup cyan. The Jikininki crouch changes shape before the sprint. The shield retains its facing through the whole recovery. Place the badge above or below the boss. OBJ 16 shows an exclamation. On the Champion, bank 1 OBJ 17, bank 0 OBJ 36 and bank 1 OBJ 8 show one, two and three stripes. The third badge is defined in [assets.py](assets.py). The hull holds its bright color at commitment. Keep the vehicle fights free of floor marks. In Hunting Grounds the four corners stay visible through the leap. The player can walk through the middle of the mark until the cut. Keep the alarm and recovery star clear of Donut by shifting the small badge to the side.

Check the collection at the marked runner, Keeper recovery, crystal lanes and all three Championship rushes. [oam_check.py](oam_check.py) checks the corresponding transfers in the direct game. [corner_check.py](corner_check.py) also captures the beginning, middle and end of a second warning near each wall. Two unsigned BG slots remain in bank 0. All 256 unsigned slots in bank 1 are occupied. The upper 128 patterns are loaded by General DMA with the LCD off. Preserve the $9000 boundary for the interface. The smallest foes still read first by silhouette and color. A later character pass should test the goblin's sack and the heavy's helmet on the handheld.
