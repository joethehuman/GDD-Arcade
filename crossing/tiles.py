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
from royal_inks import DONUT

BUILD = Path("build")
TILE, STRIP, SET = [], [], []
ART, COLORS = {}, {}
# Distances refer to the full cel. Leave a one-pixel margin on the two
# sides of a hazard. The plate or body itself supplies the contact edge.
ACTORS = {
    "Fin": 24, "Crab": 24, "Submarine": 32, "Spume": 16,
    "Pontoon": 40, "Cargo": 40, "Dive": 16, "Landing": 16,
    "Courier": 24, "Coach": 32, "Gondola": 48, "Express": 40,
    "Goblin": 24, "Boar": 24, "Dozer": 32, "Porter": 24,
    "Crates": 40, "Plank": 32, "Wake": 8, "Dust": 24, "Handcar": 24, "Train": 32,
}
SCENERY = {"Hatchery": 192, "Freight": 160, "Pens": 160, "Station": 160,
           "City": 128, "Tangle": 144, "Harbor": 144, "Akula": 128, "Regatta": 112}
ASSETS = ACTORS | SCENERY
RIDES = {"Crates", "Plank", "Gondola", "Pontoon", "Cargo"}
CRATE_INSET = 1  # the square corner lugs support a paw at either end
PAIRS = {"Handpair": ("Handcar", 56), "Herd": ("Boar", 56),
         "Dispatch": ("Courier", 56), "Claws": ("Crab", 56), "School": ("Fin", 56)}
TRAINS = {"Train", "Express"}
CHUNKS = {}
SHARED_SLOTS = 96


def read_art(editor):
    """Export the layered, indexed source cels without resampling them.

    Top and bottom each have four inks on actors, including the backing.
    Index eight is transparent. Static scenery chooses a ramp per cell.
    """
    for name, width in ASSETS.items():
        path = BUILD / f"crossing-{name}.png"
        subprocess.run([editor, "-b", f"crossing/art/{name}.aseprite",
                        "--sheet-type", "horizontal", "--sheet", str(path),
                        "--data", str(path.with_suffix(".json"))], check=True)
        with Image.open(path) as im:
            assert im.mode == "P" and im.height == 16 and im.width % width == 0
            pal = im.getpalette()[:24]
            COLORS[name] = [tuple(bytes(pal[j:j + 3]).hex() for j in range(i, i + 12, 3))
                            for i in (0, 12)]
            cells = im.load()
            if name in SCENERY:
                CHUNKS[name] = [cells[x, 0] // 4 for x in range(0, width, 16)]
                for x in range(width):
                    for y in range(16):
                        assert cells[x, y] // 4 == CHUNKS[name][x // 16]
            else:
                for x in range(im.width):
                    for y in range(16):
                        assert cells[x, y] == 8 or cells[x, y] // 4 == y // 8
            poses = [tuple("".join("." if cells[x, y] == 8 else str(cells[x, y] % 4)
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
    ("000000", "101028", "ff4347", "ffec94"),
    ("000000", "102040", "43aeff", "cdffff"),
    ("000000", "101028", "40dfbe", "bfffe6"),
    ("000000", "ffe573", "160e30", "fffdf0"),
]

TRACK = ("11111111", "01000010") + ("00000000",) * 11 + ("00000000", "01000010", "11111111")
PATH = ("00000000",) * 15 + ("11111111",)
# A few strokes of reflected light, with both paw lines left clear.
# The moving background repeats every eight pixels under a dipping deck.
RIPPLES = {
    "Freight": {5: "01110000", 13: "00000011"},
    "Pens": {4: "00011000", 5: "00100000", 13: "10000001", 14: "01000000"},
    "Harbor": {5: "00001110", 6: "00010000", 14: "11000001"},
    "Akula": {2: "00001000", 7: "11000000", 12: "00000100"},
    "Regatta": {5: "00000100", 6: "00001110", 7: "00000100", 14: "11000000"},
}

# The bright band reaches the full gate width. The arch goes dim and
# picks up a cool sill when Mongo occupies the opening.
ARCH = (
    "0000123333210000", "0002332222332000",
    "0023211111123200", "0232000000002320",
    "1320000330000231", "2310003333000132",
    "2310033333300132", "1310330330330131",
    "1210300330030121", "2310000330000132",
    "2310000330000132", "2310000330000132",
    "2321000000001232", "1322111111112231",
    "2333333333333332", "1222222222222221",
)
CLAIM = (
    "0000122222210000", "0002211111122000",
    "0021100330011200", "0211000000001120",
    "1210000000000121", "1210000000000121",
    "1210000000000121", "1320000000000231",
    "1210000000000121", "1210000000000121",
    "1210000000000121", "1210000000000121",
    "1221000000001221", "1122222222222211",
    "2222333333332222", "1111222222221111",
)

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
    ("Hatchery", {0: "600110B106", 2: "543A472A48", 4: "84724A3945", 7: "549A427345"}),
    ("Freight",  {0: "0312101203", 2: "7458656457", 5: "7656458457", 7: "7458656459"}),
    ("Pens",     {0: "0302101300", 3: "7546956457", 7: "7568459457"}),
    ("City",     {0: "0122010201", 2: "7546354567", 4: "3564756533", 7: "7546354573"}),
    ("Station",  {0: "1100197001", 1: "5423488245", 4: "5488432345", 7: "5432482845"}),
    ("Tangle",   {0: "0103200102", 4: "7654856457", 7: "7456456857"}),
    ("Harbor",   {0: "3012201023", 3: "7546584587", 5: "7584568547", 7: "7546584587"}),
    ("Akula",    {0: "3102010103", 4: "7654546457", 7: "7456544657"}),
    ("Regatta",  {0: "3010200130", 4: "6544454456", 7: "6544454456"}),
)

# The solid edge always stays mint. Change the water and the middle
# tones with the light on the adjoining bank, away from the paw sight.
REFLECTIONS = {
    "Freight": ("12213c", "214566", "35aaa8", "b0ffe1"),
    "Pens": ("0a2035", "174060", "329d9b", "adffd4"),
    "Harbor": ("0b2537", "1b4965", "36b6b2", "c7ffdc"),
    "Akula": ("081832", "173960", "289cad", "94ffe1"),
    "Regatta": ("171634", "32305e", "3db0ac", "b6ffd0"),
}

# Gates and six lanes from the top. Positive speeds move right in sixteenths
# of a pixel per tick. A blank row always represents a safe bank.
NAMES = ("MONGO'S HATCHERY", "FREIGHT LANDING", "FLOODED PENS",
         "OVER CITY", "PLATFORM 83", "IRON TANGLE",
         "GNOME FORTRESS", "THE AKULA", "ROYAL REGATTA")
STAGES = (
    ((24, 72, 136), (
        ("Goblin", 96, -9, 70), None, ("Boar", 88, 8, 12), None,
        ("Goblin", 96, -8, 32), ("Goblin", 96, 7, 82),
    )),
    ((40, 88, 136), (
        ("Crates", 80, 9, 20), None, ("Dozer", 80, -14, 51),
        ("Porter", 72, 12, 3), None, ("Dozer", 88, 12, 66),
    )),
    ((24, 88, 136), (
        ("Plank", 64, -11, 49), ("Crates", 72, 10, 27), None,
        # Bring each boar four pixels toward the pair's center. Their
        # pace and phase relative to the other two lanes stay intact.
        ("Herd", 96, -15, 6), ("Dozer", 64, 15, 45), ("Boar", 96, -15, 22),
    )),
    ((24, 88, 120), (
        ("Gondola", 88, -10, 20), None, ("Dispatch", 96, 11, 56), None,
        ("Coach", 88, -12, 70), ("Courier", 80, 11, 24),
    )),
    ((24, 72, 136), (
        None, ("Handpair", 96, 11, 58), ("Train", 96, -16, 25), None,
        ("Train", 88, 15, 66), ("Handcar", 80, -13, 20),
    )),
    ((40, 88, 136), (
        ("Handcar", 96, 16, 44), ("Train", 72, -16, 52), ("Express", 96, 16, 32),
        None, ("Handpair", 96, -16, 4), ("Train", 88, 11, 48),
    )),
    ((24, 72, 120), (
        ("Pontoon", 72, -11, 29), ("Crates", 80, 11, 4), None,
        ("Pontoon", 80, -9, 35), None, ("Crab", 80, 12, 62),
    )),
    ((40, 72, 136), (
        ("Cargo", 80, 10, 26), ("Plank", 64, -12, 41), ("Pontoon", 80, 11, 8),
        None, ("Submarine", 80, 16, 22), ("School", 96, -10, 88),
    )),
    ((24, 88, 136), (
        ("Plank", 72, -13, 38), ("Pontoon", 72, 11, 22), ("Cargo", 80, -12, 56),
        None, ("Submarine", 88, -11, 9), ("Claws", 96, 16, 44),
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
        "@": "03333330/33000033/30333303/30300303/30333303/30300303/33000033/03333330",
        "*": "00033000/00033000/33333333/03333330/00333300/03300330/03000030/00000000",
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
    for title, art in (("Gate", ARCH), ("Taken", CLAIM)):
        ids[title] = block(art)[0]
    ids["Cap"] = add(("22222222", "03333330", "00222200", "00000000") + ("00000000",) * 4)
    ids["Sill"] = add(("00000000",) * 4 + ("00000000", "00222200", "03333330", "22222222"))
    ids["Spawn"] = block(ART["Landing"][0])[0]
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
        if name == "Handpair":
            joint = (("..........",) * 9 + ("1331..1331", "2332222332", "1221111221")
                     + ("..........",) * 4)
        else:
            seam = "Spume" if name in ("Claws", "School") else "Dust"
            bridge = profile(seam, shift)
            n = (ACTORS[seam] - (width - 2 * ACTORS[actor] + 2)) // 2
            joint = [row[n:-n] for row in bridge]
            # Keep the dust and spray moving below the coupling. At no
            # point in either stride should the center read as open ground.
            if name in ("Herd", "Dispatch"):
                joint[7:11] = ("11......11", "2211111122", "3322332233", "1222112221")
            else:
                joint[8:12] = ("..23...23.", ".233212332", "2322233222", "2212222122")
        halves = [row[:-1] + link + row[1:] for row, link in zip(body, joint)]
        # A raised tail or a lifted foot used to open a one-pixel seam.
        # Let the inner crest meet the haunch or the toe in every stride.
        x = width - ACTORS[actor] + 1
        for y in {"Herd": (7, 8), "Claws": (10, 11)}.get(name, ()):
            halves[y] = halves[y][:x] + "2" + halves[y][x + 1:]
        return tuple(halves)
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
    if name in PAIRS:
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
        assert not pending, (name, "disconnected pair")


def scrolling(name, period, mirror, source):
    """Compile two phase pages of patterns and a contact page.

    A full stride is eight pixels of motion. A vertical pair of BG tiles
    shows one gait pose at a time. Flip directional art in hardware to let
    opposite lanes reuse exactly the same pattern slots.
    """
    assert period % 8 == 0 and period <= 96
    boat = name in RIDES
    inset = CRATE_INSET if name == "Crates" else 2
    width = hulls(name)[0][1]
    ground = TRACK if name in TRAINS or base_actor(name) == "Handcar" else PATH
    if name == "Gondola":
        ground = ("11111111",) + ("00000000",) * 15
    elif boat:
        ground = tuple(RIPPLES[source].get(y, "00000000") for y in range(16))
    elif base_actor(name) in ("Crab", "Submarine", "Fin"):
        ground = ("00000000",) * 15 + ("11000111",)
    pages = []
    for phase in range(8):
        rows = [list((row[::-1] if mirror else row) * (period // 8)) for row in ground]
        body = profile(name, phase if mirror else -phase)
        for y, row in enumerate(body):
            assert len(row) == width
            for dx, value in enumerate(row[::-1] if mirror else row):
                if value != ".":
                    rows[y][dx] = value
        if boat and name != "Gondola":
            leftward = name == "Plank" or mirror
            wake = profile("Wake", phase if leftward else -phase)
            offset = width if leftward else period - ACTORS["Wake"]
            for y, row in enumerate(wake):
                for dx, value in enumerate(row if leftward else row[::-1]):
                    if value != ".":
                        rows[y][offset + dx] = value
        check_span(name, body, inset)
        pages.append(rows)
    halves = []
    for y in (0, 8):
        tiles = []
        for phase, rows in enumerate(pages):
            for tile in range(32):
                x = phase + 8 * tile
                run = ["".join(row[(x + n) % period] for n in range(8)) for row in rows[y:y + 8]]
                tiles.append(pattern([r[::-1] for r in run] if mirror else run))
        halves.append(tiles)
    contact = bytearray()
    for x in range(256):
        dx = x % period
        if boat:
            # Both central paw pixels must touch the solid lip at y = 3.
            on_lip = inset <= dx - 1 and dx < width - inset
            value = int(abs(dx - width // 2) <= 5) if on_lip else 128
        else:
            # Occupied columns [1, width-2], paw interval [x-4,x+3].
            gap = min(dx - width - 3, period - dx - 3)
            value = 128 if gap < 0 else int(gap <= 5)
        contact.append(value)
    return halves, contact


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
    for name, (halves, contact) in profiles.items():
        index, attrs = bytearray(), []
        for tiles in halves:
            bank = mask & 1
            attrs.append(bank * 8)
            patterns = STRIP if bank else SET
            for value in tiles:
                if value not in patterns:
                    patterns.append(value)
                index.append(patterns.index(value) + (0 if bank else SHARED_SLOTS))
            mask >>= 1
        assert len(index) == 512 and len(contact) == 256
        yield name, index + contact, attrs


def stage(stops, lanes, number, glyphs, ids, streams):
    for name, effect in EFFECTS.items():
        slot = SHARED_SLOTS + add(effect, SET)
        assert ids[name] == slot
    grid, attrs = bytearray(576), bytearray(576)
    grid[:20] = bytes(glyphs[ch] for ch in f"{number}/{len(STAGES)}*0000000HI0000000")
    attrs[:20] = bytes([1] * 4 + [0] * 7 + [2] * 9)
    grid[47:52] = bytes(glyphs[ch] for ch in "~+150")
    attrs[47:52] = bytes([1] * 5)
    source, stamps = SCENES[number - 1]
    colors = list(COLORS[source])
    profiles, labels = {}, {}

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
                attr = 3 + CHUNKS[source][which] + (32 if mirror else 0)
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
        y = 2 + r * 2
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
            assert 0 <= phase < period and 0 < abs(speed) <= 16
            mirror = name not in ("Gondola", "Plank") and speed < 0
            label = f"Strip{number}_{name}_{period}_{int(mirror)}"
            labels[r] = label, mirror
            if label not in profiles:
                profiles[label] = scrolling(name, period, mirror, source)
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
            if ramp not in colors:
                colors.append(ramp)
            attr = 3 + colors.index(ramp) | banks[label][half] | (32 if mirror else 0)
            start = (2 + 2 * r + half) * 32
            attrs[start:start + 20] = bytes([attr]) * 20
        kind = 2 if name in RIDES else 1
        page = list(streams).index(label)
        lines.append(f"    db {kind}, {phase}, 0, {speed}, {period}, HIGH({label}), 0, HIGH(wContacts) + {page}")
    lines.append(db(bytes(8)))  # The spawn row is always safe.
    assert len(colors) <= 5, (source, colors)
    if source in REFLECTIONS:
        colors[colors.index(COLORS["Crates"][0])] = REFLECTIONS[source]
    if source == "Freight":
        # Shared by the porter's headlamp and the stationary gantries.
        colors[1] = ("151529", "543245", "c56b39", "ffd989")
    if source == "Tangle":
        colors[colors.index(COLORS["Train"][1])] = ("0e1422", "3b4550", "e7484b", "ffd07e")
        colors[colors.index(COLORS["Train"][0])] = ("0e1422", "85294b", "f54750", "fff3b4")
        colors[colors.index(COLORS["Express"][0])] = ("0e1422", "68403a", "ee852f", "ffdb85")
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
    for stream in streams.values():
        out.append(db(stream[512:]))
    out += [section("palette and map", 0x4500),
            db(b"".join(rgb555(c) for ramp in colors for c in ramp)),
            f"Stage{number}:", data, section("phases", 0x4a00)]
    for name, stream in streams.items():
        out += [name + ":", db(stream[:512])]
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
            output.append(db([8 * i + 1, phase, ahead, i * 16 + 36, 8 if speed > 0 else 160]))
            count += 1
        assert count <= 4
        output.append("    db 0")
    for i, spec in enumerate(STAGES, 1):
        output.extend(assemble_board(i, spec, glyphs, ids))
    (BUILD / "crossing.inc").write_text("\n".join(output) + "\n")


if __name__ == "__main__":
    main(sys.argv[1])
