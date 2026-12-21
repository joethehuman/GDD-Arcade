# Art direction and source inventory

A school of very small actors has to read in motion. The 160×144 screen is the design size. Work at one source pixel per hardware pixel. First look at a silent running scene for a second. The crown, immediate threat and next safe place should be obvious. Then freeze and zoom to inspect ears, paw positions, interrupted outlines, missing pixels and stray marks. Return to the native view to decide whether a detail survives.

## What stays

Use [the master index](Masters.md) for the editable files in this checkout. The [sprite glossary](../docs/Sprite-glossary.md) gives the booklet names and source connections. Preserve the approved shared [tile atlas](../art/Dungeon-Tiles.aseprite), personal [dedication](../art/Dedication.aseprite), [title](../art/Title.aseprite), [portrait](Princess-Donut.aseprite) and [badges](Channel-Badges.aseprite).

Some names below describe older adventure reference art. The playable subjects and their current masters are in [Magic](../magic/Art.md), [Court](../survival/Art.md) and [Crossing](../crossing/Art.md).

| Master | Read at display size | Decision |
| --- | --- | --- |
| Dedication, Title | The spare gold crown reads above the name. The asymmetric blaze, tiara and half-lidded eyes already give the large portrait a personality. | Reuse the approved gift inscription and title on cold boot. Skip on a fresh action and avoid showing these again between runs. |
| Dungeon-Tiles, 80–103 | 16×16 crowned Donut, profile, back and front. Each has two strides. Chocolate contour, copper coat, cream chest, gold crown. | The same source and anchors are authoritative for all games. Preserve timing cues such as invulnerability tint. Keep any new concept separate for later paired review. |
| Dungeon-Tiles, 142–143 and Broadcast-Mongo | Two 8×8 poses with a snout and a crest. The larger cel clarifies talons, tail and weight. | Reserve rose for Mongo and cooperative moments. Use action-sized cels beside Donut. The larger profile is a reference for new illustrations. |
| [Mongo Approves](trophies.py) | A 16×16 profile with a swept crest, a glint in the eye, open pink jaws, tucked forearms and bent legs. The tail turns up behind him. | Use this master for the booklet portrait. Keep the shelf and 2× card identical. The peach ink lights the crest, eye, throat and toes. The diadem, heart and fang share its ramp. |
| Dungeon-Tiles, 31–66 and interface.py | Single tile letters and numbers and a separate narrow caption face. | Full-size names and values with a shared button convention. Keep small type off fast-moving targets. |
| Hatchery-Fittings, Menagerie-Pests, Keepers-Freight-Landing, Menagerie-Feed-Room | Troughs, compact creatures, door frames and suspended cargo. | Borrow shapes for the new silhouettes. Keep the Goblin’s ear, long nose and running feet clear at every size. Ground moving limbs on one baseline. |
| Murder-Dozer, Dozer-Wheel | Rider above machinery, large scooped prow, large toothed hub. | Keep an asymmetric plow, dark wheel cutouts and a warm belly. A boss has a readable windup and damaged state. |
| Jikininki, Over-City-Sling | Pale hunched shoulders and face. The sling is a narrow curved silhouette against a dark backing. | A dipped head, bent knee and release identify the dropper or runner. Keep the face attached to the shoulders. Separate the scalloped Over City canopy from the rounded wagon roof. |
| Rail-Fittings, Station-83-Map, Red-Line-Service | Paired windows, rivets, a numbered platform and a warning lamp. | Use a continuous body that stays dangerous to its tail. A lit signal precedes the nose. Restrict rail vehicles to the two Tangle boards. |
| Air and Sea scenery, Stronghold-Fittings, Akula-Controls | Suspended chains and rings, pressure hatch and waterline. | Let skyline, bank surface and water texture identify the place. Keep long straight edges for supporting surfaces. |
| Best-in-Show and Broadcast-Donut | Cup and stars, lit forepaws and a curved tail. | Reserve trophy accents for a clear. Large expressions belong on quiet cards. |

## Collection display colors

Follow the [interface guide](Interface.md) for menu and HUD roles, layout anchors, type and controls.

The [common ramp](../art/royal_inks.py) maps the approved indexed cels to plum, copper, cream and gold. The crown keeps its gold in every Court state. [Court effects](../survival/assets.py) use the glint palette for Surge bolts and reserve lilac for Nova. [Magic](../magic/art.py) keeps the alert colors distinct from the lower-intensity blue seals. The original atlas, frame anchors and timing stay fixed. Compare a warm room, a crowded dash and a moving ride at native size.

Use the [same filled A and B buttons](../art/interface.py) for available actions on the cards and during play. Keep ordinary letters for control references inside sentences. The [ghost portrait](ghost.py), title and lettering share the four [shared interface palettes](../art/interface.py) in all three games. Keep the same pink-red for **YOU DIED** and the same icy blue for the fur. Restore the room or board colors on retry.

The [seven-by-twelve score numerals](scorecards.py) occupy two rows of the signed result sheet. Preserve the width of seven digits and the space for a plus sign. On the picker, tint the field behind the active game without remapping the plum gaps or ice clears.

## Paint and movement

The [arcade title portrait](Princess-Donut.aseprite) is a 48×56 overlay at (56, 64). The original [title plate](../art/Title.aseprite) supplies the lettering, arch and ornaments. Its older portrait and crown layers stay in the source and are hidden during export. Edit the coat, tiara, eyes, muzzle and whiskers separately. Keep the tiara within the top two center tiles so the light can sweep across the gold without touching the ears.

[The selector badges](Channel-Badges.aseprite) use a 48×16 source at native size. Left to right, a captive with a glint, cut crystal in a burst and a lit arch with an up arrow. Each has two transparent layers above an opaque black backing. Edit with four gray levels, 0, 85, 170, 255. The selector assigns violet and mint, berry, or warm gold at runtime. The small verb and record legends use the adventure’s narrow face. The gold pointer spans two cells so it lines up with each badge.

The outer frame uses near-black aubergine, cream type and gold feedback. A single strong light falls from the upper left. Paint a dark lower edge, connected mid-tone masses and a short highlight. Use asymmetry in a cheek, a tool, a gait or a folded wing to show direction. Do not add light flecks just to fill a tile. A character needs a designed key pose and planted foot, wing or leading edge through contact. Animate the silhouette before the face. Use Aseprite layers or individually authored pixel grids with named poses. Programmatic shifting, mirroring and 2bpp packing may place art, never substitute a primitive for a creature.

| Game | Positive read | Danger | Environment |
| --- | --- | --- | --- |
| Magic | Ice-blue seal with visible occupant, link glint, clear upper lips on shelves, bright rebound. | Purple warning on imminent escape, raised glass before a rush, pale crouch above a drop. | Violet masonry, pen fittings, awnings, station steel, baked sand, theatrical gold. One defining architectural feature per room. |
| Survival | Cyan crystals and a distinct six-step charge, pink assist, gold Surge. Leave the center open for the next choice. | Green Goblin with a swept ear, striped Vespa, coral tusks, capped runner, tower shield and two distinct Dozers. Warn on the floor before adding a body. | Frame and corner details can change the venue. Preserve the arena floor’s contrast and consistent HUD. |
| Crossing | Mint flat-topped decks with lit ends. Safe banks span the screen. Gold openings against solid masonry. Heart boxers, pink Mongo and a tiara fill the recesses. | Running feet, tusks, wings, wheels, jaws and rooflines without a mint lip mark hazards. Mark every closed gap. A dipping deck warns across both ends before vanishing. | Bedding and hay, warehouse planks, canal edges, skyline, station lights, fortress chains and submarine hulls. Vary the setting as well as the palette. |

## Acceptance in the ROM

- Judge every board, encounter or room in at least one native gameplay image. Sample the windup, contact and recovery in motion. Recheck with the actor in front of the signal.
- Confirm all four inks belong to the correct tile palette. In sprite art ink zero is clear. In background art paint the surface behind the outline. Check that vacated pixels return to the correct surface.
- Hide decorative glints before concealing an active danger. Inspect scanline contention at the exact pose of maximum overlap. CGB offers 40 objects and ten per line, including objects outside the horizontal playfield when their Y coordinate selects the line. [Pan Docs on object selection](https://github.com/gbdev/pandocs/blob/master/src/OAM.md)
- Exercise the entry, loss, retry, completion and selector states. Check the widest score, partial fills and all button legends. Verify that color alone is never the only way to distinguish a safe ride from an obstacle.
