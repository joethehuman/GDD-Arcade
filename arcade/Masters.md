# Arcade artwork · editable masters

80 native Aseprite sources. Frame counts refer to the timeline. A sheet can contain many poses within one frame. The game-specific inventories give the cell sizes, source rows, contacts and palette rules.

The [shared atlas](../art/Dungeon-Tiles.aseprite) supplies the approved player art and lettering. [Shared colors](../art/royal_inks.py) map the indexed coat and crown to the display. Edit the [result numerals](scorecards.py), [menu](menu.py), [caption font](../art/interface.py) and effect grids in [Magic](../magic/art.py), [Survival](../survival/assets.py) and [Crossing](../crossing/tiles.py).

Run `make arcade-inventory` to check the index and write per-file hashes, frame durations and tags to `build/arcade/masters.json`. After an intentional source change, refresh this page with [inventory.py](inventory.py).

## Cartridge and shared cast

[Art notes and sprite usage](Art%20direction.md) · 5 masters

| Source | Pixels | Frames | Layers, back to front |
| --- | ---: | ---: | --- |
| [Dedication](../art/Dedication.aseprite) | 160×144 | 1 | Background |
| [Title](../art/Title.aseprite) | 160×144 | 1 | Title and frame / Princess Donut / Gold tiara / Violet ornaments |
| [Dungeon-Tiles](../art/Dungeon-Tiles.aseprite) | 128×96 | 1 | Background |
| [Channel-Badges](../arcade/Channel-Badges.aseprite) | 48×16 | 4 | Night / Spell - glass / Spell - glints / Surge - cut crystal / Surge - burst / Passage - masonry / Passage - arrow |
| [Princess-Donut](../arcade/Princess-Donut.aseprite) | 48×56 | 1 | Persian coat / Tiara / Amber eyes / Muzzle / Whiskers |

## Magic Platformer

[Art notes and sprite usage](../magic/Art.md) · 24 masters

| Source | Pixels | Frames | Layers, back to front |
| --- | ---: | ---: | --- |
| [Backstage](../magic/art/Backstage.aseprite) | 160×128 | 1 | 01 • stage, ropes and footlights / 02 • gathered velvet / 03 • scalloped pelmet / 04 • cymbal lights |
| [Bell-Tower](../magic/art/Bell-Tower.aseprite) | 160×128 | 1 | 01 • river and distant spires / 02 • belfry and hinges / 03 • cast bell and clapper / 04 • clapper rope and side lanterns |
| [Best-in-Show-Gallery](../magic/art/Best-in-Show-Gallery.aseprite) | 160×128 | 2 | 01 • Dusk / 02 • Aisles and arches / 03 • Beams / 04 • Crown and velvet / 05 • Award alcoves / 06 • Pleated rosette / 07 • Paw print / 08 • Laurel branches / 09 • Carved silk / 10 • Pink crest / 11 • Crab cape / 12 • Blue plumes / 13 • Bubble collar |
| [Best-in-Show](../magic/art/Best-in-Show.aseprite) | 160×128 | 1 | 01 • plum starfield and scalloped hall / 02 • crown and jewels / 03 • inner proscenium / 04 • wing lights and golden stars |
| [Cast](../magic/art/Cast.aseprite) | 160×64 | 1 | Goblin - Far arm / Goblin - Ears and grin / Goblin - Torso and near arm / Goblin - Scramble / Goblin - Tucked under magic / Tuskling Knight - Swept tusks / Tuskling Knight - Evening dress / Tuskling Knight - Hooves / Tuskling Knight - Raised goblet / Tuskling Knight - Tucked under magic / Brindled Vespa - Resting wings / Brindled Vespa - Perched / Brindled Vespa - Wing stroke / Brindled Vespa - Eyes and sting / Brindled Vespa - Tucked under magic / Jikininki - Janitor cap and teeth / Jikininki - Ragged tails / Jikininki - Long fingers / Jikininki - Hands poised / Jikininki - Dropping / Jikininki - Crumpled / Jikininki - Tucked under magic |
| [Feed-Run](../magic/art/Feed-Run.aseprite) | 160×128 | 1 | 01 • masonry and ventilation / 02 • vaulted animal pens / 03 • brass feed hopper / 04 • hopper supports |
| [Furnace](../magic/art/Furnace.aseprite) | 160×128 | 1 | 01 • copper wall and struts / 02 • copper pipework / 03 • furnace vault and firebox / 04 • red-hot vents and coke bins |
| [Hatchery](../magic/art/Hatchery.aseprite) | 160×128 | 1 | 01 • boilers and incubator vents / 02 • warmer lamps / 03 • shattered shell and nest / 04 • vent trim |
| [High-Keep](../magic/art/High-Keep.aseprite) | 160×128 | 1 | 01 • cool cloud strata / 02 • twin keep turrets / 03 • falling banners / 04 • raised chains |
| [Hump-Town](../magic/art/Hump-Town.aseprite) | 160×128 | 1 | 01 • twilight over Hump Town / 02 • blue onion domes / 03 • crescent moon / 04 • carved portals |
| [Iron-Tangle](../magic/art/Iron-Tangle.aseprite) | 160×128 | 1 | 01 • steel ribs and tunnel / 02 • crossing girders / 03 • hanging switch lantern / 04 • signal cables |
| [Moon-Court](../magic/art/Moon-Court.aseprite) | 160×128 | 1 | 01 • high court skyline / 02 • fluted colonnade / 03 • the lunar disk / 04 • lantern chains and open stars |
| [Open-Cages](../magic/art/Open-Cages.aseprite) | 160×128 | 1 | 01 • back wall and vaulted recesses / 02 • unlatched doors / 03 • winch and brass counterweight / 04 • hanging floor struts |
| [Platform-83](../magic/art/Platform-83.aseprite) | 160×128 | 1 | 01 • tiled station wall / 02 • waiting carriage / 03 • enamel platform number / 04 • platform lights |
| [Rooftops](../magic/art/Rooftops.aseprite) | 160×128 | 1 | 01 • evening skyline / 02 • copper sun / 03 • ridged roof tiles / 04 • tower and weather vane |
| [Sand-Castle](../magic/art/Sand-Castle.aseprite) | 160×128 | 1 | 01 • desert sky and dune horizon / 02 • sand gate and stairs / 03 • split obelisks / 04 • sun crest and pennants |
| [Seals](../magic/art/Seals.aseprite) | 64×64 | 1 | Tint / Blue glass / Goblin / Refraction / Linked group / Tuskling / Vespa / Janitor |
| [Sky-Market](../magic/art/Sky-Market.aseprite) | 160×128 | 1 | 01 • sunset above docks / 02 • fluted market posts / 03 • scalloped market awnings / 04 • wind lanterns and side stalls |
| [Surfaces](../magic/art/Surfaces.aseprite) | 48×48 | 1 | 01 • moonstone / 02 • brass angle / 03 • curved eaves / 04 • rail girders / 05 • carved stone / 06 • gold filigree |
| [The-Masquerade](../magic/art/The-Masquerade.aseprite) | 160×128 | 1 | 01 • House / 02 • Twin arcades / 03 • Jewel window / 04 • Parquet / 05 • Crimson silk / 06 • Cut glass and candlelight / 07 • Gilded mask / 08 • Sconces |
| [Transfer](../magic/art/Transfer.aseprite) | 160×128 | 1 | 01 • lift shaft / 02 • cross braces / 03 • amber signal housings / 04 • route arrows and switch marks |
| [Trophy-Hall-Ribbons](../magic/art/Trophy-Hall-Ribbons.aseprite) | 160×128 | 1 | 01 • vaulted trophy niches / 02 • first-place cup / 03 • award ribbons / 04 • brass floor plaques / 05 • Four satin ribbons / 06 • Gold mask |
| [Trophy-Hall](../magic/art/Trophy-Hall.aseprite) | 160×128 | 1 | 01 • vaulted trophy niches / 02 • first-place cup / 03 • award ribbons / 04 • brass floor plaques |
| [Watchtower](../magic/art/Watchtower.aseprite) | 160×128 | 1 | 01 • charred red dusk / 02 • watch posts / 03 • inward standards / 04 • brazier arch |

## Arcade Survival

[Art notes and sprite usage](../survival/Art.md) · 8 masters

| Source | Pixels | Frames | Layers, back to front |
| --- | ---: | ---: | --- |
| [Arena-Cast](../survival/art/Arena-Cast.aseprite) | 32×32 | 1 | Black paper / Goblin · shadow / Goblin · body / Goblin · light / Brindled Vespa · shadow / Brindled Vespa · body / Brindled Vespa · light / Tuskling Knight · shadow / Tuskling Knight · body / Tuskling Knight · light / Jikininki · shadow / Jikininki · body / Jikininki · light / Passing steps · shadow / Passing steps · body / Passing steps · light / Entrances · shadow / Entrances · body / Entrances · light |
| [Court-FX](../survival/art/Court-FX.aseprite) | 64×32 | 1 | Black paper / Magic Missile · shadow / Magic Missile · body / Magic Missile · light / Crystal · shadow / Crystal · body / Crystal · light / Quick glints · shadow / Quick glints · body / Quick glints · light / Nova · shadow / Nova · body / Nova · light / Dash Blast · shadow / Dash Blast · body / Dash Blast · light / First and second lock · shadow / First and second lock · body / First and second lock · light / Impact and crash star · shadow / Impact and crash star · body / Impact and crash star · light / Clockwork echo · shadow / Clockwork echo · body / Clockwork echo · light / Dash streaks · shadow / Dash streaks · body / Dash streaks · light / Wall and plate · shadow / Wall and plate · body / Wall and plate · light |
| [Hunting-Grounds](../survival/art/Hunting-Grounds.aseprite) | 64×32 | 1 | Black paper / Canopy and stone · shadow / Canopy and stone · body / Fern and hunt marks · shadow / Fern and hunt marks · body |
| [Loading-Dock](../survival/art/Loading-Dock.aseprite) | 48×32 | 1 | Cast iron and beam / Shutter teeth / Caution lights / Cargo vents |
| [Pit-Champions](../survival/art/Pit-Champions.aseprite) | 64×80 | 1 | Black paper / Murder Dozer · shadow / Murder Dozer · body / Murder Dozer · light / Champion · shadow / Champion · body / Champion · light / Keeper profile · shadow / Keeper profile · body / Keeper profile · light / Keeper facing down · shadow / Keeper facing down · body / Keeper facing down · light / Keeper facing up · shadow / Keeper facing up · body / Keeper facing up · light |
| [Quill](../survival/art/Quill.aseprite) | 32×16 | 1 | Black paper / Step and pass · shadow / Step and pass · body / Step and pass · light / Crouch and bound · shadow / Crouch and bound · body / Crouch and bound · light / Mark and cut · shadow / Mark and cut · body / Mark and cut · light / Thorn and blade · shadow / Thorn and blade · body / Thorn and blade · light |
| [Scythe](../survival/art/Scythe.aseprite) | 96×48 | 1 | Black paper / Stalk · shadow / Stalk · body / Stalk · light / Mark and spring · shadow / Mark and spring · body / Mark and spring · light / Cut and opening · shadow / Cut and opening · body / Cut and opening · light / Fan and throw · shadow / Fan and throw · body / Fan and throw · light |
| [Venue-Fixtures](../survival/art/Venue-Fixtures.aseprite) | 96×64 | 1 | Ground / Dark planes / Upper edge |

## Dungeon Crossing

[Art notes and sprite usage](../crossing/Art.md) · 43 masters

| Source | Pixels | Frames | Layers, back to front |
| --- | ---: | ---: | --- |
| [Akula](../crossing/art/Akula.aseprite) | 128×16 | 1 | Riveted metal - no opening / Guides / Deck / Port and seal / Sunken Akula |
| [Biplane](../crossing/art/Biplane.aseprite) | 24×16 | 4 | Pilot / Scarlet biplane / Wings / Propeller |
| [Canopy](../crossing/art/Canopy.aseprite) | 48×16 | 2 | Flat mint span / Canvas / Stripes / Scallops / Cords / Tassels |
| [Cargo](../crossing/art/Cargo.aseprite) | 40×16 | 2 | Flat mint span / Pilot house / Deck / Rake / Paint / Keel / Portholes / Bow / Whiskers / Glint |
| [Chopper](../crossing/art/Chopper.aseprite) | 32×16 | 4 | Puff / Steam stack / Saddle / Handlebar / Wheels / Spokes / Sidecar |
| [City](../crossing/art/City.aseprite) | 160×16 | 1 | Masonry - no opening / Guides / Over City / Stone / Grimaldi box office |
| [Crates](../crossing/art/Crates.aseprite) | 40×16 | 2 | Flat mint span / Lugs / Lid / Cross bracing / Clasp / Glint |
| [Dive](../crossing/art/Dive.aseprite) | 16×16 | 1 | Sinking end caps / Bubble stems / Rims and droplets |
| [Doors](../crossing/art/Doors.aseprite) | 32×16 | 1 | Gold keystone and open sill / Arrow / Slate shutter and badge recess |
| [Dozer](../crossing/art/Dozer.aseprite) | 32×16 | 4 | Smokestacks / Kitchen pot / Ear and chin / Cowl / Treads / Front wheel / Spokes |
| [Drek](../crossing/art/Drek.aseprite) | 56×16 | 4 | Round head / Hands and claws / Tattered loincloth / Race |
| [Dust](../crossing/art/Dust.aseprite) | 24×16 | 2 | Kicked chalk |
| [Engineer](../crossing/art/Engineer.aseprite) | 24×16 | 4 | Kitchen pot / Ear and chin / Leather apron / Toolkit / Spanner / Trot |
| [Express](../crossing/art/Express.aseprite) | 40×16 | 4 | Cab / Boiler / Stack / Fog / Wedge / Drivers / Side rod / Headlight |
| [Fish](../crossing/art/Fish.aseprite) | 24×16 | 4 | Fin / Belly / Teeth / Tail |
| [Freight](../crossing/art/Freight.aseprite) | 160×16 | 1 | Riveted metal - no opening / Guides / Shadows / Crane and crates |
| [Giraffe](../crossing/art/Giraffe.aseprite) | 56×16 | 4 | Tossed tail / Piebald / Neck / Ossicones and muzzle / Lemurs / Hindlegs / Forelegs |
| [Goblin](../crossing/art/Goblin.aseprite) | 24×16 | 4 | Swinging arms / Swept ear and grin / Tunic / Running feet |
| [Grub](../crossing/art/Grub.aseprite) | 24×16 | 4 | Honey and bark / Arch / Tufts / Eyes / Feet |
| [Harbor](../crossing/art/Harbor.aseprite) | 144×16 | 1 | Masonry - no opening / Guides / Fortress / Piers / Airship / Harbor turret |
| [Hatchery](../crossing/art/Hatchery.aseprite) | 192×16 | 1 | Masonry - no opening / Rails and feeds / Paw lines / Hatchling / Feed trough |
| [Jelly](../crossing/art/Jelly.aseprite) | 32×16 | 4 | Bell / Bell fringe / Frills / Stingers |
| [Jikininki](../crossing/art/Jikininki.aseprite) | 24×16 | 4 | Peak / Torn jacket / Arms / Nails / Stride |
| [Landing](../crossing/art/Landing.aseprite) | 16×16 | 1 | Seat / Base / Corner brackets |
| [Lemur](../crossing/art/Lemur.aseprite) | 24×16 | 4 | Striped tail / Runner / Skull paint / Stride |
| [Monorail](../crossing/art/Monorail.aseprite) | 32×16 | 2 | Two cars / Beams / Marker lights |
| [Naiad](../crossing/art/Naiad.aseprite) | 24×16 | 4 | Webbed fins / Swimming stroke / Jaw and brow / Ivory horns / Eyes and fangs / Bow wave and wake |
| [OctoShark](../crossing/art/OctoShark.aseprite) | 24×16 | 4 | Dorsal / Fin / Eye / Teeth / Arms |
| [Party](../crossing/art/Party.aseprite) | 16×16 | 1 | Carl - enchanted boxers / Red heart / Princess Donut - tiara / Glimmer |
| [Pens](../crossing/art/Pens.aseprite) | 160×16 | 1 | Timber - no opening / Guides / Troughs and spigot / Fences |
| [Plank](../crossing/art/Plank.aseprite) | 32×16 | 2 | Flat mint span / Logs / Endgrain / Rope / Knot |
| [Pontoon](../crossing/art/Pontoon.aseprite) | 40×16 | 2 | Flat mint span / Deck / Tethers / Inflated floats / Bands / Glint |
| [Regatta](../crossing/art/Regatta.aseprite) | 112×16 | 1 | Masonry - no opening / Guides / Bunting |
| [RiverPalace](../crossing/art/RiverPalace.aseprite) | 208×16 | 1 | Carved stone and vines / Broken rose glass / Selva leaves and roots / Gate guides / Three toes / Dock boards / Mooring ropes |
| [Skiff](../crossing/art/Skiff.aseprite) | 32×16 | 4 | Bow / Red cap / Rotor stems / Propeller |
| [Spume](../crossing/art/Spume.aseprite) | 16×16 | 2 | Whitecaps |
| [Station](../crossing/art/Station.aseprite) | 160×16 | 1 | Riveted metal - no opening / Guides / Signs / Platforms |
| [Tangle](../crossing/art/Tangle.aseprite) | 160×16 | 1 | Masonry - no opening / Guides / Track and entry / Cogs and junction |
| [Train](../crossing/art/Train.aseprite) | 32×16 | 2 | Striped roof / Windows / Cab / Skirt / Bogie / Headlight |
| [Tuskling](../crossing/art/Tuskling.aseprite) | 24×16 | 4 | Tailcoat / Cuffs and lapel / Swept ears / Coral snout / Ivory tusks / Stride |
| [Vespa](../crossing/art/Vespa.aseprite) | 24×16 | 4 | Nearest wing / Abdomen / Feelers and eye / Tarsi / Wing on downstroke |
| [Wagon](../crossing/art/Wagon.aseprite) | 32×16 | 4 | Fluted roof / Wagon sides / Wheels / Spokes / Lamp |
| [Wake](../crossing/art/Wake.aseprite) | 8×16 | 2 | Lift |
