# Pixel direction and inventory · Magic Platformer

## What must read first

At 160×144 the crown, moving threat, cyan seal and destination ledge must survive a glance. Bright edges on shelves indicate the exact standing plane. One-pixel chamfers on the ends let the dark wall show through. Keep the sloping underside below the top. A faint line in stonework never gets the same bright, continuous stroke. Reserve the highest contrast for faces, tells and interactive objects. A distant vent, cage bar or trophy stays two value steps behind the foreground. A single landmark carries an area’s identity. Keep the bolt path clear.

Light comes from above left. Use one connected highlight on the leading plane, a broad middle mass and clustered lower shadow. In a pose, changing the position of the visible foot or leading wing should explain a timing change. Arm motion follows a shoulder. Hind feet compress under Donut on landing. Review every pose in both directions at 1× and 4×, and inspect the running ROM with the HUD present. Gold on stage numbers, red on hearts, warm cream on score, cyan on clock, blue on trapped enemies and purple on the escape warning are consistent throughout.

## Native reference audit

These are editable sources in this repository. The audit used the Aseprite CLI to open the original masters together, export their native view and inspect a 4× nearest-neighbor comparison before drawing new art. The accepted prototype showed expressive Donut poses, legible ledges, three similar castle interiors and a generic wisp inside every seal. All eighteen rooms now have individual scenery. The four species remain recognizable inside the seals. Preserve [the project art guide](../art/Game%20Art%20Bible.md) and upstream credits.

| Master | Detail worth keeping | Decision |
| --- | --- | --- |
| [Dungeon-Tiles](../art/Dungeon-Tiles.aseprite), 128×96 | Profile walk 80–87, front pose 96–99, Mongo 142–143, alphabet 31–56, figures 57–66, hearts 26–27 and punctuation | Read exact source tiles. Keep top and bottom coat palettes identical to the approved build. New rise, apex, fall and landing poses retain the approved head, chest and markings. |
| [Hatchery-Fittings](../art/Hatchery-Fittings.aseprite), 56×8 and [Bunkroom-Feed-Duct](../art/Bunkroom-Feed-Duct.aseprite), 72×8 | Brass feed hopper, joint, dust, fins and trophy | Use the profile of the hopper and the angled duct for Feed Run. Put machinery behind the catwalk, with an open strip for each moving actor. |
| [Menagerie-Feed-Room](../art/Menagerie-Feed-Room.aseprite), 48×48, [Menagerie-Overlook](../art/Menagerie-Overlook.aseprite), 64×104 and [Keepers-Pet-Pens](../art/Keepers-Pet-Pens.aseprite), 48×32 | Feed canisters, broken cage, empty nest and scalloped hay | Use side-view silhouette and adapt the value ramp. Keep the quiet side of the pen open. No interactive-looking locks. |
| [Menagerie-Pests](../art/Menagerie-Pests.aseprite), 32×8 and [Jikininki](../art/Jikininki.aseprite), 16×16 | The pests have their weight forward. The hunched Jikininki’s pale brow projects beyond its hands. | Give each a body 8 px wide with up to 12 px of height to keep the feet and expression separate. Face the runner toward motion. Separate the crouch from the fall by arm shape. |
| [Murder-Dozer](../art/Murder-Dozer.aseprite), 32×16 and [Over-City-Sling](../art/Over-City-Sling.aseprite), 16×8 | Heavy plate and grille, spring compression | Reference a strong forward thrust and a compressed warning pose. The Dozer belongs in the other games. |
| [Rail-Fittings](../art/Rail-Fittings.aseprite), 88×16 and [Station-83-Map](../art/Station-83-Map.aseprite), 144×40 | Window stripe, a circle and a switch glyph | Carry the line styling into background bays. A route trace stays subdued, with no false standing surface. |
| [Stronghold-Fittings](../episodes/bubble/art/fixtures/Stronghold-Fittings.aseprite), 160×104 | Sandstone pillar, obelisk, hanging chain and throne | Rework into a side profile for the desert rooms. Reserve the crown silhouette for the last arena. |
| [Keepers-Trophy-Hall](../art/Keepers-Trophy-Hall.aseprite), 48×40 and [Best-in-Show](../art/Best-in-Show.aseprite), 144×40 | Framed cups, silver handles and broad stand | Frame the player with quiet suspended banners. Use cup handles and flared base to distinguish the trophy from a bell. |
| [Broadcast-Mongo](../art/Broadcast-Mongo.aseprite), 30×22 | Crest, talons, beak and eye | Use only as a check against Mongo’s two already approved in-game frames. Preserve the 8×8 scale. |

## In-game sheets

The approved tiles, motion edits and small effects come from [Dungeon-Tiles](../art/Dungeon-Tiles.aseprite) and the editable pixel rows in [art.py](art.py). [Scenery](scenery.py) adds the second plane of architecture, light ramps and highlights to each room before packing. [Lighting](lighting.asm) updates one accent ink during VBlank. The clock, score, platform and floor inks stay fixed. New art lives in 21 layered Aseprite masters. The compiler exports them and the original adventure atlas together at 1×. Generated tiles, maps and captures stay under `build/magic/`.

| Element | Source and extent | States and silhouette |
| --- | --- | --- |
| Donut and Mongo | Approved source above. Donut uses 4 objects, Mongo 1. | Keep the original crown, four aerial and landing poses, front portrait and two Mongo poses. Two passing poses, a casting paw and recoil follow the same foot anchor. A grounded clear of four or more earns a bow and raised paw during the existing countdown. None of the new enemies may borrow the crown or crest. |
| Goblin | [Cast](art/Cast.aseprite), row 1. 8×16 slot, two objects, one per line. | Low cap pulled down, pointed ear, sack behind the hip, split feet. Four poses shift the sack one pixel opposite the lead foot. Green with pale lime face edge. |
| Horned ram | [Cast](art/Cast.aseprite), row 2. 8×16 slot, two objects. | Broad ochre horns, coral nose, hoof pairs, low forward thrust. Two patrol, two amber pawing and two rush poses plus the front-facing pen guard. The entire windup holds the bright-eyed side pose. |
| Bat | [Cast](art/Cast.aseprite), row 3. Folded 8×8, flying 16×16, tucked 8×16. One, four or two objects. | Violet swept wings, angular inner elbows and bright eyes. Two folded poses on perch, then lift, glide, beat and close. A seventh upright pose saves a slot for a spell on the busiest tier. The narrow central body deals contact damage. Wing tips are safe. |
| Jikininki | [Cast](art/Cast.aseprite), row 4. 8×16 slot, two objects. | Pale hunched brow, long sleeve and distinct dark eyes. Two steps, two crouch poses, falling with hands down, crumpled on landing. |
| Seals | [Seals](art/Seals.aseprite), 16×16, four objects, two per line | Same four rows as Cast. One frozen silhouette per species, two alternating glints and two linked glints. A star appears only when a neighbor satisfies the propagation check. The last moments trade cyan for violet. |
| Burst | 16×16 then 16×8 | Four radial poses, then an ascending chain numeral with a dark edge. The fourth link and higher carry crowns. Keep sequential pops distinct. Place a high number below the top HUD if a bat bursts at its peak. |
| Magic and motion | 8×8 core with 8×8 tail, two 8×8 landing dust puffs | The bolt core goes in front of trapped faces. Its tail, the landing puffs and the final two crown glints have lower priority. Suppress purely decorative trails and dust before risking an invisible hazard, seal or character on a busy line. |
| Scenery | 8×8, four local BG ramps | Distant structure, platform, floor and quiet accent. Boost the lit upper-left edges of walkable surfaces. Keep the background behind the busiest action a single broad value. |
| Interface and results | Four shared BG ramps and the project face | Seven score digits, two room digits, three hearts, combo and gauge, and timer on one row. Bottom prompt prioritizes the requested action, with filled buttons and distinct link and escape reads. Result card gives the room, time bonus, best chain, score, record and fresh-press action. |

## Scenery masters

Every master below is a single 160×128 canvas with four named layers. It begins one tile below the HUD. Each 8×8 square uses a single local background ramp defined in [stages.py](stages.py). One ramp favors distant structure, another the walkable rim, another the floor and the last a local accent. The compiler rejects inks outside the four ramps. The count includes the visible surfaces and any alignment tile. Shared type and interface art use a separate 128 slots.

| Room and source | Main shapes and atmosphere | Local tiles |
| --- | --- | ---: |
| 01 [Moon Court](art/Moon-Court.aseprite) | A pale disk hangs between chained lanterns, above the safe center lane. | 46 |
| 02 [Furnace](art/Furnace.aseprite) | Copper pipes feed a red firebox. Canted metal vents follow the ledge heights. | 32 |
| 03 [High Keep](art/High-Keep.aseprite) | Cold cloud bands and teal twin towers separate the hanging pennants. | 34 |
| 04 [Feed Run](art/Feed-Run.aseprite) | A brass paw hopper between vaulted pens explains the open low lane. | 50 |
| 05 [Open Cages](art/Open-Cages.aseprite) | Unlatched doors frame the winch and its brass counterweight. | 42 |
| 06 [Hatchery](art/Hatchery.aseprite) | Warmers, broken shells and nests form a diagonal across the stepped incubator. | 42 |
| 07 [Bell Tower](art/Bell-Tower.aseprite) | A bronze bell and its clapper hang above the first drop, with open water behind. | 38 |
| 08 [Sky Market](art/Sky-Market.aseprite) | Scalloped awnings, stalls and hanging lanterns divide the two approaches. | 32 |
| 09 [Rooftops](art/Rooftops.aseprite) | A copper sunset silhouettes pitched roofs and a steeple with a weather vane. | 46 |
| 10 [Platform 83](art/Platform-83.aseprite) | Enamel numerals, long waiting carriage and station lights behind the platform. | 40 |
| 11 [Transfer](art/Transfer.aseprite) | A lift shaft runs between two amber signal housings and crossed braces. | 28 |
| 12 [Iron Tangle](art/Iron-Tangle.aseprite) | An amber lantern leans beside crossing girders and rust-colored tunnel ribs. | 32 |
| 13 [Sand Castle](art/Sand-Castle.aseprite) | Desert gate, split obelisks and sun crest echo the pyramid of ledges. | 40 |
| 14 [Watchtower](art/Watchtower.aseprite) | Two posts and inward-facing standards guard a red arch. | 40 |
| 15 [Hump Town](art/Hump-Town.aseprite) | Blue domes catch the crescent light above the bowl and carved center door. | 42 |
| 16 [Trophy Hall](art/Trophy-Hall.aseprite) | A two-handled trophy and ribbon niches follow the alternating wide shelves. | 34 |
| 17 [Backstage](art/Backstage.aseprite) | Velvet wings, scalloped pelmet and footlights frame the high bat. | 34 |
| 18 [Best in Show](art/Best-in-Show.aseprite) | A cool amethyst diadem sits above the last jump. Dark plum separates Donut’s crown from the paw banner below. | 40 |

[Surfaces](art/Surfaces.aseprite) is a 48×48 grayscale sheet with six named layers. The rows cover moonstone, brass angle, curved eaves, rail girders, carved stone and gold filigree. Each has a mirrored cap, span, rivet, two floor pieces and the gold downward flourish. The compiler stamps them onto the same intervals used for collision. The metal Furnace borrows the rail trim. Every Jikininki starts over a gold flourish.

## Capacity and review

The 112×64 cast sheet holds 24 live poses, aligned in 16×16 slots. The 64×64 seal sheet holds sixteen poses on independently editable ice, face, glint and link layers. Keep profile bodies in the middle eight columns. The converter checks the eight-pixel slots for stray ink on both sides. Mirror motion with the hardware flip bit. Keep the sentry facing out until it plants its feet for the leftward rush.

The room with the most tiles uses 178 patterns in bank 0. The 207 object patterns in bank 1 are loaded in two 64-tile copies plus a 79-tile CGB General DMA while the LCD is off. The temporary transfer routine uses the empty room buffer before loading the first map. The shared signed range above $8fff stays untouched. Use bank 0 for scenery and text and bank 1 for objects. Limit each bank’s unsigned tile list to 256. Allocate a maximum of 40 objects and a maximum of 10 per line including offscreen X. The crowded case is four 16×16 seals sharing the floor with Donut. That leaves zero slots on the shared row for an extra shot. Never alternate contact sprites on successive frames. See the [hardware object limits](https://github.com/gbdev/pandocs/blob/master/src/OAM.md).

Run `make check-magic` to regenerate native snapshots of all rooms, charges, pounces, the falling poses, the packed platform and a ceiling catch in `build/magic/evidence/`. Inspect the assembled ROM at 1× and integer zoom. Compare the profile and Mongo pixels to the supplied baseline each time the asset pipeline changes. The [verification report](Verification.md) records the ascent, crouch and spell corrections that came from this pass.
