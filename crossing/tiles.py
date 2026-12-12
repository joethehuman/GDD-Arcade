"""Native 2bpp masters and level compiler for Dungeon Crossing.

Each traffic lane is a repeating strip. A single phase picks both its scrolled
image and its contact table. All vehicle and water pixels are background tiles.
The original Aseprite actors, alphabet and ironwork are read without changes.
"""
from pathlib import Path
import subprocess
import sys

from PIL import Image

BUILD = Path("build")
TILE, STRIP = [], []
INKS = [
    # BG: scoreboard, lit arch, claimed arch, local, express, boats, deck, vault
    ("100f25", "38365a", "72edd5", "fff3d6"),
    ("180f24", "733750", "f39b3c", "fff3a0"),
    ("0b182b", "234453", "3aa988", "95fad4"),
    ("111025", "33314b", "db3e58", "fff0b5"),
    ("111025", "32304a", "ea7f36", "fff39e"),
    ("101b3b", "225285", "3fb9b0", "b3ffcf"),
    ("151627", "292f47", "40536a", "8196a8"),
    ("1a102b", "372449", "5d436a", "ac88a3"),
    # OBJ: identical to the campaign coat, crown and feathers ramps
    ("000000", "503030", "b86838", "f8e0a0"),
    ("000000", "503030", "b86838", "f8d048"),
    ("000000", "582050", "c85088", "f8a8c8"),
    ("000000", "101028", "ffd357", "ffffd8"),
    ("000000", "101028", "ff4347", "ffec94"),
    ("000000", "102040", "43aeff", "cdffff"),
    ("000000", "101028", "40dfbe", "bfffe6"),
    ("000000", "541938", "fb678b", "fffdf0"),
]

# Left to right. An additional eight-pixel middle panel makes a long tram.
CART = (
    "000000000000000000000000",
    "000000002222222220000000",
    "000222223333333332220000",
    "002333332000000002332000",
    "002100012033033302032000",
    "002100012033033302032200",
    "002222222000000002222320",
    "022222222222222222223330",
    "022003220032200322223330",
    "022200322003220032222220",
    "022003220032200322200220",
    "022222222222222222222220",
    "003333333333333333333300",
    "000010010000000010010000",
    "111012210111111012210111",
    "000011110000000011110000",
)
PANEL = (
    "00000000", "22222222", "33333333", "00000000",
    "33003300", "33003300", "00000000", "22222222",
    "00322003", "20032200", "00322003", "22222222",
    "33333333", "00000000", "11111111", "00000000",
)
BED = (
    "00000000", "01000010", "01000010", "11111111",
    "01000010", "00000000", "00000000", "00000000",
    "00000000", "00000000", "00000000", "01000010",
    "01000010", "01000010", "11111111", "01000010",
)
WATER = (
    "00000000", "00000000", "11000001", "00111000",
    "00000000", "00000000", "00000110", "00011000",
    "00000000", "00000000", "00000000", "10000001",
    "01110000", "00000000", "00000000", "00000000",
)
# Build a launch of arbitrary length from its prow, deck and reflected prow.
PROW = (
    "00000000", "00002222", "00023333", "00233333",
    "02330000", "02302222", "02302022", "02302222",
    "02302222", "02302022", "02302222", "02330000",
    "00233333", "00022222", "00000111", "00000000",
)
DECK = (
    "00000000", "22222222", "33333333", "33333333",
    "00000000", "22022222", "22022222", "22022222",
    "22022220", "22022222", "22022222", "00000000",
    "33333333", "22222222", "11111111", "00000000",
)
ARCH = (
    "0000023333200000", "0002332222332000",
    "0023200000023200", "0232000000002320",
    "0230000330000320", "0320003333000230",
    "0320033333300230", "0320330330330230",
    "0220000330000220", "0320000330000230",
    "0320000330000230", "0320000330000230",
    "0320000000000230", "0220000000000220",
    "2333333333333332", "1222222222222221",
)
CLAIM = (
    "0000023333200000", "0002332222332000",
    "0023200000023200", "0232000000002320",
    "0230000000000320", "0320000000000230",
    "0320000000000230", "0320000000000230",
    "0220000000000220", "0320000000000230",
    "0320000000000230", "0320000000000230",
    "0320000000000230", "0220222222220220",
    "2333333333333332", "1222222222222221",
)
WALL = (
    "3333333333333333", "2222222022222220",
    "1111112011111120", "1111111011111110",
    "0000000000000000", "2220222222202222",
    "1110211111102111", "1110111111101111",
    "0000000000000000", "2222222022222220",
    "1111112011111120", "1111111011111110",
    "0000000000000000", "1110111111101111",
    "1110111111101111", "0000000000000000",
)
BANK = (
    "3333333333333333", "2220222222202220",
    "1111111111111110", "1111111111111110",
    "1311111111111310", "1011111111111010",
    "1111111111111110", "1111111111111110",
    "1111111111111110", "1111111111111110",
    "1311111111111310", "1011111111111010",
    "1111111111111110", "2222222222222220",
    "1111111111111110", "0000000000000000",
)
STEPS = (
    "00000000", "00033000", "00333300", "03300330",
    "00000000", "00022000", "00222200", "02200220",
)

# Tracks and ferries, from the gate row down. The tuple gives the profile,
# spacing, speed in sixteenths of a pixel/frame and opening phase in pixels.
# A blank row is always a safe stopping place. No random spawns.
STAGES = (
    ((24, 72, 136), (
        ("car", 96, -9, 70), None, ("car", 88, 8, 12), None,
        ("car", 96, -8, 32), ("car", 96, 7, 82),
    )),
    ((40, 88, 136), (
        ("boat40", 80, 9, 20), None, ("train", 80, -14, 51),
        ("car", 72, 12, 3), None, ("train", 88, 12, 66),
    )),
    ((24, 88, 136), (
        ("boat32", 64, -11, 49), ("boat40", 72, 10, 27), None,
        # The single and paired cars share a beat. The opposing train
        # crosses the screen three times for every two cycles of their gaps.
        ("pair", 96, -15, 10), ("train", 64, 15, 45), ("car", 96, -15, 22),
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
    if bank is STRIP and entry in bank:
        return bank.index(entry)
    bank.append(entry)
    assert len(bank) <= 256
    return len(bank) - 1


def block(rows):
    return tuple(add([row[x:x + 8] for row in rows[y:y + 8]]) for y in (0, 8) for x in (0, 8))


def static_tiles(editor):
    base = atlas(editor, "Dungeon-Tiles")
    fittings = atlas(editor, "Rail-Fittings")
    glyphs = dict(zip(" ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789", (add(r) for r in [base[13]] + base[31:67])))
    marks = {
        "/": "00000030/00000300/00000300/00003000/00030000/00300000/00300000/03000000",
        "+": "00000000/00030000/00030000/03333300/00030000/00030000/00000000/00000000",
        "!": "00030000/00030000/00030000/00030000/00030000/00000000/00030000/00000000",
        "@": "03333330/33000033/30333303/30300303/30333303/30300303/33000033/03333330",
        "*": "00033000/00033000/33333333/03333330/00333300/03300330/03000030/00000000",
        "~": "00022000/00233200/02333320/23033032/23033332/23333332/02333320/00222200",
    }
    glyphs.update({c: add(rows.split("/")) for c, rows in marks.items()})
    ids = {"Digit": glyphs["0"], "DonutSide": len(TILE)}
    for t in base[80:104]:
        add(t)
    ids.update(DonutUp=ids["DonutSide"] + 8, DonutDown=ids["DonutSide"] + 16)
    ids["Mongo"] = add(base[142])
    add(base[143])
    ids["Shadow"] = add(("00000000",) * 5 + ("00111100", "01111110", "00000000"))
    ids["Spark"] = add(("00030000", "00030000", "00232000", "33232330",
                         "00232000", "00030000", "00030000", "00000000"))
    ids["Burst"] = add(("22003002", "22233022", "02333320", "23333332",
                         "23333332", "02333320", "22233022", "22003002"))
    ids["Wake"] = add(("00000000", "00002000", "02003300", "03002200",
                        "00200002", "00330003", "00022022", "00000000"))
    ids["Alert"] = add(("00022000", "00233200", "02300320", "23033032",
                         "23033032", "02300320", "00233200", "00022000"))
    ids["Arrow"] = add(STEPS)
    for title, art in (("Bank", BANK), ("Wall", WALL), ("Gate", ARCH), ("Taken", CLAIM)):
        ids[title] = block(art)[0]
    ids["Girder"] = add(fittings[13])
    ids["Cap"] = add(("22222222", "03333330", "00222200", "00000000") + ("00000000",) * 4)
    ids["Sill"] = add(("00000000",) * 4 + ("00000000", "00222200", "03333330", "22222222"))
    return glyphs, ids


def profile(name):
    if name.startswith("boat"):
        size = int(name[4:])
        return [(0, tuple(p + d * (size // 8 - 2) + p[::-1] for p, d in zip(PROW, DECK)))]
    if name == "train":
        return [(0, tuple(row[:8] + panel + row[8:] for row, panel in zip(CART, PANEL)))]
    return [(0, CART), (40, CART)] if name == "pair" else [(0, CART)]


def scrolling(name, period, mirror):
    """Emit two x-phase pages and one 256-byte contact page.

    Contacts use the player's central eight pixels and the flat face of each
    cart. A boat supports the paw line, with two pixels of overlap required
    under both feet. The close-call band lies outside the entire hurt box.
    """
    assert period % 8 == 0 and period <= 96
    boat = name.startswith("boat")
    sprites = profile(name)
    rows = [list(row * (period // 8)) for row in (WATER if boat else BED)]
    for start, art in sprites:
        for y, row in enumerate(art):
            rows[y][start:start + len(row)] = row[::-1] if mirror else row
    data = bytearray()
    for y in (0, 8):
        for phase in range(8):
            for tile in range(32):
                x = phase + 8 * tile
                run = ["".join(row[(x + n) % period] for n in range(8)) for row in rows[y:y + 8]]
                data.append(add([r[::-1] for r in run] if mirror else run, STRIP))
    for x in range(256):
        contact = 0
        for start, art in sprites:
            width = len(art[0])
            dx = (x - start) % period
            if boat:
                if not 3 <= dx <= width - 3:
                    contact = 128
                elif abs(dx - width // 2) <= 5:
                    contact = 1
            else:
                # Occupied columns [1, width-2], paw interval [x-4,x+3].
                gap = min(dx - width - 3, period - dx - 3)
                if gap < 0:
                    contact = 128
                elif gap <= 5:
                    contact |= 1
        data.append(contact)
    assert len(data) == 768
    return data


def stage(stops, lanes, number, glyphs, ids, streams):
    grid, attrs = bytearray(576), bytearray(576)
    grid[:20] = bytes(glyphs[ch] for ch in f"{number}/3 *0000    HI 0000")
    attrs[:20] = bytes([1] * 3 + [0] + [1] + [0] * 8 + [2] * 2 + [0] * 5)
    grid[47:52] = bytes(glyphs[ch] for ch in "~+150")
    attrs[47:52] = bytes([1] * 5)
    lines = [db(stops), db(bytes(8))]  # the gate row never moves
    deck = (6, 6, 7)[number - 1]

    def put(x, y, value, attr):
        grid[y * 32 + x], attrs[y * 32 + x] = value, attr

    def cell(x, y, master, attr):
        for dy in (0, 1):
            for dx in (0, 1):
                put(x + dx, y + dy, ids[master] + dy * 2 + dx, attr)

    for n in range(10):
        goal = 16 * n + 8 in stops
        cell(n * 2, 2, "Gate" if goal else "Wall", 1 if goal else deck)
    for r, lane in enumerate((*lanes, None), 1):
        y = 2 + 2 * r
        if not lane:
            for n in range(10):
                cell(n * 2, y, "Bank", deck if number != 2 or r == 7 else 7)
            for stop in stops:
                # Standing safe banks line up visually with the three arches.
                put(stop // 8 - 1, y, ids["Arrow"], 6 if deck == 6 else 7)
                put(stop // 8, y, ids["Arrow"], 6 if deck == 6 else 7)
            for x in (0, 19):
                put(x, y, ids["Girder"], deck)
                put(x, y + 1, ids["Girder"], deck | 64)
            lines.append(db(bytes(8)))
            continue
        name, period, speed, phase = lane
        assert 0 <= phase < period and 0 < abs(speed) <= 16
        boat = name.startswith("boat")
        mirror = not boat and speed < 0
        attr = (5 if boat else 4 if name in ("train", "pair") else 3) | 8 | (32 if mirror else 0)
        for line in (y, y + 1):
            attrs[line * 32:line * 32 + 20] = bytes([attr]) * 20
        stream = f"Strip_{name}_{period}_{int(mirror)}"
        if stream not in streams:
            streams[stream] = scrolling(name, period, mirror)
        lines.append(f"    db {2 if boat else 1}, {phase}, 0, {speed}, {period}, HIGH({stream}), 0, 0")
    return "\n".join(lines + [db(grid), db(attrs)])


def db(data):
    return "\n".join("    db " + ",".join(f"${n:02x}" for n in data[i:i + 16])
                     for i in range(0, len(data), 16))


def rgb555(hexcode):
    r, g, b = (n >> 3 for n in bytes.fromhex(hexcode))
    return (r | g << 5 | b << 10).to_bytes(2, "little")


def main(editor):
    glyphs, ids = static_tiles(editor)
    streams = {}
    stages = [stage(*spec, n, glyphs, ids, streams) for n, spec in enumerate(STAGES, 1)]
    output = [f"DEF T{name} EQU {n}" for name, n in ids.items()]
    output += [f'CHARMAP "{ch}", {n}' for ch, n in glyphs.items()]
    output += ['IF DEF(ARCADE)', 'SECTION "Crossing tiles", ROMX, BANK[CROSSING_ART]',
               'ELSE', 'SECTION "Crossing art", ROM0', 'ENDC',
               'Covers:', db(b"".join(TILE)), 'CoversEnd:',
               'Scenery:', db(b"".join(STRIP)), 'SceneryEnd:',
               'IF DEF(ARCADE)', 'SECTION "Crossing colors", ROMX, BANK[CROSSING_BANK]', 'ENDC',
               'Palettes:', db(b"".join(rgb555(c) for colors in INKS for c in colors)),
               'IF DEF(ARCADE)', 'SECTION "Crossing stages", ROMX, BANK[CROSSING_ART]', 'ENDC']
    for n, data in enumerate(stages, 1):
        output += [f"Stage{n}:", data]
    output += ['IF DEF(ARCADE)', 'SECTION "Crossing phases", ROMX, BANK[CROSSING_BANK], ALIGN[8]',
               'ELSE', 'SECTION "Crossing phases", ROM0, ALIGN[8]', 'ENDC']
    for name, data in streams.items():
        output += [f"{name}:", db(data)]
    (BUILD / "crossing.inc").write_text("\n".join(output) + "\n")
    print(f"Crossing: {len(TILE)} station/actor tiles, {len(STRIP)} scrolling tiles, {len(streams)} lane templates.")


if __name__ == "__main__":
    main(sys.argv[1])
