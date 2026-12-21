# Pixel direction and inventory · Magic Platformer

## What must read first

At 160×144 the crown, moving threat, cyan seal and destination ledge must survive a glance. Bright edges on shelves indicate the exact standing plane. One-pixel chamfers on the ends let the dark wall show through. Keep the sloping underside below the top. A faint line in stonework never gets the same bright, continuous stroke. Reserve the highest contrast for faces, tells and interactive objects. A distant vent, cage bar or trophy stays two value steps behind the foreground. A single landmark carries an area’s identity. Keep the bolt path clear.

Light comes from above left. Use one connected highlight on the leading plane, a broad middle mass and clustered lower shadow. In a pose, changing the position of the visible foot or leading wing should explain a timing change. Arm motion follows a shoulder. Hind feet compress under Donut on landing. Review every pose in both directions at 1× and 4×, and inspect the running ROM with the HUD present. Gold on stage numbers, red on hearts, warm cream on score, cyan on clock, blue on trapped enemies and purple on the escape warning are consistent throughout.

## Source and reduction

The [arcade art direction](../arcade/Art%20direction.md) and the project's [Dungeon Tiles](../art/Dungeon-Tiles.aseprite) anchor these sheets. Retain profile tiles 80–87, front 96–99, Mongo 142–143, letters 31–56, digits 57–66 and hearts 26–27. Keep the established coat, crown, chest and eye line in the aerial and casting edits. The older adventure's pen fittings, station markings, stronghold and trophy-room studies informed the architecture. The arcade contains its own scenery sources.

## In-game sheets

The approved tiles, motion edits and small effects come from [Dungeon-Tiles](../art/Dungeon-Tiles.aseprite) and the editable pixel rows in [art.py](art.py). [Scenery](scenery.py) adds the second plane of architecture, light ramps and highlights to each room before packing. [Lighting](lighting.asm) updates one accent ink during VBlank. The clock, score, platform and floor inks stay fixed. The [master index](../arcade/Masters.md) includes 21 active Magic sources and three earlier room paintings. The compiler exports the active masters and the original atlas at 1×. Generated tiles, maps and captures stay under `build/magic/`.

| Element | Source and extent | States and silhouette |
| --- | --- | --- |
| Donut and Mongo | Approved source above. Donut uses 4 objects, Mongo 1. | Keep the original crown, four aerial and landing poses, front portrait and two Mongo poses. Two passing poses, a casting paw and recoil follow the same foot anchor. A grounded clear of four or more earns a bow and raised paw during the existing countdown. None of the new enemies may borrow the crown or crest. |
| Goblin | [Cast](art/Cast.aseprite), row 1. Four walks and two narrow poses. [Seals](art/Seals.aseprite), row 1. Four trapped poses. | A green profile, long ear and nose, a bright grin and swinging arms. Tuck the elbows in when a bolt shares the row. Keep the elbow visible through the blue glass. |
| Tuskling Knight | Cast, row 2. Two walks, two windups, two charges, one pen sentry and three narrow poses. | Coral skin, flared ears, short white tusks, coat and light shirt. A raised goblet and gold flash precede a lowered rush. Only the Feed Run sentry watches the player front on. |
| Brindled Vespa | Cast, row 3. Two perches, four wing poses and one narrow pose. | Bright pearl wing lobes above a striped purple abdomen. The narrow body deals contact damage. The wing tips are safe. |
| Jikininki | Cast, row 4. Two walks, two crouches, fall, crumple and two narrow poses. | Flat cap, a dark suit and pale long hands. The crouch widens before the fall. The landing ends with a color cue before it can hurt the player. |
| Seals | [Seals](art/Seals.aseprite), four objects each | A different face in each row, two glints and two starred poses. Stars show the biggest connected group. A tie highlights just one. Cyan turns violet before release. |
| Burst | 16×16 then 16×8 | Four radial poses, then an ascending chain numeral with a dark edge. The fourth link and higher carry crowns. Keep sequential pops distinct. Place a high number below the top HUD if a Vespa bursts at its peak. |
| Magic and motion | 8×8 core with 8×8 tail, two 8×8 landing dust puffs | The bolt core goes in front of trapped faces. Its tail, the landing puffs and the final two crown glints have lower priority. Suppress purely decorative trails and dust before risking an invisible hazard, seal or character on a busy line. |
| Scenery | 8×8, four local BG ramps | Distant structure, platform, floor and quiet accent. Boost the lit upper-left edges of walkable surfaces. Keep the background behind the busiest action a single broad value. |
| Interface and results | Four shared BG ramps and the project face | Seven score digits, two room digits, three hearts, combo and gauge, and timer on one row. Bottom prompt prioritizes the requested action, with filled buttons and distinct link and escape reads. Result card gives the room, time bonus, best chain, score, record and fresh-press action. |

## Scenery masters

The [inlays](scenery.py) share one palette across an entire 8×8 cell. A transparent dot keeps the ink index underneath, which can change color when the inlay switches ramps. Keep the short cloud clear of Moon Court’s disk and use opaque corners on Iron Tangle’s flywheels. Reuse the painted chain link in High Keep and the cloud tip under Sky Market’s garland before placing the foreground trim. Check the packed counts below after an edit. They determine the transfer length on room entry.

Every master below is a layered 160×128 canvas. The last has two frames for the [gallery reaction](Book5.md#the-gallery-reaction). It begins one tile below the HUD. Each 8×8 square uses a single local background ramp defined in [stages.py](stages.py). One ramp favors distant structure, another the walkable rim, another the floor and the last a local accent. The compiler rejects inks outside the four ramps. The count includes the visible surfaces, the alternate pose where present and any alignment tile. Shared type and interface art use a separate 128 slots.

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
| 16 [Trophy Hall](art/Trophy-Hall-Ribbons.aseprite) | The original cup anchors the room. Four rosettes carry cut satin tails. A little mask over the central drop previews the ballroom. | 34 |
| 17 [The Masquerade](art/The-Masquerade.aseprite) | Gilded mask, paired chandeliers and dark crimson wings. Masked guests watch through the violet arches. | 82 |
| 18 [Best in Show](art/Best-in-Show-Gallery.aseprite) | Twin pools of light, trophy alcoves and a paw rosette under the crown. The two costumed guests occupy separate boxes. | 100 |

Keep the original [Trophy Hall](art/Trophy-Hall.aseprite), [Backstage](art/Backstage.aseprite) and [Best in Show](art/Best-in-Show.aseprite) paintings and their inlay grids as editable references. In the revised final room the gallery uses ramp 6 for pink, blue and white. The floor shares ramp 5 with the gold ledges.

[Surfaces](art/Surfaces.aseprite) is a 48×48 grayscale sheet with six named layers. The rows cover moonstone, brass angle, curved eaves, rail girders, carved stone and gold filigree. Each has a mirrored cap, span, rivet, two floor pieces and the gold downward flourish. The compiler stamps them onto the same intervals used for collision. The metal Furnace borrows the rail trim. Every Jikininki starts over a gold flourish.

## Capacity and review

The 160×64 cast sheet holds 31 poses on a 16×16 grid. Twenty-one regular silhouettes use four objects each. The two folded hornets share an upper pattern. Eight narrow poses fit the middle eight columns and can save a slot beside a passing shot. The 64×64 seal sheet holds sixteen poses. Mirror motion with the hardware flip bit. Keep the sentry facing out until it braces.

Bank 0 uses at most 228 patterns. All 256 unsigned object patterns in bank 1 are assigned. A direct boot copies two 64-tile pages and a final 128-tile block with the display off. The collection splits transfers across its boot screen. The direct card restores Mongo’s crest palette when the pale janitor is off stage. Keep the shared signed range above $8fff untouched.

Limit the scene to 40 objects and 10 per line, including clipped X. Four seals together with Donut fill the row. If all four are already sealed, the held spell fires as soon as the lane opens. With a live actor left, fold one silhouette to keep the spell visible. Reserve space for burst numerals moving through a spell. The compiler tests that this cannot hide a fifth target. See the [hardware object limits](https://github.com/gbdev/pandocs/blob/master/src/OAM.md).

Run `make check-magic` to regenerate native snapshots of all rooms, charges, pounces, the falling poses, the packed platform and a ceiling catch in `build/magic/evidence/`. Inspect the assembled ROM at 1× and integer zoom. Compare the profile and Mongo pixels to the supplied baseline each time the asset pipeline changes. The [verification report](Verification.md) records the ascent, crouch and spell corrections that came from this pass.
