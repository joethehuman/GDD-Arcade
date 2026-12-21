# Princess Puddle Jumper · cast and surfaces

Read the 160 × 144 frame first. Gold arrows are open doors. The continuous mint line supports both paws. A broken shape, even a flying vessel or swimming creature, is traffic. An unbroken band across the screen is a resting bank. Let the silhouettes do most of the teaching.

The 43 [Aseprite masters](art/) use indexed color at 16 pixels high. See the [editable index](../arcade/Masters.md) for dimensions, layers and frame counts and [the layout table](Boards.md) for the exact places and movement. The original masters remain available in the RC1 revision, 2bf3fbb. The books supply a cast and places. The crossings, carrier jobs, sizes, colors and positions are our staging.

## Lead the party

| What | Source and reading |
| --- | --- |
| Princess Donut | The [shared atlas](../art/Dungeon-Tiles.aseprite), tiles 80–103, and [shared inks](../art/royal_inks.py) keep the coat, crown and facial anchors. Three pairs of tucked paws in [tiles.py](tiles.py) replace duplicate head tiles at the top of a hop. Donut leads on every trip. |
| Gold exit and sealed recess | [Doors](art/Doors.aseprite) gives an opening a broad lit sill, a deep interior and an arrow. The closed version has a cool frame, a flat top and a dark badge well. No extra opening in the side masonry. |
| Carl, Mongo and Donut | [Party](art/Party.aseprite) has two 8-pixel heart boxer poses and a gold tiara that glints above a two-pixel purple stone. Mongo uses his own little pink crest and tail from the shared atlas, tiles 142–143. The [companion spell](https://www.dccfansite.com/entry/puddle-jumper/) motivates the relay. Carl’s [heart pattern](https://www.dccfansite.com/entry/boxers/) refers to the enchanted pair. The badges stand in for a party member. |
| Paw pad | [Landing](art/Landing.aseprite) marks the start with dark negative space and four cool corners. It stays under Donut, separate from the score and the traffic. |

The tiara appears on the last rescue at any gate. In each 8 × 8 pose, Party index 4 paints the stone at (3, 5) and (4, 5), with the origin at the upper left. The compiler leaves two holes in the OBJ3 gold tile. The solid strip in the existing shade tile sits behind it in object 16, after all six dive cues. Only the two holes reveal OBJ7 ink 1. Its normal aim color returns with the next playable board. Keep OBJ3 shared by the shadow, sparks and warning. [Gate checks](check_party.py) verify the backing and the order of all three badges.

## Traffic

| Boards | Visible tell and name | Story connection |
| --- | --- | --- |
| 1 | [Goblin](art/Goblin.aseprite) · swept ear, long nose, amber tunic and a four-step run | Goblins share the [first-floor encounter](https://cdn.penguin.co.uk/dam-assets/books/9780241816264/9780241816264-sample.pdf#page=31). The ear and nose mark the two contact edges in both directions. |
| 1, 3 | [Tuskling Knight](art/Tuskling.aseprite) · coral snout, white tusks, tuxedo and split stride | A formal [Tuskling](https://www.dccdatabase.com/wiki/tuskling/) like the one in Magic. Two raise a connected dust cloud in the pens. |
| 1, 3 | [Brindle Grub](art/Grub.aseprite) and [Brindled Vespa](art/Vespa.aseprite) · flexing amber and brown segments, then pearl wings and a violet striped abdomen | The [janitor life cycle](https://www.dccdatabase.com/wiki/brindle_grub/) gives us a slow worm and a fast adult hornet. Colors echo their in-game relatives. |
| 2 | [Goblin Murder Dozer](art/Dozer.aseprite) · pot helmet, rough red body and enormous bright front wheel. [Goblin Engineer](art/Engineer.aseprite) · the same pot, toolbox and spanner | The [opening chapters](https://cdn.penguin.co.uk/dam-assets/books/9780241816264/9780241816264-sample.pdf#page=31) put the engineer at the controls. We also let one run between machines. |
| 2 | [Goblin Copper Chopper](art/Chopper.aseprite) · two big wheels, steam stack and little sidecar | [Carl’s ride](https://manatoastmedia.com/dcc-chopper/) runs away on our loading dock. |
| 4 | [Circus Lemur](art/Lemur.aseprite) · ringed tail and skull paint. [Circus giraffe](art/Giraffe.aseprite) · long lowered neck and three little masked riders | The [Over City ambush](https://dcc.nospoilers.wiki/book-2) gives us both. The whole gallop occupies one lane opening. |
| 4 | [Grimaldi wagon](art/Wagon.aseprite) · strawberry-striped roof, amber box, wheels and corner lights | [Circus grounds](https://www.dccfansite.com/entry/grimaldi-circus-grounds/) supply the tents and wagons. We chose the stripes. |
| 5, 6 | [Jikininki](art/Jikininki.aseprite) · janitor’s cap and long white arms. [Drek pack](art/Drek.aseprite) · three gray heads with gaping teeth | Both board the [Iron Tangle trains](https://cdn.penguin.co.uk/dam-assets/books/9780241816240/9780241816240-sample.pdf#page=22). The compact Drek swarm is one continuous hazard. |
| 5, 6 | [Red Line](art/Train.aseprite) · red commuter car. [Dismemberment Limited](art/Monorail.aseprite) · two pale cars and an angled nose. [Nightmare Express](art/Express.aseprite) on 6 · dark boiler, amber wheels, steam and a wedge | [Named and colored trains](https://dungeon-crawler-carl.fandom.com/wiki/Fourth_Floor) compressed for the crossing. The arrangement of services is invented. |
| 7, 9 | [Gnomish biplane](art/Biplane.aseprite) · stacked wings and nose propeller. [Flying gnome skiff](art/Skiff.aseprite) · red cap over a curved boat and four propellers | The [biplane](https://manatoastmedia.com/dungeon-crawler-carl-book-4-summary/) and the [rowboat-sized airship](https://cdn.penguin.co.uk/dam-assets/books/9780241829912/9780241829912-sample.pdf#page=50) make low passes in our version. The skiff name and curved hull are our interpretation of the airship. Neither aircraft has a mint top. |
| 8 | [Young Octo-Sharks](art/OctoShark.aseprite) · high dorsal fins, teeth and trailing arms. [Big Boy Blue](art/Jelly.aseprite) · blue bell and coral tentacles | Both occur around [the Akula](https://manatoastmedia.com/creatures-and-bosses/). The jellyfish is a contact hazard. It never hunts Donut. |
| 9 | [Level 29 fish monsters](art/Fish.aseprite) · gold spines, snapping jaws and broad tails | The [cargo hold](https://cdn.penguin.co.uk/dam-assets/books/9780241829912/9780241829912-sample.pdf#page=19) supplies the fish monsters. The gold school and paired crossing are ours. |
| 9 | [Naiad](art/Naiad.aseprite) · ivory horns, fangs, streaming fins and a short wake | The [Book 5 river ambush](https://crawler4122.com/book-5/ch-1-10-okay-do-you-understand-don-t-touch-it-until-it-s-t/) suggests the face. The four-pose surface swim and steady pace are our adaptation. |

## Moving footholds and effects

Only ride lanes carry moving scenery. [The strip compiler](tiles.py) scrolls the whole lane, so traffic uses an uninterrupted bottom rule or two continuous rails. A dash under a swimmer would travel with it. Keep safe banks, the dock and the gate wall in the fixed map.

Use the dim blue-green ink for broken reflections between decks and a longer curl of wind between Over City’s awnings. The strokes follow the deck on rows 4–7, below the mint lip and above the wake. Keep pontoon ripples eight pixels wide so [the dive](dive.asm) can repeat one water tile across a submerged deck. [Visibility](visibility.py) checks both spacing patterns at all eight pixel offsets, including the water available to fill a submerged deck and the two paw markers.

The regular Freight Landing crate stays 40 pixels wide. Shorter variants preserve both painted ends. [The compiler](tiles.py) removes a complete 12-pixel box in Gnome Fortress, 16 pixels of striped fabric in Over City, or an eight-pixel unit of timber on the last two stages. The source cels stay intact. The same left edges and widths generate the visible strips, supported paw centers and precision bands. A long strip repeats the 32 tile IDs in each phase so a fetch across x255 stays inside that pose.

| Boards | Name and tell | Adaptation |
| --- | --- | --- |
| 2, 3, 7 | [Freight crates](art/Crates.aseprite) · three brass cross-braced boxes | A dungeon supply load floats. The lower rail repeats the support width. |
| 3, 8, 9 | [Lashed timber](art/Plank.aseprite) · two round logs and two pale ties | A short raft made from the pens or a wreck. |
| 4 | [Circus canopy](art/Canopy.aseprite) · wide scalloped stripes and tassels | Grimaldi’s tent fabric as a moving awning. Its straight mint edge contrasts with the wagon roof. |
| 7, 8, 9 | [Twin floats](art/Pontoon.aseprite) · two lavender drums and a bridge | Staging inspired by [boats lashed together](https://cdn.penguin.co.uk/dam-assets/books/9780241829912/9780241829912-sample.pdf#page=19). Red and white collars mark one of three on 7 and 8, two on 9. The [dip and bubbles](art/Dive.aseprite) start the warning. Alarm lights and moving bars signal the final 22 ticks. |
| 8 | [Cargo ship](art/Cargo.aseprite) · pilot house, scarlet bow, portholes and keel | The cargo ship in the same passage, shortened to fit the lane. |
| 3, 8, 9 | [Chalk dust](art/Dust.aseprite) behind the Knights and [spray](art/Spume.aseprite) behind the two sea pairs | The center ten pixels of each cel join the two halves. It is always one hit, even during a stride. |
| All floating decks | [Wake](art/Wake.aseprite) · short trailing crest | A direction cue below the contact band. No support beyond the mint line. |

## Places and signals

[Hatchery](art/Hatchery.aseprite) uses eggs, food and bars. [Freight](art/Freight.aseprite) has hoist hooks and warning stripes. [Pens](art/Pens.aseprite) uses stall boards, a trough and a spigot. These are sets for the hatchling and goblin encounters. [City](art/City.aseprite) puts the crescent, roofs, lanterns and a circus stall below the end wall. [Station](art/Station.aseprite) has a clock and an 83 sign. [Tangle](art/Tangle.aseprite) has crossed rails and a gear. [Harbor](art/Harbor.aseprite) has an airship and turrets. [Akula](art/Akula.aseprite) puts the submarine silhouette, hatches and rivets in the bank. [River Palace](art/RiverPalace.aseprite) sets carved piers and vines around the original gold arches. Its broken rose window, jungle bank and timber dock have separate ramps. [The former finish](art/Regatta.aseprite) remains editable in the archive of masters. Every bank chevron lines up with a gate.

The paw sight, clock, score star, button prompts, landing shadow, scuff, bonus glint, splash, urgent edge marker, pontoon stripes, alarm bars, signal lamps and short card rules are HUD and motion cues drawn in [tiles.py](tiles.py). They describe the game. None is a collectible or a named relic from the books.

## Editing and verification

Read [the board compiler](tiles.py) for placement. In most scenery sheets the first two stamps are the wall. River Palace uses stamps 0, 1, 2, 3 and C around the gates. Stamps 4–8 form the bank and 9–B the dock. The compiler inserts the unchanged gates and landing pad over their reserved spaces. On moving cels the upper eight rows use palette indices 0–3, the lower eight 4–7, and index 8 is transparent. Fixed scenery uses a single four-color ramp for each 16-pixel stamp. The palace master uses indices 0–3 for moss and stone, 4–7 for the window and 8–11 for cedar, with index 12 transparent. Every stamp is opaque. The glass shares the claimed gate ramp and cedar shares the timber ramp. A stage can share the three HUD and door palettes. The two VRAM banks hold the shared 96 patterns, up to 160 local patterns and 256 scroll patterns. The effects, hearts and landing pad occupy the same prefix of local patterns in every board. Keep them there during prefetch. Over City fills all 256 slots of the second bank. The compiler repacks complete strip halves, preserving each row’s fixed attribute.

[Visibility](visibility.py) decodes the linked patterns, checks contact against the painted surface and verifies every phase at all legal screen positions. Supply the original integrated RC2 as a second argument to compare retained traffic, the first crate and stationary artwork. With the RC2.5 ROM as the second argument, add `--rc25` to compare every retained strip, including alternate decks. The three banks converted to traffic reuse existing strips on their boards. The final wall, bank, dock and swimmer have their own art. For the pre-palace main comparison, use `--dock`. It also checks the first eight complete board banks and retains the old swimmer’s contact test. [Playtest](playtest.py) exercises movement and collisions in the emulator. The compiler tests the three joined pairs, Drek pack, giraffe and Naiad for eight-way connectivity through every pose. Inspect motion in the cartridge. Editor frame durations are for preview and the actual gait follows distance traveled.
