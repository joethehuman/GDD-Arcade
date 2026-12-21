"""Two shelves of nine. Every case and its engraving use the same master.
The first shelf follows lifetime clears, the second follows skill records.
"""

from lettering import Canvas, Page, rgb555, strip, twinkle, width
from interface import UI_ICE, UI_MENU, UI_MUTED, UI_NIGHT
from routes import CHECK, CUP, CURTAIN, LOCK, SAIL, STAR

# Title, goal, two lines from Donut after unlocking, palette.
AWARDS = [
    ("SPELLBOUND", "CLEAR MAGIC STAGE 3", "I CAST. YOU AIMED.", "CARL WAS ALSO THERE.", 5),
    ("DOZER DODGER", "BEAT THE MURDER DOZER", "THAT THING NEARLY", "TOUCHED MY TAIL.", 7),
    ("MONGO APPROVES", "CLEAR PUDDLE STAGE 3", "MONGO ATE THE RIBBON.", "THAT MEANS YES.", 4),
    ("TRIPLE THREAT", "CLEAR 1 IN EACH GAME", "THREE GAMES.", "ONE LEADING LADY.", 6),
    ("HALFWAY TO ROYALTY", "CLEAR 14 STAGES", "HALFWAY? I WAS BORN", "ROYAL, CARL.", 1),
    ("BEST IN SHOW", "CLEAR 9 MAGIC STAGES", "THE JUDGES HAVE", "EXCELLENT TASTE.", 5),
    ("LONG LIVE THE QUEEN", "CLEAR 9 COURT STAGES", "COURT IS ADJOURNED.", "BRING ME A PILLOW.", 4),
    ("PUDDLE QUEEN", "CLEAR 9 PUDDLE STAGES", "TWENTY-SEVEN GATES.", "WHERE IS MY WARM TOWEL?", 6),
    ("GRAND CHAMPION", "CLEAR ALL 27 STAGES", "WHO GETS THE CROWN?", "YOU, OBVIOUSLY!", 1),
    ("CHAIN OF COMMAND", "CLEAR WITH A 5+ CHAIN", "FIVE IN A ROW.", "STILL ONE TREAT, CARL?", 5),
    ("FLAWLESS COAT", "CLEAR WITH 3 HEARTS", "DO YOU KNOW WHAT", "THIS BRUSHING COST?", 4),
    ("ONE AND DONE", "CLEAR A ROOM IN ONE POUNCE", "ALL THAT SETUP.", "ONE LITTLE BOOP.", 1),
    ("CROWD CONTROL", "WIN WITH A 5 KO BLAST", "I ASKED FOR A LITTLE", "PERSONAL SPACE.", 7),
    ("VELVET ROPE", "CLEAR STAGE 3+ AT 3 HEARTS", "NOBODY TOUCHES", "THE TALENT.", 5),
    ("BITE CLUB", "WIN AFTER MONGO BITES BOSS", "THE FIRST RULE IS", "DO NOT BITE THE CAT.", 4),
    ("DRY CLEAN ONLY", "CLEAR WITH NO MISSES", "THOSE WERE MY GOOD", "WALKING PAWS.", 6),
    ("EXPRESS DELIVERY", "3 GATES, EACH UNDER 3 SEC", "I ORDERED THE TUNA.", "WHY AM I DELIVERING IT?", 1),
    ("PERFECT BALANCE", "CENTER 2 RIDES TO A GATE", "MONGO, WRITE THAT DOWN.", "THAT WAS BALLET.", 6),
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
# Swept crest, open pink jaws, a bright catchlight and a raised tail.
# Ink 3 is shared with the diadem, heart and fang. Keep it off the snout.
MONGO = """
.....22.2.......
......232222....
....222223332...
.....122233132..
.......223113222
......2222332221
.......22221....
2......2233222..
22...22223......
.222222213222...
..11222212..21..
.....222111.....
......221.21....
....221..221....
....21....21....
.....233...233..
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
# Skill cases, in game order. Highlights follow the original upper-left light.
LINKS = """
..........3332..
.........322222.
........321..222
.......321....21
......321..2..21
......21..332221
......21.322221.
....3332321.11..
...3222321......
..321.1211......
.321..211.......
.21...21........
.21..221........
.2222221........
..12211.........
................
"""
HEART = """
................
...333....332...
..32223..32222..
.33222233222221.
.32332223222221.
.32222222222211.
.32222222222121.
..322222222121..
...3222222121...
....32222121....
.....322121.....
......3221......
.......21.......
...2........2...
..232......232..
...2........2...
"""
PAW = """
.....33..33.....
....3322.3322...
....3221.3221...
.33.2221.2221...
3322.11...11.33.
3221........3322
2221..3333..3221
.11..322222.2221
....33322221.11.
...3332222221...
..332222222221..
..322222222221..
..222222222221..
..122211122211..
...111...111....
................
"""
NOVA = """
.......3........
.......3....2...
..2...232..232..
...2..232...2...
....2323222.....
....23212332....
..22321112322...
3333211311123333
..2232111222....
....2321232.....
....22323222....
...2..232...2...
..2...232....2..
.......3........
.......2........
................
"""
SHIELD = """
.......33.......
....33322332....
.33322211222332.
.32111111111221.
.32122233222121.
.32122233222121.
.32123333332121.
.32122233222121.
.32122233222121.
..321222222121..
..322122221221..
...3211111121...
....32211221....
.....132221.....
.......21.......
................
"""
FANG = """
..33333333222...
.3322222222221..
.3211111111121..
.333..33333321..
..32..3333221...
..21...332221...
...1...33221..2.
.......3221..232
...2...3221...2.
..232.3221......
...2..321.......
.....321....2...
....321.........
...321..........
..11............
................
"""
PARASOL = """
.......3........
.......2.....3..
..3..333333..2..
..2.332332231...
...32233222221..
..3222332222221.
.32221332212221.
.22221322212221.
3322333333332232
1..11..21..11..1
.......21....3..
..3....21....2..
..2.3..21.......
....3..21.......
....32221.......
.....111........
"""
WATCH = """
......3333......
......1221..32..
..32...21..321..
...2333333221...
...3211111221...
..321..3...221..
..32...3....21..
..32...3....21..
..321..332..21..
..32.....32.21..
..321......221..
...321....221...
...2223222211...
....11222211....
......1111......
................
"""
BULLSEYE = """
......3333......
....33222232....
...3211111221...
..321.3333.221..
.321.322222.221.
.32.32111121.21.
321.21.33.21.221
321.21333321.221
321.21333221.221
221.21.22.21.221
.22.22111121.21.
.221.222222.221.
..221.2222.221..
...2211111221...
....12222221....
......1111......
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
    artwork = (WAND, DOZER, MONGO, TRIO, GLASS, ROSETTE, DIADEM, SAIL, CUP,
               LINKS, HEART, PAW, NOVA, SHIELD, FANG, PARASOL, WATCH, BULLSEYE)
    assert len(artwork) == len(AWARDS) == 18
    for i, stamp in enumerate(artwork):
        c = Canvas(16, 16)
        c.stamp(1 if i == 8 else 0, 0, stamp)
        yield c


def frame(p):
    for x in (8, 145):
        p.stamp(x, 8, "...2... ...2... ..232.. 2233322 ..232.. ...2... ...2...", inks="0112")
    p.palette(2, 1, 16, 1, 2)


def digits(p):
    p.constants[p.name + "Digits"] = len(p.slots)
    for n in range(10):
        p.add(strip(str(n), 1))


def gallery(base, order):
    p = Page("Gallery", base)
    p.add(*(bytes(16) for _ in range(20)))
    p.palette(0, 2, 20, 1, 2)
    p.palette(10, 1, 10, 1, 2)
    p.text(8, 8, "TROPHY ROOM", 2)
    p.text(85, 8, "GOALS")
    p.text(137, 8, "/9")
    p.bar(5, 19, 150, 1, 1)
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
        slot = order.index(i)
        x = 24 + slot % 3 * 48
        y = 24 + (slot % 9) // 3 * 24
        p.palette(x // 8 - 2, y // 8, 6, 3, 3)
        big = Canvas(32, 32)
        for dy, row in enumerate(c.rows):
            for dx, val in enumerate(row):
                if i < 9:
                    p.point(x + dx, y + dy, val)
                big.bar(2 * dx, 2 * dy, 2, 2, val)
        enlarged.extend(big.patterns())
        if i >= 9:
            continue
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
    p.button(8, 128, "A")
    p.text(19, 129, "VIEW")
    p.button(52, 128, "START")
    p.text(80, 129, "SKILLS")
    p.button(118, 128, "B")
    p.text(129, 129, "BACK")
    p.bake()
    skills = Canvas(160, 144)
    skills.text(85, 8, "SKILLS")
    skills.text(80, 129, "GOALS")
    # The last tile of the swapped label also contains columns 0–1 of B.
    skills.button(118, 128, "B")
    p.extras["SkillLabels"] = bytes(
        p.unique(skills.tile(x, y)) for y in (1, 16) for x in range(10, 15)
    )
    p.extras["SkillCases"] = bytes(p.unique(art[i].tile(x, y)) for i in order[9:]
                                 for y in range(2) for x in range(2))
    p.ids[12][:] = bytes(range(20))
    digits(p)
    glint = Canvas(8, 8)
    glint.stamp(0, 0, "...2.... ..232... .23332.. ..232... ...2.... .....1.. ...121.. .....1..")
    p.constants["NewStar"] = p.unique(glint.patterns())
    states = []
    # Both states share the divider's palette. On EARNED the lock gray
    # becomes the lighter lower edge of the check (see ArrangeCases).
    p.extras["CheckShade"] = rgb555("a9a1ce")
    for symbol, text, inks in ((LOCK, "LOCKED", "0122"), (CHECK, "EARNED", "0123"),
                               (CHECK, "NEW!", "0112")):
        label = Canvas(96, 8)
        x = 30 if text == "NEW!" else 23
        label.stamp(x, 0, symbol, inks=inks)
        label.text(x + 12, 0, text, int(inks[3]))
        states.extend(p.unique(label.tile(x, 0)) for x in range(12))
    p.extras["GalleryStates"] = bytes(states)
    p.extras["PrizeColorsById"] = bytes(a[4] for a in AWARDS)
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
    p.palette(0, 11, 20, 1, 2)
    p.palette(0, 13, 20, 2, 2)
    p.stamp(9, 129, "..2....2.. .22....22. 2222222222 .22....22. ..2....2..")
    p.text(25, 129, "BROWSE")
    p.button(118, 128, "B")
    p.text(129, 129, "BACK")
    p.bake()
    twinkle(p, [(3, 4), (14, 4), (5, 3), (15, 5)])
    p.ids[9][:] = bytes(range(20))
    p.ids[11][:] = bytes(range(20, 40))
    for j in range(4):
        p.ids[3 + j][8:12] = bytes(range(80 + 4 * j, 84 + 4 * j))
    digits(p)
    headers = []
    # Select a game only for skills. Keep common goals neutral, and
    # align the slash so the two status words share their patterns.
    for game in ("", "MAGIC", "COURT", "PUDDLE"):
        for status in ("LOCKED", "EARNED"):
            c = Canvas(128, 8)
            ink = 2 if status == "LOCKED" else 3
            if game:
                c.text(54-width(game, gap=2), 0, game, ink, gap=2)
                c.text(62, 0, "/", ink)
                c.text(74, 0, status, ink, gap=2)
            else:
                c.text(64, 0, "TROPHY EARNED" if status == "EARNED" else status, ink, center=True, gap=2)
            headers.extend(p.unique(c.tile(x, 0)) for x in range(16))
    p.extras["PrizeHeaders"] = bytes(headers)
    c = Canvas(160, 8)
    c.text(26, 0, "PROGRESS")
    c.text(99, 0, "/")
    p.extras["PrizeProgress"] = bytes(p.unique(c.tile(x, 0)) for x in range(20))
    for status, color in (("Empty", 1), ("Full", 3)):
        segment = Canvas(8, 8)
        segment.bar(0, 4, 7, 3, color)
        p.constants["Meter" + status] = p.unique(segment.patterns())
    c = Canvas(160, 8)
    c.stamp(9, 1, "..2....2.. .22....22. 2222222222 .22....22. ..2....2..")
    c.button(28, 0, "A")
    c.text(39, 1, "NEXT", narrow=True)
    c.text(84, 0, "NEW")
    c.button(118, 0, "B")
    c.text(129, 1, "BACK")
    p.extras["NextPrize"] = bytes(p.unique(c.tile(x, 0)) for x in range(20))
    # An earned Grand Champion has one extra action. Fit the original
    # text and key into the 80 caption slots, keeping the whole last row
    # available for either regular browsing or A / Next / n New.
    ending = Page("ChampionCaption", base)
    for i, (text, y) in enumerate(zip(AWARDS[8][:4], (72, 85, 96, 105))):
        ending.text(80, y, text, 2 if i == 1 else 3, center=True)
    ending.button(49, 117, "START")
    ending.text(76, 118, "ENDING")
    ending.bake()
    assert len(ending.slots) <= 80
    p.extras["ChampionCaption"] = b"".join(ending.slots).ljust(80*16, b"\0")
    p.extras["ChampionLines"] = b"".join(ending.ids[9:16])
    return p


def trophy_pages(atlas, order):
    # Preserve the six palettes used by the illustrations in both rooms.
    # Slots 0 and 2 handle all text, indicators and buttons.
    palettes = [
        UI_MENU,
        ("171322", "884358", "ffbb54", "ffefbc"),
        (UI_NIGHT, "453960", UI_MUTED, UI_ICE),
        ("171322", "362d49", "5e5273", "9987ab"),
        ("171322", "692346", "dc5281", "ffc494"),
        ("171322", "483589", "9674ef", "ffecff"),
        ("171322", "17516c", "3dccce", "c4ffe3"),
        ("171322", "783645", "cd7046", "ffe29a"),
    ]
    shelf = gallery(palettes, order)
    palettes[2] = (UI_NIGHT, "4c416c", UI_MUTED, UI_ICE)
    return shelf, inspection(palettes, atlas)


def trophy_words():
    words = bytearray()
    for title, goal, *_ in AWARDS:
        words.extend(strip(title))
        c = Canvas(160, 8)
        c.text(80, 0, goal, center=True, ink=2, narrow=width(goal) > 144)
        words.extend(c.patterns())
    return bytes(words)


def inscriptions():
    return b"".join(strip(a[2]) + strip(a[3], top=1) for a in AWARDS)
