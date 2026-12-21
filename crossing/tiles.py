"""Native 2bpp masters and level compiler for Dungeon Crossing.

Each traffic lane is a repeating strip. A single phase picks both its scrolled
image and its contact table. All vehicle and water pixels are background tiles.
The original Donut, Mongo and alphabet tiles are read without changes.
"""
from pathlib import Path
import subprocess
import sys

from PIL import Image

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "art"))
from interface import UI_ACTIONS, UI_INKS, face_button
from royal_inks import DONUT

BUILD = Path("build")
TILE, STRIP, SET = [], [], []
ART, COLORS = {}, {}
# Distances refer to the full cel. Leave a one-pixel margin on the two
# sides of a hazard. The plate or body itself supplies the contact edge.
ACTORS = {
    "Party": 16, "Dive": 16, "Landing": 16, "Wake": 8, "Dust": 24, "Spume": 16,
    "Goblin": 24, "Tuskling": 24, "Grub": 24, "Vespa": 24,
    "Dozer": 32, "Engineer": 24, "Chopper": 32,
    "Lemur": 24, "Giraffe": 56, "Wagon": 32,
    "Jikininki": 24, "Drek": 56, "Monorail": 32, "Train": 32, "Express": 40,
    "OctoShark": 24, "Naiad": 24, "Fish": 24, "Jelly": 32, "Skiff": 32, "Biplane": 24,
    "Crates": 40, "Plank": 32, "Canopy": 48, "Pontoon": 40, "Cargo": 40,
}
SCENERY = {"Doors": 32, "Hatchery": 192, "Freight": 160, "Pens": 160, "Station": 160,
           "City": 160, "Tangle": 160, "Harbor": 144, "Akula": 128, "RiverPalace": 208}
ASSETS = ACTORS | SCENERY
RIDES = {"Crates", "Plank", "Canopy", "Pontoon", "Cargo"}
CRATE_INSET = 1  # the square corner lugs support a paw at either end
PAIRS = {"Herd": ("Tuskling", 56),
         "Shoal": ("Fish", 56), "School": ("OctoShark", 56)}
TRAINS = {"Train", "Monorail", "Express"}
CHUNKS = {}
SHARED_SLOTS = 96


def read_art(editor):
    """Export the layered, indexed source cels without resampling them.

    Top and bottom each have four inks on actors, including the backing.
    Index eight is transparent on actors. Static stamps are opaque.
    River Palace uses a third ramp for its dock, shared with the timber.
    """
    for name, width in ASSETS.items():
        path = BUILD / f"crossing-{name}.png"
        subprocess.run([editor, "-b", f"crossing/art/{name}.aseprite",
                        "--sheet-type", "horizontal", "--sheet", str(path),
                        "--data", str(path.with_suffix(".json"))], check=True)
        with Image.open(path) as im:
            assert im.mode == "P" and im.height == 16 and im.width % width == 0
            # Aseprite puts the clear swatch after the last complete ramp.
            clear = im.info["transparency"]
            assert clear == 8 or (name in SCENERY and clear == 12)
            pal = im.getpalette()[:3 * clear]
            COLORS[name] = [tuple(bytes(pal[j:j + 3]).hex() for j in range(i, i + 12, 3))
                            for i in range(0, len(pal), 12)]
            cells = im.load()
            if name in SCENERY:
                CHUNKS[name] = [cells[x, 0] // 4 for x in range(0, width, 16)]
                for x in range(width):
                    for y in range(16):
                        assert cells[x, y] < clear and cells[x, y] // 4 == CHUNKS[name][x // 16]
            else:
                for x in range(im.width):
                    for y in range(16):
                        assert cells[x, y] == 8 or cells[x, y] // 4 == y // 8
            poses = [tuple("".join("." if cells[x, y] == clear else str(cells[x, y] % 4)
                                   for x in range(offset, offset + width)) for y in range(16))
                     for offset in range(0, im.width, width)]
            assert len(poses) in (1, 2, 4, 8)
            ART[name] = poses


INKS = [
    # BG: scoreboard, lit arch, claimed arch. The board installs its five other ramps.
    ("100f25", "38365a", "72edd5", "fff3d6"),
    ("180f24", "733750", "f39b3c", "fff3a0"),
    ("0b182b", "234453", "3aa988", "95fad4"),

    # OBJ: keep the shared coat, crown and Mongo's own crest ramp.
    *DONUT,
    ("000000", "582050", "c85088", "f8a8c8"),
    ("000000", "101028", "ffd357", "ffffd8"),
    ("000000", "101028", "ff4347", "fffaf0"),
    ("000000", "102040", "43aeff", "cdffff"),
    ("000000", "101028", "40dfbe", "bfffe6"),
    ("000000", "ffe573", "160e30", "fffdf0"),
]

# Clear the moving ties behind the 8-pixel feet. The two uninterrupted
# rails share their empty spans, leaving room for three distinct trains.
TRACK = ("11111111",) + ("00000000",) * 14 + ("11111111",)
PATH = ("00000000",) * 15 + ("11111111",)
# Only rides have moving scenery. Keep the strokes below the mint lip
# (y=3) and in the dimmest blue-green ink. FloodDeck repeats a single
# open-water tile under a diving pontoon, so its ripples must tile at 8px.
DRIFT = {
    "Freight": {5: "01110000"},
    "Pens": {4: "00011000", 5: "00100000"},
    "City": {  # A curl of wind and a thinner wisp between awnings.
        4: "000000000111000000000000000000000000000000000000",
        5: "000000001000100000000000000000001111110011000000",
        6: "000000001000000000000000000000110000000000000000",
        7: "000000000111111100011000000000000000000000000000",
    },
    "Harbor": {5: "00001110", 6: "00010000"},
    "Akula": {4: "00111000", 5: "00000100"},
    "RiverPalace": {4: "00011000", 5: "00100100"},
}

# The heads in the source atlas repeat. Keep the original shoulders and
# landing feet, substituting only a new lower pair at the apex of the hop.
TUCK = (
    ("0121012222233331", "0121122211233311", "0012222221133310", "0001222222333100",
     "0000122111331000", "0001331001331000", "0000000000000000", "0000000000000000"),
    ("0012222221111011", "0011222211110121", "0001122211111121", "0000122233112210",
     "0001331122222100", "0001331001133100", "0000000000000000", "0000000000000000"),
    ("0012223333322210", "0122233311332221", "0011233333332110", "0000113333331100",
     "0001222333222100", "0001331001331000", "0000000000000000", "0000000000000000"),
)

# A fixed prefix in each board's local patterns. This leaves the shared
# 96-tile interface intact, including the patterns shown during prefetch.
EFFECTS = {
    # Diagonal red/white bands distinguish loaded pontoons before boarding.
    "Strap": ("00111110", "01223221", "12233221", "12332221",
              "13322211", "01222110", "00111000", "00000000"),
    "Alarm": ("00111100", "01233210", "12233221", "12233221",
              "12222221", "12233221", "01222210", "00111100"),
    "Band": ("00000000", "00000000", "11111111", "22223322",
             "22233222", "22332222", "11111111", "00000000"),
    "Shade": ("00000000",) * 4 + ("00111100", "01111110", "00000000", "00000000"),
    "Scuff": ("00000000", "00000000", "00000000", "00200000",
              "00022000", "00013220", "00000110", "00000000"),
    "Drop": ("00000000", "03200000", "00200000", "00020300",
             "00023200", "00012220", "00001111", "00000000"),
    "Mote": ("00000000", "00003000", "00002000", "00323230",
             "00002000", "00003000", "00000000", "00000000"),
}

# Stamps are columns in the corresponding Aseprite master. Row 0 is the
# wall behind the arches. Mark the exit columns in each intervening bank.
SCENES = (
    ("Hatchery", {0: "0101010101", 2: "547A432B45", 4: "64824A3946", 7: "549A427345"}),
    ("Freight",  {0: "0010010010", 2: "2458656452", 5: "7656458457", 7: "7458656459"}),
    ("Pens",     {0: "0101010101", 3: "7546956457", 7: "8568459358"}),
    ("City",     {0: "1010010010", 2: "2598456539", 7: "7546354573"}),
    ("Station",  {0: "0100100100", 4: "5488432345", 7: "5432482845"}),
    ("Tangle",   {0: "0101010101", 7: "7456456857"}),
    ("Harbor",   {0: "0101010101", 3: "3526544533", 5: "7584568547", 7: "7546584587"}),
    ("Akula",    {0: "1000100010", 4: "7652546457", 7: "3456544653"}),
    ("RiverPalace", {0: "3012001C01", 3: "4567858654", 7: "B9A9999A9B"}),
)

# Gates and six lanes from the top. Positive speeds move right in sixteenths
# of a pixel per tick. A blank row always represents a safe bank.
NAMES = ("MONGO'S HATCHERY", "FREIGHT LANDING", "FLOODED PENS",
         "OVER CITY", "PLATFORM 83", "IRON TANGLE",
         "GNOME FORTRESS", "THE AKULA", "RIVER PALACE")
STAGES = (
    ((24, 72, 136), (
        ("Grub", 96, -9, 70), None, ("Tuskling", 88, 8, 12), None,
        ("Goblin", 96, -8, 32), ("Goblin", 96, 7, 82),
    )),
    ((40, 88, 136), (
        ("Crates", 80, 9, 20), None, ("Chopper", 72, -15, 51),
        ("Engineer", 80, 10, 3), None, ("Dozer", 88, 12, 66),
    )),
    ((24, 88, 136), (
        ("Plank", 256, -14, 49), ("Crates", 256, 7, 27), None,
        # A short opposing flight cuts between the two westbound lanes.
        ("Herd", 96, -16, 6), ("Vespa", 80, 16, 46), ("Tuskling", 96, -16, 22),
    )),
    ((24, 88, 120), (
        ("Canopy", 256, -16, 20), None, ("Giraffe", 80, 14, 56),
        # A slower pass leaves time to read the giraffe before the canopy bank.
        ("Lemur", 72, 4, 8),
        ("Wagon", 64, -15, 52), ("Lemur", 72, 15, 24),
    )),
    ((24, 72, 136), (
        # Stagger the two monorails around the Drek crossing.
        ("Monorail", 72, -16, 10), ("Drek", 96, 14, 58), ("Monorail", 72, -16, 25), None,
        ("Train", 72, 16, 66), ("Jikininki", 56, -16, 20),
    )),
    ((40, 88, 136), (
        ("Jikininki", 96, 16, 44), ("Monorail", 72, -16, 43), ("Express", 96, 16, 32),
        # Same strip as the final lane. The broad, slow gap is a moving rest.
        ("Jikininki", 96, 3, 10), ("Drek", 96, -15, 4), ("Train", 72, 16, 48),
    )),
    ((24, 72, 120), (
        ("Pontoon", 256, -10, 29), ("Crates", 256, 16, 4), None,
        ("Pontoon", 256, -7, 35), None, ("Biplane", 48, 15, 31),
    )),
    ((40, 72, 136), (
        ("Cargo", 256, 12, 31), ("Plank", 256, -18, 41), ("Pontoon", 256, 7, 8),
        None, ("Jelly", 72, 16, 22), ("School", 88, -15, 74),
    )),
    ((24, 88, 136), (
        ("Plank", 256, -20, 104), ("Pontoon", 256, 10, 22), None,
        ("Naiad", 88, 16, 56), ("Skiff", 64, -16, 9), ("Shoal", 88, 16, 44),
    )),
)


def atlas(editor, name):
    path = BUILD / ("crossing-" + name + ".png")
    subprocess.run([editor, "-b", "art/" + name + ".aseprite", "--save-as", str(path)], check=True)
    with Image.open(path) as im:
        width, height = im.size
        assert width % 8 == height % 8 == 0
        pixels = im.convert("RGB").load()
        index = {(n, n, n): str(n // 85) for n in (0, 85, 170, 255)}
        return [tuple("".join(index[pixels[x + u, y + v]] for u in range(8)) for v in range(8))
                for y in range(0, height, 8) for x in range(0, width, 8)]


def pattern(rows):
    assert len(rows) == 8 and all(len(row) == 8 for row in rows)
    return bytes(sum(((int(value) >> bit) & 1) << (7 - x) for x, value in enumerate(row))
                 for row in rows for bit in (0, 1))


def add(rows, bank=TILE):
    entry = pattern(rows)
    if bank is not TILE and entry in bank:
        return bank.index(entry)
    bank.append(entry)
    assert len(bank) <= 256
    return len(bank) - 1


def block(rows):
    return tuple(add([row[x:x + 8] for row in rows[y:y + 8]]) for y in (0, 8) for x in (0, 8))


def static_tiles(editor):
    base = atlas(editor, "Dungeon-Tiles")
    glyphs = dict(zip(" ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789", (add(r) for r in [base[13]] + base[31:67])))
    marks = {
        "'": "00033000/00033000/00030000/00300000/00000000/00000000/00000000/00000000",
        "=": "00000000/00000000/03333330/00000000/03333330/00000000/00000000/00000000",
        "/": "00000030/00000300/00000300/00003000/00030000/00300000/00300000/03000000",
        "+": "00000000/00030000/00030000/03333300/00030000/00030000/00000000/00000000",
        "!": "00030000/00030000/00030000/00030000/00030000/00000000/00030000/00000000",
        # Lowercase is a live key. Uppercase stays part of the alphabet.
        "a": "/".join(face_button("A", 2)),
        "b": "/".join(face_button("B", 2)),
        "~": "00022000/00233200/02333320/23033032/23033332/23333332/02333320/00222200",
    }
    glyphs.update({c: add(rows.split("/")) for c, rows in marks.items()})
    ids = {"Digit": glyphs["0"], "DonutSide": len(TILE)}
    for side, paws in enumerate(TUCK):
        start = 80 + side * 8
        pose = base[start:start + 8]
        assert pose[:2] == pose[4:6]
        pose[4:6] = [tuple(r[x:x + 8] for r in paws) for x in (0, 8)]
        for tile in pose:
            add(tile)
    ids.update(DonutUp=ids["DonutSide"] + 8, DonutDown=ids["DonutSide"] + 16)
    ids["Mongo"] = add(base[142])
    add(base[143])
    for y, name in ((0, "Carl"), (8, "Tiara")):
        ids[name] = len(TILE)
        for x in (0, 8):
            rows = [r[x:x + 8] for r in ART["Party"][0][y:y + 8]]
            if name == "Tiara":
                # Party ink 4 is the stone. Its two holes in the gold OBJ
                # reveal the second ramp beneath it. Check the entire mask.
                assert [(u, v) for v, row in enumerate(rows) for u, c in enumerate(row)
                        if c == "0"] == [(3, 5), (4, 5)]
                for row, mask in zip(rows, EFFECTS["Shade"]):
                    for gold, backing in zip(row, mask):
                        if gold in ".0":
                            assert backing == ("1" if gold == "0" else "0")
                assert COLORS["Party"][1][1:] == INKS[3 + 3][1:]
            add([r.replace(".", "0") for r in rows])
    # Keep the sight clear of the bright secondary rail at local y = 11.
    # Its two-pixel tip meets that rail on the next scanline.
    ids["Shadow"] = add(("00000000",) * 4 + ("00233200", "02111120", "00222200", "00000000"))
    ids["Spark"] = add(("00030000", "00030000", "00232000", "33232330",
                         "00232000", "00030000", "00030000", "00000000"))
    ids["Burst"] = add(("02000020", "02203220", "00233210", "12233321",
                         "22333322", "01233210", "02201220", "02000020"))
    ids["Wake"] = add(("03200000", "00200300", "03200320", "01200220",
                        "00223220", "00023322", "00222233", "00011122"))
    ids["Alert"] = add(("11111100", "12223210", "12223221", "12223221",
                         "12222221", "12223221", "12222210", "11111100"))
    ids["Lamp"] = add(("00111100", "01222210", "12333321", "12333321",
                       "12333321", "01222210", "00133100", "00122100"))
    add(("00111100", "01222210", "12111121", "12133121",
         "12133121", "01222210", "00122100", "00111100"))
    for x, title in ((0, "Gate"), (16, "Taken")):
        ids[title] = block([r[x:x + 16] for r in ART["Doors"][0]])[0]
    ids["Cap"] = add(("22222222", "03333330", "00222200", "00000000") + ("00000000",) * 4)
    ids["Sill"] = add(("00000000",) * 4 + ("00000000", "00222200", "03333330", "22222222"))
    # The same two Dungeon-Tiles cels used in Magic and Court. They live in
    # the identical prefix of each board, including during a direct prefetch.
    EFFECTS.update(Heart=base[26], EmptyHeart=base[27])
    ids["Spawn"] = SHARED_SLOTS + len(EFFECTS)
    ids["Dip"] = block([row.replace(".", "0") for row in ART["Dive"][0]])[0]
    ids.update((name, SHARED_SLOTS + i) for i, name in enumerate(EFFECTS))
    return glyphs, ids


def base_actor(name):
    return PAIRS[name][0] if name in PAIRS else name


def hulls(name):
    return [(0, PAIRS[name][1] if name in PAIRS else ACTORS[name])]


def profile(name, shift):
    if name in PAIRS:
        actor, width = PAIRS[name]
        body = profile(actor, shift)
        # A visible link occupies the entire tempting pocket.
        seam = "Spume" if name in ("Shoal", "School") else "Dust"
        bridge = profile(seam, shift)
        n = (ACTORS[seam] - (width - 2 * ACTORS[actor] + 2)) // 2
        joint = [row[n:-n] for row in bridge]
        return tuple(row[:-1] + link + row[1:] for row, link in zip(body, joint))
    poses = ART[name]
    return poses[(shift % 8) * len(poses) // 8]


def check_span(name, body, inset):
    """Catch a stray cap or a missing collision edge in any compiled pose."""
    width = len(body[0])
    if name in RIDES:
        cap = "." * inset
        assert body[3] == cap + "3" * (width - inset * 2) + cap, name
        # Each deck marks both tips again just over the two-pixel paw sight.
        assert body[11][inset] == body[11][-inset - 1] == "3", name
        assert all(ink == "." for y in (3, 11) for ink in body[y][:inset] + body[y][-inset:]), name
        return
    occupied = [x for x, col in enumerate(zip(*body)) if set(col) & set("123")]
    assert occupied == list(range(1, width - 1)), name
    if name in PAIRS or name in ("Giraffe", "Drek", "Naiad"):
        # A single contact interval must read as a single silhouette.
        pending = {(x, y) for y, row in enumerate(body) for x, c in enumerate(row) if c in "123"}
        stack = [pending.pop()]
        while stack:
            x, y = stack.pop()
            for u in range(x - 1, x + 2):
                for v in range(y - 1, y + 2):
                    if (u, v) in pending:
                        pending.remove((u, v))
                        stack.append((u, v))
        assert not pending, (name, "disconnected silhouette")


# A full lap is one byte wide. Positions are physical left edges, not
# a regular pitch. Each entry is (start, cel width). The two lists for a
# lane share tile patterns, palette, gait and speed, with separate contact
# pages. Omitting a whole unit of fabric, crate or timber keeps both ends.
GROUPS = {
    (3, 1): (((0, 32), (56, 32), (152, 32)),
             ((0, 32), (96, 32), (160, 32))),
    (3, 2): (((0, 40), (80, 40), (168, 40)),),
    (4, 1): (((0, 48), (64, 32), (168, 48)),
             ((0, 32), (104, 48), (168, 48))),
    (7, 1): (((0, 40), (72, 40), (176, 40)),),
    (7, 2): (((0, 40), (56, 28), (152, 40)),
             ((0, 28), (104, 40), (168, 40))),
    (7, 4): (((0, 40), (80, 40), (144, 40)),),
    (8, 1): (((0, 40), (64, 40), (168, 40)),),
    (8, 2): (((0, 32), (56, 24), (152, 32)),
             ((0, 24), (104, 32), (160, 32))),
    (8, 3): (((0, 40), (72, 40), (176, 40)),),
    (9, 1): (((0, 32), (48, 24), (152, 24)),
             ((0, 24), (104, 24), (152, 32))),
    (9, 2): (((0, 40), (64, 40), (160, 40)),),
}

# Four authored starts per stage. Each has top-down source phases followed
# by the indices of the red-collared pontoons. Odd sets use the second
# spacing plan. The first (lowest) pontoon lane always borders a safe bank.
STARTS = {
    3: (((49, 27), ()), ((198, 157), ()), ((120, 177), ()), ((16, 222), ())),
    4: (((20,), ()), ((39,), ()), ((63,), ()), ((81,), ())),
    7: (((29, 4, 35), (1,)), ((70, 132, 92), (2,)),
        ((178, 77, 188), (0,)), ((223, 228, 144), (0,))),
    8: (((31, 41, 8), (1,)), ((235, 227, 227), (2,)),
        ((56, 88, 128), (0,)), ((180, 21, 166), (1,))),
    9: (((104, 22), (1, 2)), ((34, 151), (0, 2)),
        ((50, 87), (0, 1)), ((71, 218), (0, 2))),
}


def layouts(number, row, name):
    return GROUPS.get((number, row), (tuple(hulls(name)),))


def formation(number, row, variant):
    name = STAGES[number - 1][1][row - 1][0]
    plans = layouts(number, row, name)
    return plans[variant % len(plans)]


def ride_sets(number):
    """Emit four 8-byte configurations. A zero row disables that feature."""
    lanes = STAGES[number - 1][1]
    rows = sorted(r for n, r in GROUPS if n == number)
    if not rows:
        return
    alternate, = [r for r in rows if len(GROUPS[number, r]) == 2]
    diving = max(rows) if number >= 7 else 0
    assert len(STARTS[number]) == 4 and max(rows) <= 4
    for i, (phases, bands) in enumerate(STARTS[number]):
        assert len(phases) == len(rows)
        positions = [255] * 4
        for r, pos in zip(rows, phases):
            assert lanes[r-1][1] == 256 and 0 <= pos < 255
            assert i or lanes[r-1][3] == pos
            positions[r-1] = pos
        marks = [0, 0]
        if diving:
            assert lanes[diving-1][0] == "Pontoon" and lanes[diving] is None
            assert 0 < len(bands) < len(formation(number, diving, i))
            marks = [formation(number, diving, i)[j][0] for j in (bands[0], bands[-1])]
        yield bytes([*positions, diving, *marks, alternate if i & 1 else 0])


def cut_deck(name, body, width):
    if width == len(body[0]):
        return body
    left, right = {("Crates", 28): (14, 26), ("Canopy", 32): (16, 32),
                   ("Plank", 24): (12, 20)}[name, width]
    return tuple(row[:left] + row[right:] for row in body)


def scrolling(name, period, mirror, source, formations):
    """Generate every fine phase and its matching two-paw contact table.

    Short strips use 32 IDs per phase. The long ones use 64, two copies
    of the entire lap, so even the rightmost tile fetch wraps within the
    same pose. Both formations in a lane share the same hardware bank bits.
    """
    assert period % 8 == 0 and (period <= 96 or period == 256)
    boat = name in RIDES
    inset = CRATE_INSET if name == "Crates" else 2
    ground = TRACK if name in TRAINS or name in ("Jikininki", "Drek") else PATH
    if boat:
        ground = tuple(DRIFT[source].get(y, "00000000") for y in range(16))
    # Keep the original 48px curl, with a short wisp in the tight sky
    # between paired awnings. Four of these tile exactly around a lap.
    if name == "Canopy":
        wisp = {5: "0000001111100100", 6: "0011100000000000"}
        ground = tuple(row.ljust(48, "0") + wisp.get(y, "0"*16) for y, row in enumerate(ground))
    assert all(period % len(row) == 0 for row in ground)
    halves, contacts = [[], []], []
    for decks in formations:
        if boat:
            for (start, width), (end, _) in zip(decks, decks[1:] + ((period, 0),)):
                assert end - start - width >= (24 if name == "Pontoon" else 16)
        for phase in range(8):
            rows = [list((row[::-1] if mirror else row) * (period // len(row))) for row in ground]
            for start, width in decks:
                body = cut_deck(name, profile(name, phase if mirror else -phase), width)
                check_span(name, body, inset)
                for y, row in enumerate(body):
                    assert len(row) == width
                    for dx, value in enumerate(row[::-1] if mirror else row):
                        if value != ".":
                            rows[y][start + dx] = value
                if boat and name != "Canopy":
                    leftward = name == "Plank" or mirror
                    wake = profile("Wake", phase if leftward else -phase)
                    offset = start + (width if leftward else -ACTORS["Wake"])
                    for y, row in enumerate(wake):
                        for dx, value in enumerate(row if leftward else row[::-1]):
                            if value != ".":
                                rows[y][offset + dx] = value
            for half, tiles in enumerate(halves):
                for tile in range(64 if period == 256 else 32):
                    x = phase + 8 * tile
                    run = ["".join(row[(x + n) % period] for n in range(8))
                           for row in rows[half * 8:half * 8 + 8]]
                    tiles.append(pattern([r[::-1] for r in run] if mirror else run))
        contact = bytearray()
        for x in range(256):
            dx = x % period
            if boat:
                value = 128
                for start, width in decks:
                    if start + inset < dx < start + width - inset:
                        value = int(abs(dx - start - width // 2) <= 5)
            else:
                # Occupied columns [1, width-2], paw interval [x-4,x+3].
                gap = min(dx - decks[0][1] - 3, period - dx - 3)
                value = 128 if gap < 0 else int(gap <= 5)
            contact.append(value)
        contacts.append(contact)
    return halves, contacts


def pack(profiles):
    """Choose one CGB VRAM bank per 8px row, including all eight offsets.

    The visible palette and bank bits stay in the tile map while the tile
    indices scroll. An exact search of at most 1,024 splits keeps duplicates
    together and leaves as much room as possible for both pattern sets.
    """
    groups = [set(half) for pair, _ in profiles.values() for half in pair]
    assert len(groups) <= 10
    fits = []
    for mask in range(1 << len(groups)):
        banks = [set(SET), set()]
        for i, group in enumerate(groups):
            banks[mask >> i & 1].update(group)
        a, b = map(len, banks)
        if a <= 256 - SHARED_SLOTS and b <= 256:
            fits.append((a + b, max(a * 8, b * 5), mask))
    assert fits, (len(SET), [len(g) for g in groups], len(set.union(*groups)))
    _, _, mask = min(fits)
    for name, (halves, contacts) in profiles.items():
        planes, attrs = [], []
        for tiles in halves:
            bank = mask & 1
            attrs.append(bank * 8)
            patterns = STRIP if bank else SET
            index = bytearray()
            for value in tiles:
                if value not in patterns:
                    patterns.append(value)
                index.append(patterns.index(value) + (0 if bank else SHARED_SLOTS))
            mask >>= 1
            planes.append(index)
        size = len(planes[0]) // len(contacts)
        strips = [b"".join(p[j*size:(j+1)*size] for p in planes) for j in range(len(contacts))]
        assert size in (256, 512) and all(len(c) == 256 for c in contacts)
        yield name, (strips, contacts), attrs


def stage(stops, lanes, number, glyphs, ids, streams):
    for name, effect in EFFECTS.items():
        slot = SHARED_SLOTS + add(effect, SET)
        assert ids[name] == slot
    for y in (0, 8):
        for x in (0, 8):
            SET.append(pattern([r[x:x + 8] for r in ART["Landing"][0][y:y + 8]]))
    grid, attrs = bytearray(576), bytearray(576)
    # Place, party progress, current score. Only the latter two move.
    heading = f"    S{number}  0/3        0"
    assert len(heading) == 20
    grid[:20] = bytes(glyphs[ch] for ch in heading)
    attrs[:20] = bytes([4]*3 + [0, 5, 5, 0, 0] + [6]*3 + [0]*9)
    assert len(lanes) == 6 and lanes[0] and lanes.count(None) <= 2
    source, stamps = SCENES[number - 1]
    colors = []
    profiles, labels = {}, {}

    def palette(ramp):
        # Shared materials can reuse arch and HUD palettes. The five
        # board-specific inks go to the cast and the two bank materials.
        if ramp in INKS[:3]:
            return INKS.index(ramp)
        if ramp not in colors:
            colors.append(ramp)
        return 3 + colors.index(ramp)

    def put(x, y, value, attr):
        grid[y * 32 + x], attrs[y * 32 + x] = value, attr

    def stamp(x, y, which, mirror=False):
        rows = ART[source][0]
        offset = which * 16
        for dy in (0, 8):
            for dx in (0, 8):
                run = [r[offset + dx:offset + dx + 8] for r in rows[dy:dy + 8]]
                # End posts, arch halves and pennants can share a tile.
                # These bits are safe only on the fixed banks. Moving lanes
                # change the tile number every tick under a constant attribute.
                attr = palette(COLORS[source][CHUNKS[source][which]]) | (32 if mirror else 0)
                for flag, part in ((0, run), (32, [r[::-1] for r in run]),
                                   (64, run[::-1]), (96, [r[::-1] for r in run[::-1]])):
                    tile = pattern(part)
                    if tile in SET:
                        slot = SHARED_SLOTS + SET.index(tile)
                        attr ^= flag
                        break
                else:
                    slot = SHARED_SLOTS + add(run, SET)
                assert slot <= 255
                put(x + (1 - dx // 8 if mirror else dx // 8), y + dy // 8, slot, attr)

    for r, row in stamps.items():
        assert len(row) == 10
        y = 1 + r * 2
        for n, item in enumerate(row):
            spawn = r == 7 and n == 4
            if spawn or (r == 0 and 16 * n + 8 in stops):
                slot, color = (ids["Spawn"], 0) if spawn else (ids["Gate"], 1)
                for dy in (0, 1):
                    for dx in (0, 1):
                        put(n * 2 + dx, y + dy, slot + dy * 2 + dx, color)
            else:
                stamp(n * 2, y, int(item, 16), r > 0 and n == 9)

    for r, lane in enumerate(lanes, 1):
        assert (lane is None) == (r in stamps)
        if lane:
            name, period, speed, phase = lane
            assert 0 <= phase < period and 0 < abs(speed) <= (24 if period == 256 else 16)
            mirror = name not in ("Canopy", "Plank") and speed < 0
            label = f"Strip{number}_{name}_{period}_{int(mirror)}"
            if period == 256:
                label += f"_row{r}"
            labels[r] = label, mirror
            if label not in profiles:
                profiles[label] = scrolling(name, period, mirror, source, layouts(number, r, name))
    banks = {}
    for label, stream, halves in pack(profiles):
        streams[label], banks[label] = stream, halves
    lines = [db(stops), db(bytes(8))]
    for r, lane in enumerate(lanes, 1):
        if not lane:
            lines.append(db(bytes(8)))
            continue
        name, period, speed, phase = lane
        label, mirror = labels[r]
        for half, ramp in enumerate(COLORS[base_actor(name)]):
            attr = palette(ramp) | banks[label][half] | (32 if mirror else 0)
            start = (1 + 2 * r + half) * 32
            attrs[start:start + 20] = bytes([attr]) * 20
        kind = 2 if name in RIDES else 1
        page = list(streams).index(label)
        lines.append(f"    db {kind}, {phase}, 0, {speed}, {period % 256}, HIGH({label}), 0, HIGH(wContacts) + {page}")
    lines.append(db(bytes(8)))  # The spawn row is always safe.
    # BoardInks and FooterInks change colors only inside these fixed rows.
    for y, available in ((1, {1, 2, 3}), (2, {1, 2, 3}), (15, {0, 3, 4}), (16, {0, 3, 4})):
        assert {a & 7 for a in attrs[y*32:y*32+20]} <= available, (source, y)
    assert len(colors) <= 5, (source, colors)
    colors.extend([colors[0]] * (5 - len(colors)))
    return "\n".join(lines + [db(grid), db(attrs)]), colors


def db(data):
    return "\n".join("    db " + ",".join(f"${n:02x}" for n in data[i:i + 16])
                     for i in range(0, len(data), 16))


def rgb555(hexcode):
    r, g, b = (n >> 3 for n in bytes.fromhex(hexcode))
    return (r | g << 5 | b << 10).to_bytes(2, "little")


def assemble_board(number, spec, glyphs, ids):
    STRIP.clear()
    SET.clear()
    streams = {}
    data, colors = stage(*spec, number, glyphs, ids, streams)
    assert len(streams) <= 5
    # Each board shares an ABI. Keep contact pages in work RAM. Only the
    # two 32-byte rows per moving lane are fetched from the bank.
    bank = 15 + number

    def section(tag, at):
        return f'SECTION "Crossing {number} {tag}", ROMX[${at:04x}], BANK[{bank}]'

    out = [section("contacts", 0x4000), f"Board{number}Contacts:"]
    for _, contacts in streams.values():
        out.append(db(contacts[0]))
    out += [section("palette and map", 0x4500),
            db(b"".join(rgb555(c) for ramp in colors for c in ramp)),
            f"Stage{number}:", data]
    extended = 0x7000
    for page, (name, (strips, contacts)) in enumerate(streams.items()):
        address = 0x4a00 + page * 512
        if len(strips[0]) == 1024:
            address = extended
            extended += 1024
            assert extended <= 0x7c00
        out += [section(name, address), name + ":", db(strips[0])]
        if len(strips) == 2:
            out += [section("alternate phase", 0x7c00), f"Board{number}Alternate:", db(strips[1]),
                    section("alternate contact", 0x5e00), db(contacts[1])]
    out += [section("patterns", 0x5400), f"Board{number}Patterns:", db(b"".join(SET)), f"Board{number}PatternsEnd:",
            section("scenery", 0x6000), f"Board{number}Scenery:", db(b"".join(STRIP)),
            f"Board{number}SceneryEnd:"]
    print(f"Crossing {number}: {len(TILE)} + {len(SET)} / {len(STRIP)} tiles and {len(streams)} streams")
    return out


def main(editor):
    assert len(STAGES) == len(NAMES) == len(SCENES)
    read_art(editor)
    glyphs, ids = static_tiles(editor)
    assert len(TILE) <= SHARED_SLOTS
    output = [f"DEF T{name} EQU {n}" for name, n in ids.items()]
    output += [f'CHARMAP "{ch}", {n}' for ch, n in glyphs.items()]
    output += [f"DEF BOARD_COUNT EQU {len(STAGES)}", "DEF FIRST_BOARD EQU 16",
               'SECTION "Crossing tiles", ROMX, BANK[CROSSING_ART], ALIGN[4]',
               'Covers:', db(b"".join(TILE)), 'CoversEnd:',
               'SECTION "Crossing colors", ROMX, BANK[CROSSING_BANK]',
               'Palettes:', db(b"".join(rgb555(c) for colors in INKS for c in colors)),
               'TiaraGem:', db(rgb555(COLORS["Party"][1][0])),
               'IF !DEF(COLLECTION)',
               'UIColors:', db(b"".join(rgb555(c) for row in UI_INKS for c in row)),
               'ActionColors:', db(b"".join(rgb555(c) for c in UI_ACTIONS)), 'ENDC',
               'StageNames:', '    dw ' + ', '.join('BoardName' + str(i) for i in range(len(NAMES)))]
    for i, name in enumerate(NAMES):
        assert len(name) <= 16
        assert i == 0 or len(name) <= 15
        label = name.rjust((17 + len(name)) // 2).ljust(16)
        output.append(f'BoardName{i}: db "{label}", $ff')
    output += ["WarningSets:", "    dw " + ", ".join(f"Warn{n}" for n in range(1, len(NAMES) + 1))]
    for n, (_, lanes) in enumerate(STAGES, 1):
        output.append(f"Warn{n}:")
        count = 0
        for i, lane in enumerate(lanes, 1):
            if not lane or lane[0] not in TRAINS:
                continue
            name, pitch, speed, _ = lane
            ahead = (28 * abs(speed) + 15) // 16
            # The first lit pixel lies at 1 on the left and width−2 on the
            # right. Count backwards from its arrival on the incoming edge.
            phase = hulls(name)[0][1] - 1 if speed > 0 else (1 - 159 - ahead) % pitch
            assert phase + ahead <= pitch, "split wrapping signal interval"
            output.append(db([8 * i + 1, phase, ahead, i * 16 + 28, 8 if speed > 0 else 160]))
            count += 1
        assert count <= 4
        output.append("    db 0")
    output += ["RideSets:", "    dw " + ", ".join(f"Rides{i}" if i in STARTS else "0"
                                                    for i in range(1, len(STAGES) + 1))]
    for number in STARTS:
        output += [f"Rides{number}:", *(db(group) for group in ride_sets(number))]
    for i, spec in enumerate(STAGES, 1):
        output.extend(assemble_board(i, spec, glyphs, ids))
    (BUILD / "crossing.inc").write_text("\n".join(output) + "\n")


if __name__ == "__main__":
    main(sys.argv[1])
