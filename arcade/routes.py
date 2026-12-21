"""Three illustrated native maps. One stamp digit is one hardware pixel.

The route is drawn over the scenery. The ROM lights the cleared stretches.
Keep the three rows in path order, alternating direction on each row.
"""

from lettering import Canvas, Page, strip, twinkle, width
from interface import UI_CREAM, UI_GOLD, UI_ICE, UI_NIGHT, UI_RED

NAMES = [
    # One landmark per two rooms. The room order and names live in magic/stages.py.
    (
        "MOON COURT",
        "HIGH KEEP",
        "HATCHERY",
        "SKY MARKET",
        "PLATFORM 83",
        "IRON TANGLE",
        "SAND CASTLE",
        "TROPHY HALL",
        "THE MASQUERADE",
    ),
    (
        "GREEN ROOM",
        "FEEDING TIME",
        "MURDER DOZER",
        "LOADING DOCK",
        "NIGHT SHIFT",
        "THE KEEPER",
        "PEN BREAK",
        "CHAMPIONSHIP",
        "HUNTING GROUNDS",
    ),
    (
        "MONGO'S HATCHERY",
        "FREIGHT LANDING",
        "FLOODED PENS",
        "OVER CITY",
        "PLATFORM 83",
        "IRON TANGLE",
        "GNOME FORTRESS",
        "THE AKULA",
        "RIVER PALACE",
    ),
]
# Each chapter occupies a horizontal band. The middle band runs right to left.
TRACK = [
    ((2, 4), (8, 4), (17, 4), (17, 7), (8, 7), (2, 7), (2, 10), (8, 10), (17, 10)),
    ((3, 4), (9, 4), (16, 4), (16, 7), (9, 7), (3, 7), (3, 10), (9, 10), (16, 10)),
    ((2, 4), (9, 4), (17, 4), (17, 7), (9, 7), (2, 7), (2, 10), (9, 10), (17, 10)),
]
PALETTES = [
    [
        ("16132c", "302452", "554883", "a58edc"),
        ("16132c", "352a61", "806bc3", "ebdfff"),
        ("16132c", "213050", "435382", "f7b75f"),
        ("16132c", "522446", "ab3e6f", "fdab5c"),
    ],
    [
        ("200f26", "421735", "812349", "d65564"),
        ("200f26", "672139", "aa4946", "f1a255"),
        ("200f26", "332143", "654168", "d58080"),
        ("200f26", "512259", "ab396a", "f88881"),
    ],
    [
        ("101c30", "143552", "226282", "54bbbf"),
        ("101c30", "27395a", "b35d56", "ffcd70"),
        ("101c30", "19526d", "3a9cae", "a1ece0"),
        ("101c30", "4a3052", "cb6469", "ffe09a"),
    ],
]

STAR = ".1. 131 .1."
MOON = """
.....33333......
...333333.......
..33333.........
.33333..........
.33332..........
333322..........
333322..........
333322.........2
233332........22
.333332......22.
.2333332222222..
..23333333332...
...223333322....
.....22222......
"""
TOWER = """
.......3........
.......2332.....
.......23.......
......121.......
......122.......
.....12221......
....1122211.....
...112222211....
..12222222221...
....1211121.....
....1213121.....
....1113111.....
.1..1211121..1..
.1111211121111..
..12222122222...
..11211211121...
"""
TOWN = """
...2............
..121.......1...
.12221....111...
..111....11211..
..131....11211..
111111.121111111
1212111111311111
1111111111112111
"""
RAILCAR = """
..222222222222..
.21111111111112.
.12331331331331.
.12331331331331.
.21111111111111.
.22222222222222.
..11........11..
2222222222222222
"""
CURTAIN = """
2212121122112211
2112121121122112
211211121122111.
2121211212111...
21212122111.....
221112211.......
2222211.........
21111...........
311.............
12..............
121.............
1211............
12121...........
121121..........
1211211.........
12111221........
"""
CUP = """
..3333333333..
..3222222221..
33232222222133
2.2322222221.2
2.2322222221.2
.223322222112.
..2122222111..
....122211....
.....1211.....
.....131......
......21......
.....3211.....
....322211....
...33333331...
..1222222211..
..1111111111..
"""


# Half of the high gold domino from the ballroom. Its feathers leave
# the moving crown over the last node unobstructed.
DOMINO = """
....1...........
....22.........1
.....32.......12
......32..1..123
.21....221211232
.2321...12223212
..12332211222233
...1122333211321
....122111222122
.....12100001123
..111.1210000012
...1122221000012
......1222221121
........11122211
...........111..
................
"""


def spires(c):
    # Moon Court above the keep, then the railway and the final stage.
    c.palette(0, 2, 20, 10, 4)
    for x in (0, 32, 112, 144):
        c.palette(x // 8, 2, 2, 2, 5)
        c.stamp(x, 16, TOWER, mirror=x > 80)
    for x in (16, 48, 96, 128):
        c.stamp(x, 24, TOWN, inks="0112")
    c.palette(9, 2, 2, 2, 5)
    c.stamp(72, 16, MOON)
    for x, y in ((13, 35), (93, 40)):
        c.stamp(x, y, STAR)
    for i in range(10):
        x = i * 16
        c.palette(i * 2, 5, 2, 2, 6)
        c.stamp(x, 48, TOWN, inks="0112")
        if i in (0, 1, 4, 8, 9):
            c.stamp(x, 40, TOWN, inks="0111")
    for x in (24, 40, 56):
        c.stamp(x, 48, RAILCAR)
    c.stamp(72, 48, ".22222.. 2111112. 21332112 21332221 21111111 22222222 .11..11. 22222222")
    c.stamp(110, 42, ".12. 1221 1311 1211 .11. .21. .21. .21. .21. .21. .21. .21. .21.")
    for i in range(10):
        x = i * 16
        c.palette(i * 2, 8, 2, 2, 7)
        c.stamp(x, 64, "2222222222222222 1111111111111111 1..............1")
        c.palette(i * 2, 11, 2, 1, 7)
        c.stamp(x, 88, ".22111111111122. .12111111111121. ..111111111111.. ...1111111111...")
    for x in (0, 16, 32, 144):
        c.stamp(x, 64, CURTAIN, mirror=x >= 80)
    c.palette(9, 8, 2, 2, 1)
    c.stamp(73, 64, CUP)
    c.stamp(104, 64, DOMINO)
    c.stamp(120, 64, DOMINO, mirror=True)
    for x, y in ((50, 68), (59, 73), (98, 73)):
        c.stamp(x, y, STAR)


PILLAR = """
.33333333333333.
..211111111112..
...1222222221...
....21111112....
....21211212....
....21211212....
....21211212....
....21211212....
....21211212....
....21211212....
....21211212....
....21111112....
...1222222221...
..212222222212..
.21111111111112.
1222222222222221
"""
FLAMES = (
    """
.........2...... ........22...... .....1..32...... .....212321.....
.....2223321.... ....123233221... ....123333321... .....2333322....
""",
    """
.......1........ .......2........ .......22..1.... .....1232.21....
....1223322..... ....123323221... ....123333321... .....2233322....
""",
    """
......2......... .......1........ ......22........ ......232.1.....
....2123222..... ....12333221.... ....123333321... .....2333322....
""",
    """
..........1..... .........2...... .......122...... ......12321.....
.....2223221.... ....122333221... ....123333321... .....2233322....
""",
)
TORCH = """
......22221.....
....33333333....
.....122221.....
......1221......
.......21.......
.......21.......
......1221......
.......11.......
"""
HELM = """
.2.....33.....2.
.22..322223..22.
.33212213221233.
..333222322233..
...2112232112...
..222222322222..
..231111111132..
..321111111123..
..322331133222..
..221111111122..
..221131131122..
...2112112112...
....21211212....
.....221122.....
.....111111.....
................
"""
SHIELD = """
..333333333333..
..322222222221..
..321112211121..
..321123321121..
..321233332121..
..321123321121..
..321112211121..
..321112211121..
..321111111121..
...3211111121...
...3211111121...
....32111121....
.....321121.....
......3221......
.......21.......
................
"""


# Overgrown arch at the last stop. Echo the arena's carved mask and
# climbing vines. Keep the actual route, lit segments and locks on row 10.
HUNT_ARCH = """
00000000000000000000000000000000
00000122222222222222222222100000
00001232222211221122222222310000
00011222221123333211122222211000
00122221223322222233221222222100
00112211322211221122231122111100
00012101333221111223331012100000
00012100112333333332110012100000
00012100001122222211000012100000
00123210000112222110000123210000
00111110000012332100000111110000
00012100000001111000000012100000
00012100000000000000000012100000
00122210000000000000000122210000
01222221000000000000001222221000
11111111100000000000000111111111
"""
HUNT_FRONDS = """
0221111222211100
1122123332222210
2221222111111221
1321211222232211
1121123211111122
0212211222211021
0111221021122101
0121212112101200
0212101211210100
0112100120100000
0021010110100000
0021010010000000
0010000000000000
0100000000000000
0000000000000000
0000000000000000
"""


def tournament(c):
    c.palette(0, 2, 20, 10, 4)
    for row in range(3):
        y = 16 + 24 * row
        for x in (0, 144):
            c.palette(x // 8, y // 8, 2, 2, 5)
            c.stamp(x, y, PILLAR)
        # Bunting, lit brackets and velvet corners.
        for x in (16, 32, 48, 64, 80, 96, 112, 128):
            c.stamp(
                x, y, "2222222222222222 2111111111111112 1211111111111121 .12211111111221. ...1222222221..."
            )
        for x in (16, 128):
            c.stamp(x, y, CURTAIN, mirror=x > 80)
        for x in (40, 104):
            c.palette(x // 8, y // 8, 2, 2, 5)
            c.stamp(x, y + 8, TORCH)
        for x in (56, 88):
            c.palette(x // 8, y // 8, 2, 2, 7 if row < 2 else 5)
            c.stamp(x, y, (SHIELD, HELM, CUP)[row], mirror=x > 80)
        c.stamp(4, y + 17, STAR)
        c.stamp(153, y + 17, STAR)
    c.palette(13, 8, 7, 2, 2)
    c.palette(15, 8, 3, 2, 5)
    c.stamp(116, 64, HUNT_ARCH)
    c.stamp(104, 64, HUNT_FRONDS)
    c.stamp(144, 64, HUNT_FRONDS, mirror=True)
    for x in range(0, 160, 16):
        c.palette(x // 8, 11, 2, 1, 6)
        c.stamp(x, 88, "1111111111111111 .1..2..2..2..2.. ..11111111111... ...222222222....")


SAIL = """
........3.......
.......23.......
......2231......
.....322331.....
....3322332.....
...333223332....
..33332233332...
.3333222333332..
.1111112111111..
.......2........
122222222222221.
.2111111111121..
..12222222221...
...11111111.....
.....222222.....
..11.....1111...
"""
WAVES = """
.....11...111...
.112211111..11..
................
..........1221..
.11....1111.....
................
....1111......11
................
"""
PIER = """
...22......22...
..2332....2332..
1112211111122111
2222222222222222
1111111111111111
...21......21...
...11......11...
...11......11...
"""


def puddle(c):
    c.palette(0, 2, 20, 10, 4)
    for x in range(0, 160, 16):
        c.stamp(x, 24, TOWN, inks="0112")
        c.stamp(x, 48, PIER)
        c.stamp(x, 64, WAVES, inks="0111")
        c.stamp(x, 72, WAVES, inks="0112")
        c.stamp(x, 88, WAVES)
    c.palette(4, 2, 2, 2, 5)
    c.stamp(
        32,
        16,
        """
    .....333333..... ...3333333333... ..333333333333.. .33333333333333.
    .33333333333333. 3333333333333333 3322222222222233 2222222222222222
    ................ 2222222222222222 ................ .22222222222222.
    ................ ...2222222222... ................ .....222222.....
    """,
    )
    for x in (0, 96, 128):
        c.palette(x // 8, 2, 2, 2, 6)
        c.stamp(x, 16, TOWER)
    for x, y in ((53, 20), (62, 17), (114, 20), (122, 18)):
        c.stamp(x, y, "2...2 .212. ..1..")
    for x in (0, 32, 48, 80, 112, 128, 144):
        c.palette(x // 8, 5, 2, 2, 5)
        c.stamp(x, 40, RAILCAR if 32 <= x < 112 else PIER)
    for x in (0, 40, 96):
        c.palette(x // 8, 8, 2, 2, 7 if x == 40 else 6)
        c.stamp(x, 64, SAIL, mirror=x < 80)
    for x in (27, 64):
        c.stamp(x, 72, "..2.... .232... .2332.. ..2321. ..2111. 1111111")
    # The crown replaces the arch under Fort Freedom's rose window.
    # The lower edges of the towers sit directly in the river.
    c.palette(15, 8, 5, 2, 6)
    c.palette(17, 8, 1, 1, 7)
    c.stamp(120, 64, """
    0000000002000000000000000000000000000000
    0000000002222000000000000000211100000000
    0000000002010000002332000000210100000000
    0000000012100000021221200001210000000000
    0000000123210001222332221012321000000000
    0000001222221012220330222122222100000000
    0000023333333223021221202233333320000000
    0010011222221122111111112212222110000000
    0121121110111222102222012221101111012110
    1222221203032210020000200122030312222221
    2121111203032210120000210122030312112112
    1212211211112210120000210122111121121221
    0121122222222210120000210122222222111110
    1122211101011210120000210121010111122210
    0011111111111111111111111111111111111000
    0000022200002222222222222200002222000000
    """)


LOCK = """
..3333.. .32..23. .31..13. 22222222 22200222 22200222 22222222 .111111.
"""
DIAMOND = """
...33... ..3322.. .33..22. 33.33.22 22.33.21 .22..21. ..2221.. ...11...
"""
CHECK = """
..3333.. .333333. 33333003 30330033 30000332 23003332 .233332. ..2222..
"""
CROWN = """
...33... 2..32..2 32.22.32 23222222 .233322. .111111. .332222. ........
"""


def ambient(p, game):
    if game == 0:
        twinkle(p, [(2, 2), (12, 2), (7, 2), (16, 2)])
    elif game == 1:
        # The torch brackets are fixed. The two banks of flame bend in
        # opposite directions and run two beats apart.
        frames = []
        for i in range(4):
            c = Canvas(32, 8)
            for j in range(2):
                c.stamp(j * 16, 0, FLAMES[(i + 2 * j) % 4], mirror=bool(j))
            frames.append(c.patterns())
        p.animate([(x, y, i) for y in (2, 5, 8) for i, x in enumerate((5, 6, 13, 14))
                   if y != 8 or x < 13], frames)
    else:
        # Reflections below the sails and the palace.
        frames = []
        for i in range(4):
            c = Canvas(32, 8)
            for j in range(4):
                c.stamp(j * 8, 0, " ".join(row[:8] for row in WAVES.split()))
                glint = ("....22..", "...2322.", "..1221..", ".21.....")[(i + j) % 4]
                c.stamp(j * 8, 3, glint)
            frames.append(c.patterns())
        p.animate([(x, 11, i) for i, x in enumerate((0, 5, 12, 18))], frames)


def segment(c, a, b, g):
    """Draw a continuous trail. Return the cells that light up on a clear."""
    x0, y0 = a
    x1, y1 = b
    touched = set()

    def dot(x, y, v):
        cell = (x // 8, y // 8)
        if cell not in touched:
            c.bar(cell[0] * 8, cell[1] * 8, 8, 8, 0)
            c.palette(*cell, 1, 1, 3)
            touched.add(cell)
        c.point(x, y, v)

    if x0 == x1:
        for y in range(y0 * 8 + 8, y1 * 8):
            dot(x0 * 8 + 3, y, 2)
            dot(x0 * 8 + 4, y, 1)
    else:
        if x0 > x1:
            x0, y0, x1, y1 = x1, y1, x0, y0
        span = 8 * (x1 - x0 - 1)
        for t in range(span):
            x = 8 * (x0 + 1) + t
            lift = round(8 * (y1 - y0) * t / (span - 1))
            if g == 2:
                lift += (0, 0, -1, -1, -1, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0)[t % 16]
            y = 8 * y0 + 3 + lift
            dot(x, y, 2 if t % 8 not in (3, 4) else 3)
            dot(x, y + 1, 1)
            if g == 1 and t % 8 in (3, 4):
                dot(x, y - 1, 2)
                dot(x, y + 2, 1)
    return sorted(touched)


def node_table(c, g):
    route = TRACK[g]
    assert len(route) == len(NAMES[g]) == 9
    # Each entry is (offset in plane, run of following path offsets, $ffff).
    words = []
    for j, (x, y) in enumerate(route):
        words.append(32 * y + x)
        if j + 1 < len(route):
            cells = segment(c, (x, y), route[j + 1], g)
            assert not set(cells).intersection(route)
            words.extend(32 * cy + cx for cx, cy in cells)
        words.append(65535)
        c.palette(x, y, 1, 1, 3)
        c.bar(x * 8, y * 8, 8, 8, 0)
        c.stamp(x * 8, y * 8, LOCK)
    return b"".join(v.to_bytes(2, "little") for v in words)


def captions(g):
    for i, name in enumerate(NAMES[g], 1):
        line = Canvas(160, 8)
        label = f"STAGE {i}"
        line.text(8, 1, label, 2, narrow=True)
        w = width(name)
        assert width(label, narrow=True) + 8 <= 52 and w <= 96
        line.text(152 - w, 1, name, 2)
        yield line.patterns()


def map_page(g, title):
    # IDs 0..59 are the two text lines and the controls. Moving the
    # cursor transfers just those patterns and the map's ten central rows.
    name = ("Spires", "Court", "Puddle")[g]
    night = PALETTES[g][0][0]
    p = Page(
        name,
        [
            (UI_NIGHT, UI_RED, UI_ICE, UI_CREAM),  # warnings, names, records
            (UI_NIGHT, "884358", UI_GOLD, UI_CREAM),  # crown, headings, keys
            (night, "276274", "4ac3b2", UI_ICE),
            (night, "393549", "887da0", "c7bad3"),
            *PALETTES[g],
        ],
    )
    p.add(*(bytes(16) for _ in range(60)))
    for expected, icon in enumerate((CHECK, DIAMOND, LOCK, CROWN), 60):
        cell = Canvas(8, 8)
        cell.stamp(0, 0, icon)
        index = p.unique(cell.patterns())
        assert index == expected
    p.palette(0, 0, 20, 2, 1)
    p.text(80, 6, title, 2, center=True, narrow=True)
    for x in (9, 144):
        p.stamp(x, 6, "...2... ...2... ..232.. 2233322 ..232.. ...2... ...2...")
    (spires, tournament, puddle)[g](p)
    nodes = node_table(p, g)
    p.palette(0, 12, 7, 1, 1)
    p.palette(0, 14, 20, 1, 0)
    p.palette(0, 16, 20, 1, 1)
    p.bake()
    ambient(p, g)
    p.ids[12][:] = bytes(range(20))
    p.ids[14][:] = bytes(range(20, 40))
    p.ids[16][:] = bytes(range(40, 60))
    prompts = []
    # Court has one global menu, even before the first clear.
    for action in (("PLAY",) if g == 1 else ("PLAY", "REPLAY")):
        row = Canvas(160, 8)
        row.button(7, 0, "A")
        row.text(18, 1, action, narrow=True)
        if g == 1:
            row.button(44, 0, "START")
            row.text(71, 1, "UPGRADES", narrow=True)
        row.button(117, 0, "B")
        row.text(128, 1, "GAMES", narrow=True)
        prompts.append(row.patterns())

    def record():
        row = Canvas(160, 8)
        row.text(8, 1, "BEST")
        return row.patterns()

    # The first stop shows the scale of the run.
    intro = ("9 STAGES   18 ROOMS", "9 STAGES   4 BOSSES", "9 STAGES   27 GATES")
    notes = [
        strip("SAVE FAILED!", ink=1, top=1),
        strip(intro[g], ink=2, top=1),
        strip("NO SCORE YET", top=1),
        record(),
    ]
    if g == 1:
        # The power and the purse are independent. Share one empty slot
        # and six equipped rows per layout, then patch only the balance.
        powers = ("FAST CAST", "MONGO", "DASH BLAST")
        states = [("NO POWER", "")]
        states += [(power, rank) for power in powers for rank in ("LV1", "MAX")]
        for replay in (False, True):
            for power, rank in states:
                row = Canvas(160, 8)
                row.text(8, 1, power, 3, narrow=True)
                x = 8 + width(power, narrow=True) + 5
                if replay:
                    assert x + width(rank, small=True) <= 77
                    row.text(x, 2, rank, 2, small=True)
                    row.text(80, 2, "BEST", small=True)
                else:
                    assert x + width(rank, narrow=True) <= 88
                    row.text(x, 1, rank, 2, narrow=True)
                    row.text(152 - width("EQUIPPED", narrow=True), 1, "EQUIPPED", 2, narrow=True)
                notes.append(row.patterns())
        assert len(notes) == 18
        spend, left = bytearray(), bytearray()
        for n in range(1, 16):
            label = f"{n} TO SPEND"
            row = Canvas(64, 8)
            row.text(64 - width(label, narrow=True), 1, label, 2, narrow=True)
            spend += row.patterns()
            row = Canvas(24, 8)
            row.text(0, 2, str(n), 2, small=True)
            row.text(4*len(str(n)) + 2, 2, "PT" if n == 1 else "PTS", 2, small=True)
            left += row.patterns()
        p.extras["CourtSpend"] = spend
        p.extras["CourtLeft"] = left
        # Most scores leave space for the full-size legend beside the digits.
        best = Canvas(32, 8)
        best.text(8, 1, "BEST", narrow=True)
        p.extras["CourtBest"] = best.patterns()
    p.extras[name + "Actions"] = b"".join(prompts)
    p.extras[name + "Info"] = b"".join(notes)
    p.extras[name + "Labels"] = b"".join(captions(g))
    p.extras[name + "Nodes"] = nodes
    return p
