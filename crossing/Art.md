# Dungeon Crossing • sprite inventory and art direction

Use the approved game atlas and frame anchors. Read at 160×144. Inspect the same poses at integer zoom. Paint deliberate clusters at native size. Keep the crown and Donut's eyes clear against quiet lanes. The first read is a warm threat, a mint ride, a cool full-width bank or a gold exit. Shape carries the same information without color. Light falls from the upper left. Keep the longest horizontal highlights on safe footing. Use an uneven roof, feet, claws, plow or wheel rims on threats.

### Existing masters audited in Aseprite

| Source | Use |
| --- | --- |
| [Dungeon Tiles](../art/Dungeon-Tiles.aseprite) | Donut 80–103, the exact six 16×16 poses. Mirror the profile for left. Inherit copper and chocolate with cream lower body and crown gold. Mongo 142–143 animates inside a claimed gate. Use the shared letters and digits at 31–66. |
| [Broadcast Mongo](../art/Broadcast-Mongo.aseprite), [Jikininki](../art/Jikininki.aseprite) | Large crest, beak and tail define the small marker. The hunched shoulders and leg separation are a scale reference for runners. |
| [Hatchery Fittings](../art/Hatchery-Fittings.aseprite), [Menagerie Pests](../art/Menagerie-Pests.aseprite), [Pet Pens](../art/Keepers-Pet-Pens.aseprite) | Egg silhouette, feed, hoof dust, bars, worn trough and straw. Keep the feet off the back edge. |
| [Murder Dozer](../art/Murder-Dozer.aseprite), [Freight Landing](../art/Keepers-Freight-Landing.aseprite) | Machine mass, projecting blade, rider above a broad wheel. Slatted cargo, chains and latches identify the air above the water. |
| [Over City Sling](../art/Over-City-Sling.aseprite) | Suspended curve and opposite tension points. Preserve a clear top on the boarding surface. |
| [Rail Fittings](../art/Rail-Fittings.aseprite), [Station 83 Map](../art/Station-83-Map.aseprite), [Red Line Service](../art/Red-Line-Service.aseprite) | The original girder informed the new station stamp. The train is redrawn in profile. Keep paired lit windows, a distinct blunt cab, rails, number plate, tail and approaching signal. |
| [Air](../episodes/bubble/art/Air.aseprite), [Sea](../episodes/bubble/art/Sea.aseprite) | Upper-left skyline and links against cloud banks, square-riveted hull and dim water. Restrict detail to the stationary bank edges. |

### Moving cels and cue masters

All 31 native masters in [crossing/art](art/) are layered indexed Aseprite documents at a height of 16 pixels. These 22 provide the moving actors, surfaces and cues. Nine more provide scenery. The numbered board list and timing rules are in [Boards](Boards.md).

| Master | Width | Frames | Boards | What to preserve |
| --- | ---: | ---: | --- | --- |
| [Goblin](art/Goblin.aseprite) | 24 | 4 | 1 | Pointed hood and ear, light eye, sack, bent knees. Swing the near arm against the stride. |
| [Boar](art/Boar.aseprite) | 24 | 4 | 1, 3 | High bristles, snout, tusks, extended and planted gallop. |
| [Dozer](art/Dozer.aseprite) | 32 | 2 | 2, 3 | Murder Dozer driver, projecting blade, reflectors and moving tread. |
| [Porter](art/Porter.aseprite) | 24 | 4 | 2 | Boots beneath a slatted load, bright eyes and hardhat. |
| [Courier](art/Courier.aseprite) | 24 | 4 | 4 | Cyclist, satchel, scarf, pedaling legs and tire glints. |
| [Coach](art/Coach.aseprite) | 32 | 2 | 4 | Domed cart roof, lamp, step, turning spokes. |
| [Handcar](art/Handcar.aseprite) | 24 | 4 | 5, 6 | Bent pumper, alternating lever, bogies and tail light. |
| [Train](art/Train.aseprite) | 32 | 2 | 5, 6 | Red body, cab lights, window stripe, unbroken curved roof. |
| [Express](art/Express.aseprite) | 40 | 2 | 6 | Low amber roof, sloping windshield, paired windows and moving wheel pins. |
| [Crab](art/Crab.aseprite) | 24 | 4 | 7, 9 | Giant pincers alternating over the scuttling legs, eye stalks and broad shell. |
| [Fin](art/Fin.aseprite) | 24 | 2 | 8 | Teeth, eye, raised dorsal, low bow wave and trailing tail. |
| [Submarine](art/Submarine.aseprite) | 32 | 2 | 8, 9 | Tall periscope above the long hull, warm portholes and moving rudder. |
| [Crates](art/Crates.aseprite) | 40 | 2 | 2, 3, 7 | Cross-braces, flat mint lid, corner lugs and foam. |
| [Plank](art/Plank.aseprite) | 32 | 2 | 3, 8, 9 | Joined wooden slats, lower ties and knotted ends. Shortest useful deck. |
| [Gondola](art/Gondola.aseprite) | 48 | 2 | 4 | Cable above a long lip, curved suspended basket, rim and lamps. |
| [Pontoon](art/Pontoon.aseprite) | 40 | 2 | 7, 8, 9 | High flat lip, twin floats, bands and visible end caps. |
| [Cargo](art/Cargo.aseprite) | 40 | 2 | 8, 9 | Ribbed shipping container, hoist rail, lugs and keel. |
| [Dust](art/Dust.aseprite) | 24 | 2 | 3, 4 | Two overlapping ochre puffs connect the galloping boars or fast bicycles. |
| [Spume](art/Spume.aseprite) | 16 | 2 | 8, 9 | A six-pixel amber crest joins the paired fins and paired crabs. The curl alternates without revealing a gap. |
| [Wake](art/Wake.aseprite) | 8 | 2 | All floating decks | A small trailing crest shows direction. Leave the lip clear. |
| [Dive](art/Dive.aseprite) | 16 | 1 | 7, 9 | Four 8×8 cells contain the first and second lowered caps plus two bubble poses. Reflect the far end. |
| [Landing](art/Landing.aseprite) | 16 | 1 | All | Quiet inset and four corners at the initial position keep Donut's outline distinct. |

The first two ink groups are the four colors for the upper eight rows and the four for the lower eight. Index 8 is transparent. Leave transparency outside an actor. Draw the full lip on local row 3 from x2 through width minus 3. On crates the master itself extends from x1 through x38. Repeat both endpoints at row 11 just above the sight. The packer checks the lip and the endpoints on every pose. Only the two marked ends bound the usable span, including over moving foam. A player's two center pixels must both fit. Threats occupy columns 1 through width minus 2. Warm uneven tops, feet, wheels and pointed noses separate them from the rides even without color. Highlights on shoulders and vehicle roofs must break before they resemble a mint deck.

Each gait completes in eight pixels of displacement. A four-pose runner changes every two pixels and a two-pose train every four. The compiler selects the pose before splitting it at scrolling tile boundaries. It mirrors directional actors while keeping the plank and gondola in their drawn orientation. The selected phase drives both the visible drawing and its contact table.

Paired boars, handcars, couriers, crabs and fins each span 56 pixels. [The compiler](tiles.py) trims one outer transparent column from each inside edge and adds a striped coupling over the dust, a double crest over the spume or a rigid lit drawbar. The paired silhouette stays connected through each stride. Submarine reflections are broken into short diagonal stripes. No playable landing hides inside a pair. The moving silhouettes use background tiles. An entire lane may contain many figures without spending an object slot.

### Bank and skyline masters

All are one frame with foundation, materials and highlights layers. A 16×16 stamp belongs entirely to one four-color group. The strings below reproduce the stationary layout. Each character names a hexadecimal stamp from the left, starting at zero. Read the rows from the top at 0 to the starting bank at 7. Three arches replace skyline stamps, the dark inset replaces the fifth start stamp and the last bank stamp faces inward.

| Master | Width | Stamp rows | Skyline and bank cues |
| --- | ---: | --- | --- |
| [Hatchery](art/Hatchery.aseprite) | 192 | 0 `600110B106` · 2 `543A472A48` · 4 `84724A3945` · 7 `549A427345` | Eggs, straw, timber rails, amber arrows |
| [Freight](art/Freight.aseprite) | 160 | 0 `0312101203` · 2 `7458656457` · 5 `7656458457` · 7 `7458656459` | Crane frames, stacked freight and striped edges |
| [Pens](art/Pens.aseprite) | 160 | 0 `0302101300` · 3 `7546956457` · 7 `7568459457` | Flooded stalls, broken slats, mooring rings |
| [City](art/City.aseprite) | 160 | 0 `1120918101` · 2 `7546354567` · 4 `3564756533` · 7 `7546354573` | Crescent moon, tower, lanterns and awnings |
| [Station](art/Station.aseprite) | 160 | 0 `1100197001` · 1 `5423688245` · 4 `5488432345` · 7 `5432482845` | Station clock, 83 plate, truss and roundel |
| [Tangle](art/Tangle.aseprite) | 160 | 0 `0103900102` · 4 `7654856457` · 7 `7456456857` | Tunnel mouths, brass wheels, crossed rails and bridge |
| [Harbor](art/Harbor.aseprite) | 144 | 0 `3012201023` · 3 `7546584587` · 5 `7584568547` · 7 `7546584587` | Gnome Fortress skyline, moorings and chain links |
| [Akula](art/Akula.aseprite) | 128 | 0 `3102010103` · 4 `7654546457` · 7 `7456544657` | Fish in an amber porthole and a riveted bulkhead |
| [Regatta](art/Regatta.aseprite) | 112 | 0 `3010200130` · 4 `6544454456` · 7 `6544454456` | Trophy, harbor lights and crown brackets |

### Shared tiles and review

[Dungeon Tiles](../art/Dungeon-Tiles.aseprite) is the only legacy source read by the current compiler. The other legacy masters above informed the drawings. Donut’s six poses, the two-frame Mongo marker and the alphabet retain their original source. [Royal inks](../art/royal_inks.py) supplies the two display palettes for the coat and crown. [tiles.py](tiles.py) holds the pixel grids for punctuation, clock, star, A button, both gate states, result rails, ground textures, aim, spark, burst, splash, edge alert, two lamp states and the paired handcar link. The aiming mark has a dark outline and a two-pixel tip. Six duplicate head tiles were recovered for three new pairs of tucked paws at the apex. The original takeoff, landing, crown and facial anchors stay fixed. Four small effects occupy a constant position at the start of each board’s local patterns. The 96 shared slots still fit.

The new artwork repeats slats and crossbars on the long floating decks. Fixed stamps can reuse horizontal and vertical flips. Never deduplicate across flips in a moving lane with a stationary attribute map. Flooded Pens uses 219 and 231 tile slots in the two banks, down from 242 and 254. All nine bank and skyline sets have individual material ramps, and the water now follows the local light.

[visibility.py](visibility.py) decodes the cartridge's own maps and patterns and compares 50,232 positions against the contact pages. Supply a prior ROM as its second argument to also compare contact, gate and lane records. The updated Aseprite masters keep the earlier cels in a hidden group.

Review at 160×144 first, then zoom by an integer factor in Aseprite. Check the lead and tail during motion and keep the end marks visible on both sides of the rider. The Pens, Platform and Regatta frames also received a grayscale check. The warm and mint distinction falls away, but the long, straight lip still distinguishes a ride. The short plank is the most demanding target. The dark start cue and alignment tip made a larger difference there than another decorative color would.
