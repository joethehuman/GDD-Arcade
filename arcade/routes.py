"""Three illustrated native maps. One stamp digit is one hardware pixel.

The route is drawn over the scenery. The ROM lights the cleared stretches.
Keep the three rows in path order, alternating direction on each row.
"""

from lettering import Canvas, Page, strip, twinkle, width

NAMES = [
    (
        "MOON COURT",
        "FURNACE",
        "HIGH KEEP",
        "FEED RUN",
        "OPEN CAGES",
        "HATCHERY",
        "BELL TOWER",
        "SKY MARKET",
        "ROOFTOPS",
        "PLATFORM 83",
        "TRANSFER",
        "IRON TANGLE",
        "SAND CASTLE",
        "WATCHTOWER",
        "HUMP TOWN",
        "TROPHY HALL",
        "BACKSTAGE",
        "BEST IN SHOW",
    ),
    (
        "GREEN ROOM",
        "FEEDING TIME",
        "MURDER DOZER",
        "LOADING DOCK",
        "NIGHT SHIFT",
        "THE KEEPER",
        "PEN BREAK",
        "LAST CALL",
        "CHAMPIONSHIP",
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
        "ROYAL REGATTA",
    ),
]
# Each chapter occupies a horizontal band. The middle band runs right to left.
TRACK = [
    (
        (2, 4),
        (5, 4),
        (8, 4),
        (11, 4),
        (14, 4),
        (17, 4),
        (17, 7),
        (14, 7),
        (11, 7),
        (8, 7),
        (5, 7),
        (2, 7),
        (2, 10),
        (5, 10),
        (8, 10),
        (11, 10),
        (14, 10),
        (17, 10),
    ),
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
    for x in (0, 16, 32, 112, 128, 144):
        c.stamp(x, 64, CURTAIN, mirror=x >= 80)
    c.palette(9, 8, 2, 2, 1)
    c.stamp(73, 64, CUP)
    for x in (50, 59, 98, 107):
        c.stamp(x, 68 if x in (50, 107) else 73, STAR)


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


def regatta(c):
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
    for x in (0, 40, 96, 144):
        c.palette(x // 8, 8, 2, 2, 7 if x in (40, 144) else 6)
        c.stamp(x, 64, SAIL, mirror=x < 80)
    for x in (27, 64, 120):
        c.stamp(x, 72, "..2.... .232... .2332.. ..2321. ..2111. 1111111")


LOCK = """
..3333.. .32..23. .31..13. 22222222 22200222 22200222 22222222 .111111.
"""
DIAMOND = """
...33... ..3322.. .33..22. 33.33.22 22.33.21 .22..21. ..2221.. ...11...
"""
CHECK = """
..3333.. .333333. 33333003 30330033 30000332 23003332 .233332. ..2222..
"""
SAVED = """
.333333. .32232.. .3222... .33333.. .3...... .3...... .3...... 131.....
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
        p.animate([(x, y, i) for y in (2, 5, 8) for i, x in enumerate((5, 6, 13, 14))], frames)
    else:
        # A short reflection below each sail. Leave the chart itself still.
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


def legend(p, g, done):
    c = Canvas(160, 8)
    if done:
        label = ("ALL 18 ROOMS CLEARED", "ALL 9 WAVES CLEARED", "ALL 9 BOARDS CLEARED")[g]
        c.text(80, 0, label, 3, center=True)
        for x in (6, 147):
            c.stamp(x, 1, "..3.. .333. 33233 .333. ..3..")
    else:
        for x, icon, label in ((1, CHECK, "DONE"), (7, DIAMOND, "NEXT"), (13, LOCK, "LOCKED")):
            c.stamp(x * 8, 0, icon)
            c.text(8 * x + 11, 0, label, 2, narrow=True)
    return bytes(p.unique(c.tile(x, 0)) for x in range(20))


def captions(g, unit):
    for i, name in enumerate(NAMES[g], 1):
        line = Canvas(160, 8)
        label = f"{unit} {i:02}/{len(NAMES[g]):02}"
        line.text(3, 0, label, narrow=True)
        w = width(name, narrow=True)
        assert width(label, narrow=True) + 3 <= 64 and w <= 92
        line.text(156 - w, 0, name, narrow=True)
        yield line.patterns()


def map_page(g, title, unit, base):
    # IDs 0..59 are the two text lines and the controls. Moving the
    # cursor transfers just those patterns and the map's ten central rows.
    name = ("Spires", "Court", "Regatta")[g]
    night = PALETTES[g][0][0]
    p = Page(
        name,
        [
            base[0],
            base[1],
            (night, "276274", "4ac3b2", "9fffd9"),
            (night, "393549", "887da0", "c7bad3"),
            *PALETTES[g],
        ],
    )
    p.add(*(bytes(16) for _ in range(60)))
    for expected, icon in enumerate((CHECK, DIAMOND, LOCK, CROWN, SAVED), 60):
        cell = Canvas(8, 8)
        cell.stamp(0, 0, icon)
        index = p.unique(cell.patterns())
        assert index == expected
    p.palette(0, 0, 20, 2, 1)
    p.text(80, 4, title, center=True, narrow=True)
    for flip in (False, True):
        p.stamp(
            144 if flip else 4,
            5,
            ".......2.... ......23.... 12222233221. ......23.... .......2....",
            mirror=flip,
        )
    p.bar(0, 14, 160, 1, 1)
    (spires, tournament, regatta)[g](p)
    nodes = node_table(p, g)
    p.palette(0, 12, 8, 1, 2)
    p.palette(0, 13, 20, 1, 0)
    p.palette(0, 15, 20, 1, 1)
    p.bar(4, 131, 152, 1, 1)
    p.palette(0, 17, 20, 1, 0)
    p.palette(1, 17, 1, 1, 2)
    p.palette(7, 17, 1, 1, 1)
    p.palette(13, 17, 1, 1, 3)
    p.bake()
    ambient(p, g)
    p.ids[12][:] = bytes(range(20))
    p.ids[13][:] = bytes(range(20, 40))
    p.ids[15][:] = bytes(range(40, 60))
    prompts = []
    # CaptionText uses indices 0/1 for normal or special entry, followed
    # by the replay variants and a pending power on Court only.
    actions = (("PLAY", "REPLAY"),
               ("PLAY", "PLAY", "REPLAY", "REPLAY", "PICK"),
               ("PLAY", "RESUME", "REPLAY"))[g]
    for index, action in enumerate(actions):
        row = Canvas(160, 8)
        row.button(5, 0, "A")
        row.text(16, 0, action, narrow=True)
        if g == 1 and index in (1, 3, 4):
            row.button(51, 0, "START")
            row.text(78, 0, "POWERS", narrow=True)
        row.button(120, 0, "B")
        row.text(131, 0, "BACK")
        prompts.append(row.patterns())

    def record(gates=0):
        row = Canvas(160, 8)
        if gates:
            row.text(3, 1, f"{gates}/3 SAVED", 2, narrow=True)
        else:
            row.text(3, 1, ("ROOM", "WAVE", "BOARD")[g] + " BEST", 2)
        if gates:
            row.text(65, 1, "BEST", 2)
        return row.patterns()

    notes = [
        strip("SAVE FAILED!", ink=3, top=1),
        strip(("SAVES AFTER EACH ROOM", "SAVES AFTER EACH WAVE", "SAVES AT EACH GATE")[g], ink=2, top=1),
        strip("NO SCORE YET", ink=2, top=1),
        record(),
    ]
    if g == 1:
        notes.append(strip("POWER READY TO PICK", ink=2, top=1))
    if g == 2:
        notes.extend(strip(f"{i}/3 GATES SAVED", ink=2, top=1) for i in (1, 2))
        notes.extend(record(i) for i in (1, 2))
    p.extras[name + "Actions"] = b"".join(prompts)
    p.extras[name + "Info"] = b"".join(notes)
    p.extras[name + "Labels"] = b"".join(captions(g, unit))
    p.extras[name + "Nodes"] = nodes
    # On the first visit there are no checks yet. Give the controls
    # right here, without adding a separate launch decision.
    controls = Canvas(160, 8)
    controls.text(5, 0, "IN GAME", narrow=True)
    if g == 2:
        controls.stamp(57, 0, "...33... ...33... ...33... 33322333 33322333 ...33... ...33... ...33...")
        controls.text(69, 0, "HOP TO GOLD", narrow=True)
    else:
        for x, key, action in ((55, "A", ("JUMP", "DASH")[g]), (105, "B", ("TRAP", "NOVA")[g])):
            controls.button(x, 0, key)
            controls.text(x + 11, 0, action, narrow=True)
    def ids(row):
        return bytes(p.unique(row.tile(x, 0)) for x in range(20))
    key = legend(p, g, False) + legend(p, g, True) + ids(controls)
    if g == 2:
        for done in (False, True):
            row = Canvas(160, 8)
            row.stamp(6, 0, SAVED)
            row.text(17, 0, "SAVED", narrow=True)
            row.stamp(57, 0, CHECK)
            row.text(68, 0, "DONE", narrow=True)
            if done:
                row.text(106, 0, "ALL CLEAR", narrow=True)
            else:
                row.stamp(106, 0, DIAMOND)
                row.text(117, 0, "NEXT", narrow=True)
            key += ids(row)
    p.extras[name + "Legend"] = key
    return p
