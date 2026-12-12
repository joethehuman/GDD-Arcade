"""Nine prizes, one pixel per character. Their order follows CountAwards.
The case and the close-up both use the same master. Only cleared stages
count toward the medals. No extra bits are needed in a cartridge save.
"""

from lettering import Canvas, Page, strip, twinkle
from routes import CHECK, CUP, CURTAIN, LOCK, SAIL, STAR

# Title, goal, two lines from Donut after unlocking, palette.
AWARDS = [
    ("SPELLBOUND", "CLEAR ROOM 03", "I DID THE MAGIC.", "YOU PUSHED A BUTTON.", 5),
    ("DOZER DODGER", "BEAT THE MURDER DOZER", "THAT THING NEARLY", "TOUCHED MY TAIL.", 7),
    ("MONGO APPROVES", "CLEAR BOARD 03", "MONGO ATE THE RIBBON.", "THAT MEANS YES.", 4),
    ("TRIPLE THREAT", "CLEAR 1 IN EACH GAME", "THREE GAMES.", "ONE LEADING LADY.", 6),
    ("HALFWAY TO ROYALTY", "CLEAR 18 STAGES", "HALFWAY? I WAS BORN", "ROYAL, CARL.", 1),
    ("BEST IN SHOW", "CLEAR ALL 18 ROOMS", "THE JUDGES HAVE", "EXCELLENT TASTE.", 5),
    ("LONG LIVE THE QUEEN", "SURVIVE ALL 9 WAVES", "COURT IS ADJOURNED.", "BRING ME A PILLOW.", 4),
    ("PUDDLE QUEEN", "CLEAR ALL 9 BOARDS", "TWENTY-SEVEN GATES.", "ONE WET PAW.", 6),
    ("GRAND CHAMPION", "CLEAR ALL 36 STAGES", "WHO GETS THE CROWN?", "JESSIE, OBVIOUSLY!", 1),
]

WAND = """
..........3.....
....2....232....
...232...232....
....2...23332...
......233333332.
.......233332...
..2.....23332...
.232....13212...
..2....321......
......321....2..
.....321....232.
....321......2..
...321..........
..321...........
.231............
.11.............
"""
DOZER = """
...332222.......
...211111.......
..22133121......
..21233111.3....
.232222222322...
.211311111322...
.222222221232..3
.11111111.121.32
.233332212.21322
3211111222121321
2122321122111311
2133123121211311
2122221122111321
.211112221..1322
..222221.....233
................
"""
MONGO = """
........32......
......3.2332....
......232222....
.......2231332..
.......22233333.
......222211111.
.....22223......
.....222333.....
1...222221......
21.222221.......
.22221221.......
..221..21.......
...21...2.......
...21...21......
...332..233.....
................
"""
TRIO = """
.......33.......
......3232......
.....322132.....
.....321112.....
......2211......
.......21.......
................
...33......33...
..3232....3232..
.322132..322132.
.321112..321112.
..2211....2211..
...21......21...
......3223......
.......22.......
................
"""
GLASS = """
..333333333332..
..122222222211..
...31......11...
...3122222211...
...2322222221...
....23222221....
.....231221.....
......2121......
......2131......
.....21..31.....
....21.22.31....
...31.2332.21...
...3123333211...
...3233333221...
..333333333332..
..122222222211..
"""
ROSETTE = """
......3223......
....33222232....
...3233333321...
..323222222321..
..323223322321..
..323233332321..
..323223322321..
...3233333321...
....23222221....
....32211221....
...3222112221...
...3221..1221...
..32221..12221..
..3211....1121..
..21........11..
................
"""
DIADEM = """
.......33.......
......3221......
.......21.......
..3....32....3..
3.2...2332...2.3
32.2.233332.2.22
23.2222112222.22
2322221331222221
.23222133122221.
.23222211222221.
.12222222222211.
..333333333332..
..221221122122..
..333333333332..
...1111111111...
................
"""
LAUREL = """
...........3....
..........23....
..........22....
..........21....
.......2..2..22.
.......32.1.23..
.......321.23...
........2122....
.........21.....
.....2...22.233.
.....32..21232..
......32.2221...
......22122.....
.......122......
........22..223.
....32..212332..
....232.22321...
.....232221.....
......122.......
.......21..223..
..33..2233321...
..232122211.....
...23221........
....221..223....
....1223321.....
.2..22211.......
.32221..........
..22233321......
..211111........
.21.............
21..............
1...............
"""


def cast(c, atlas, x, y, first, side=2, zoom=1):
    for dy in range(side * 8):
        for dx in range(side * 8):
            cell = first + side * (dy // 8) + dx // 8
            val = atlas.getpixel((cell % 16 * 8 + dx % 8, cell // 16 * 8 + dy % 8)) // 85
            if val:
                c.bar(x + dx * zoom, y + dy * zoom, zoom, zoom, val)


def masters():
    for i, stamp in enumerate((WAND, DOZER, MONGO, TRIO, GLASS, ROSETTE, DIADEM, SAIL, CUP)):
        c = Canvas(16, 16)
        c.stamp(1 if i == 8 else 0, 0, stamp)
        yield c


def frame(p):
    for flip, x in ((False, 0), (True, 152)):
        p.stamp(x, 4, "...2.... ..232... .23322.. ..232... ...2....", mirror=flip)
    p.bar(4, 14, 152, 1, 1)
    p.palette(0, 0, 20, 2, 1)


def digits(p):
    p.constants[p.name + "Digits"] = len(p.slots)
    for n in range(10):
        p.add(strip(str(n), 1))


def gallery(base):
    p = Page("Gallery", base)
    p.add(*(bytes(16) for _ in range(40)))
    frame(p)
    p.text(80, 4, "DONUT'S TROPHY ROOM", center=True)
    p.palette(0, 2, 20, 1, 2)
    p.text(18, 16, "/9 EARNED")
    p.text(97, 16, "/36 STAGES", narrow=True)
    # Two columns of carved stone flank three tiers of trophy stands.
    for flip, x in ((False, 0), (True, 152)):
        p.palette(x // 8, 3, 1, 9, 3)
        for y in (24, 48, 72):
            p.stamp(
                x,
                y,
                """
            .222222. ..1111.. ..2121.. ..2121.. ..2121.. ..2121.. ..2121.. ..2121..
            ..2121.. ..2121.. ..2121.. ..2121.. ..2121.. ..2121.. ..2121.. ..2121..
            ..2121.. ..2121.. ..2121.. ..2121.. ..2121.. .211112. .222222. .111111.
            """,
                mirror=flip,
            )
    art = list(masters())
    enlarged = bytearray()
    for i, c in enumerate(art):
        x = 24 + i % 3 * 48
        y = 24 + i // 3 * 24
        p.palette(x // 8 - 2, y // 8, 6, 3, 3)
        big = Canvas(32, 32)
        for dy, row in enumerate(c.rows):
            for dx, val in enumerate(row):
                p.point(x + dx, y + dy, val)
                big.bar(2 * dx, 2 * dy, 2, 2, val)
        enlarged.extend(big.patterns())
        for flip, left in ((False, x - 16), (True, x + 16)):
            p.stamp(
                left,
                y,
                """
            ................ .......222222... ......23........ .....22.........
            .....2.......... .....2....2..... ....21...232.... ....32....2.....
            ....21.......... .....2.......... .....2.......... .....22.........
            ......23........ .......222222... ................ ................
            """,
                mirror=flip,
            )
        p.stamp(
            x - 8,
            y + 16,
            """
        ..2333333333333333333333333332..
        .122222222222222222222222222221.
        ...11111111111111111111111111...
        ....222211111111111111112222....
        ......11111111111111111111......
        ................................
        ................................
        ................................
        """,
        )
    p.palette(0, 12, 20, 1, 1)
    p.palette(0, 15, 20, 1, 2)
    p.bar(5, 129, 150, 1, 1)
    p.palette(0, 16, 20, 2, 1)
    p.stamp(6, 133, "...22... ...22... ...22... 22211222 22211222 ...22... ...22... ...22...")
    p.text(18, 134, "MOVE", narrow=True)
    p.button(59, 133, "A")
    p.text(71, 134, "VIEW", narrow=True)
    p.button(112, 133, "B")
    p.text(124, 134, "BACK", narrow=True)
    p.bake()
    p.ids[12][:] = bytes(range(20))
    p.ids[13][:] = bytes(range(20, 40))
    digits(p)
    states = []
    for symbol, text in ((LOCK, "LOCKED"), (CHECK, "EARNED")):
        label = Canvas(80, 8)
        label.stamp(16, 0, symbol)
        label.text(28, 0, text)
        states.extend(p.unique(label.tile(x, 0)) for x in range(10))
    p.extras["GalleryStates"] = bytes(states)
    p.extras["PrizeColorsById"] = bytes(a[4] for a in AWARDS)
    p.extras["TrophyWords"] = b"".join(strip(a[0]) + strip(a[1], ink=2, top=1) for a in AWARDS)
    p.extras["BigPrizes"] = enlarged
    return p


def inspection(base, atlas):
    p = Page("Prize", base)
    p.add(*(bytes(16) for _ in range(96)))
    frame(p)
    p.palette(0, 2, 20, 7, 1)
    for flip in (False, True):
        x = 0 if not flip else 144
        p.palette(x // 8, 2, 2, 7, 4)
        for yy in range(16, 57, 8):
            p.stamp(x, yy, "2112211121121121 " * 8, mirror=flip)
        p.stamp(x, 16, CURTAIN, mirror=flip)
        p.stamp(x, 56, CURTAIN, mirror=flip)
        p.stamp(96 if flip else 48, 26, LAUREL, mirror=not flip)
    for x, y in ((35, 24), (118, 34), (102, 17), (25, 39), (124, 20), (46, 33), (62, 18), (133, 45)):
        p.stamp(x, y, STAR)
    p.palette(4, 6, 2, 2, 7)
    cast(p, atlas, 32, 48, 96)
    p.palette(14, 7, 1, 1, 4)
    cast(p, atlas, 112, 56, 142, 1)
    for x, y, w, v in (
        (64, 57, 32, 3),
        (60, 58, 40, 2),
        (62, 59, 36, 1),
        (64, 60, 32, 1),
        (60, 61, 40, 2),
        (56, 62, 48, 2),
        (16, 64, 128, 1),
        (18, 65, 124, 2),
    ):
        p.bar(x, y, w, 1, v)
    p.palette(0, 9, 20, 1, 1)
    p.bar(18, 92, 124, 1, 1)
    p.palette(0, 12, 20, 3, 2)
    p.bar(4, 121, 152, 1, 1)
    p.palette(0, 16, 20, 1, 1)
    p.stamp(9, 129, "..2....2.. .22....22. 2222222222 .22....22. ..2....2..")
    p.text(25, 128, "BROWSE")
    p.button(101, 128, "B")
    p.text(114, 128, "BACK")
    p.bake()
    twinkle(p, [(3, 4), (14, 4), (5, 3), (15, 5)])
    p.ids[9][:] = bytes(range(20))
    p.ids[10][:] = bytes(range(20, 40))
    for j in range(4):
        p.ids[3 + j][8:12] = bytes(range(80 + 4 * j, 84 + 4 * j))
    digits(p)
    headers = []
    for title in ("LOCKED", "TROPHY EARNED"):
        c = Canvas(128, 16)
        c.text(64, 4, title, center=True, gap=2)
        for y in range(2):
            headers.extend(p.unique(c.tile(x, y)) for x in range(16))
    p.extras["PrizeHeaders"] = bytes(headers)
    c = Canvas(160, 8)
    c.text(31, 0, "PROGRESS")
    c.text(99, 0, "/")
    p.extras["PrizeProgress"] = bytes(p.unique(c.tile(x, 0)) for x in range(20))
    return p


def trophy_pages(base, atlas):
    palettes = base + [
        ("171322", "362d49", "5e5273", "9987ab"),
        ("171322", "692346", "dc5281", "ffc494"),
        ("171322", "483589", "9674ef", "ffecff"),
        ("171322", "17516c", "3dccce", "c4ffe3"),
        ("171322", "783645", "cd7046", "ffe29a"),
    ]
    return gallery(palettes), inspection(palettes, atlas)


def inscriptions():
    return b"".join(strip(a[2]) + strip(a[3], top=1) for a in AWARDS)
