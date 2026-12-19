"""The last two pages. Coordinates are native pixels, one palette per tile.

Use the same layered portrait as the title, the Grand Champion cup, and
the small cast from the atlas. The stage takes its reds from Court.
"""

from lettering import Canvas, Page, FACE, pack, twinkle
from interface import UI_AMBER, UI_CREAM, UI_GOLD, UI_ICE, UI_NIGHT
from routes import CUP, MOON, STAR
from trophies import LAUREL, cast

GILT = (UI_NIGHT, UI_AMBER, UI_GOLD, UI_CREAM)
SKY = "171322"  # the painted plates' ground, also the dark ink in Donut's eyes

# Paired stems and stepped curves follow the opening wordmark.
# The cream top edge runs above a gold face with an amber foot.
DISPLAY = {
    "A": "3c66c3c3c3ffc3c3c3", "C": "3e63c0c0c0c0c0633e",
    "D": "fcc6c3c3c3c3c3c6fc", "E": "ffc0c0c0fcc0c0c0ff",
    "G": "3e63c0c0cfc3c3633e", "H": "c3c3c3c3ffc3c3c3c3",
    "I": "3c181818181818183c", "M": "c3e7ffdbc3c3c3c3c3",
    "N": "c3c3e3f3dbcfc7c3c3", "O": "3c66c3c3c3c3c3663c",
    "P": "fec3c3c3fec0c0c0c0", "R": "fec3c3c3fcd8ccc6c3",
    "T": "ff1818181818181818",
}


def display(p, y, label, gap=1):
    def advance(ch):
        if ch == " ":
            return 6
        return (4 if ch == "I" else 8) + gap

    x = (160 - sum(map(advance, label)) + gap)//2
    for ch in label:
        if ch == " ":
            x += advance(ch)
            continue
        for j, mask in enumerate(bytes.fromhex(DISPLAY[ch])):
            for i in range(8):
                if mask & (128 >> i):
                    xx = x + i - (2 if ch == "I" else 0)
                    p.point(xx, y+j+1, 1)
                    p.point(xx, y+j, 3 if j == 0 else 2)
        x += advance(ch)


# The velvet canopy draws up under the heading. Its lit folds narrow
# into a twisted gold tie before opening out again below the tassel.
DRAPE = """
22222222222222222222222222222222
1112111211112111121111121111111.
21221122111221112221112221111...
212211221112211122211222211.....
21221122111221122221122211......
2122112211122112221122211.......
212211221122211222112211........
21221122112211222112211.........
2122112211221122211221..........
2122112211221122112211..........
212211221222112211221...........
212211221221122112211...........
21221122122112211221............
21221122122112212211............
2122112212212211221.............
2122112122112212211.............
212211212211221221..............
212211212212212211..............
21221121221221221...............
2122112122121221................
2122112122211221................
212211212221221.................
212211212212211.................
21221122212211..................
2122112221221...................
212211221221....................
21221221221.....................
2122121221......................
212221221.......................
12212211........................
"""
CORD = """
33321111........
123333321.......
2111233321......
2211123231......
22121.131.......
221121.3........
212121.3........
212111.3........
"""
TRAIN = """
212121232.......
212121232.......
2121123332......
2121123232......
2121113231......
2122111.1.......
2122111.........
21221211........
21121221........
211212211.......
211212221.......
2112112221......
2112212221......
21122112221.....
211221122211....
211221112221....
2112212122211...
21122121122211..
211221211122211.
2112212111222211
2112212211222221
2112212211221222
2112212211221122
1221121122112211
"""


def bake_stage(p):
    """Mirrored velvet shares hardware horizontal flips in the map."""
    for y in range(18):
        for x in range(20):
            mirror = pack(row[8*x:8*x+8][::-1] for row in p.rows[8*y:8*y+8])
            tile = p.tile(x, y)
            if mirror in p.index and tile not in p.index:
                p.ids[y][x] = p.index[mirror]
                p.attrs[y][x] |= 0x20
            else:
                p.ids[y][x] = p.unique(tile)


def portrait(p, image, ramps):
    """Each tile keeps an exact, non-quantized match to the title master."""
    assert image.size == (48, 56)
    for ty in range(7):
        for tx in range(6):
            pixels = image.crop((tx*8, ty*8, tx*8+8, ty*8+8)).get_flattened_data()
            codes = [bytes(c[:3]).hex() if c[3] else SKY for c in pixels]
            slot = next(k for k, ramp in enumerate(ramps) if set(codes) <= set(ramp))
            p.palette(7+tx, 4+ty, 1, 1, slot)
            for i, color in enumerate(codes):
                p.point(56+tx*8+i%8, 32+ty*8+i//8, ramps[slot].index(color))


def champion(image):
    ramps = [
        GILT, (UI_NIGHT, "554883", UI_ICE, UI_CREAM),
        (SKY, "692346", "dc5281", UI_GOLD), (SKY, "884358", "ffbb54", "ffefbc"),
        (SKY, "4c3440", "b56c49", "ffe4ae"), (SKY, "bc7836", "f8d048", "ffefbc"),
        (SKY, "b56c49", "e8a371", "ffe4ae"), (SKY, "4c3440", "ffb93e", "ffe4ae"),
    ]
    p = Page("Champion", ramps)
    display(p, 4, "GRAND CHAMPION")
    p.palette(0, 2, 20, 1, 1)
    p.text(80, 17, "ALL 27 STAGES CLEARED", 2, center=True)
    p.palette(0, 3, 20, 8, 3)
    portrait(p, image, ramps)
    for flip in (False, True):
        def side(x, y, art):
            p.stamp(160-x-len(art.split()[0]) if flip else x, y, art, mirror=flip)

        side(7, 5, "...2... ...2... ..232.. 2233322 ..232.. ...2... ...2...")
        p.palette(16 if flip else 0, 3, 4, 2, 2)
        p.palette(17 if flip else 0, 5, 3, 1, 2)
        p.palette(18 if flip else 0, 6, 2, 5, 2)
        side(0, 26, DRAPE)
        side(0, 56, CORD)
        side(0, 64, TRAIN)
        p.stamp(105 if flip else 39, 53, LAUREL, mirror=not flip)
        side(22, 65, CUP)
        side(19, 81, "...33333333333333... .222222222222222222. 11111111111111111111 ...12222222222221... ....111111111111....")
        side(0, 89, "1" * 25)
        side(25, 89, "2" * 18)
        side(43, 89, "3" * 28)
        side(71, 88, ".2. 232 .2.")
    p.stamp(77, 88, ".2222. 233332 .2332. ..22..")
    for x, y in ((32, 40), (17, 54), (47, 28), (111, 44), (134, 60), (98, 28)):
        p.stamp(x, y, STAR)
    for i, line in enumerate(("CARL, I THINK WE", "CAN ALL AGREE THAT", "I WAS SPECTACULAR.")):
        p.text(80, 95+10*i, line, 2 if i == 2 else 3, center=True)
    p.button(54, 130, "A")
    p.text(65, 131, "CREDITS")
    bake_stage(p)
    twinkle(p, [(3, 7), (13, 4), (16, 6), (6, 5)])
    assert not any(a & 0x20 for a in p.attrs[4][9:11])
    p.reserve("AwardTiara", 9, 4, 2)
    return p


# Mixed case for the single-line inscription. Keep a five-row x-height
# with two pixels above for the ascenders and below for the tail of y.
LOWER = {
    "a": "00000e010f110f", "b": "10101e1111111e", "d": "01010f1111110f",
    "e": "00000e111f100f", "f": "0304040f040404", "i": "02000602020207",
    "o": "00000e1111110e", "r": "00000b0c080808", "s": "00000f100e011e",
    "y": "0000111111110f010e",
}


def byline(p, y):
    text = "Made for Jessie by Joe"
    sizes = {" ": 3, "f": 4, "r": 4, "i": 3}
    x = 80 - sum(sizes.get(c, 5)+1 for c in text)//2
    for c in text:
        width = sizes.get(c, 5)
        for row, mask in enumerate(bytes.fromhex((LOWER if c.islower() else FACE)[c])):
            for i in range(width):
                if mask & (1 << (width-1-i)):
                    p.point(x+i, y+row, 3)
        x += width+1


SPIRE = """
.......2........
.......2332.....
.......2........
......121.......
.....12221......
....1222221.....
...122222221....
..12222222221...
.1221111111121..
...1122222211...
....12111121....
....12311321....
....12311321....
....12111121....
....12212221....
...1222222221...
...2111111112...
...2131121312...
...2131121312...
...2111111112...
...2121111212...
...2121111212...
"""
HOUSES = """
...2............
..121......11...
.12221....1221..
..121...11222211
.21111...121112.
.21321...123112.
.21121...121112.
1111111111111111
"""


HEART = ".22..22. 23222222 22222222 .222222. ..2222.. ...22..."


def credits(title, atlas):
    p = Page("Credits", [
        GILT, (UI_NIGHT, "78424d", UI_AMBER, UI_CREAM),
        (UI_NIGHT, "302452", "554883", "a58edc"),
        (UI_NIGHT, "352a61", "806bc3", "ebdfff"),
        (UI_NIGHT, "32273f", "705580", UI_GOLD),
        (UI_NIGHT, "884358", "e8a371", UI_GOLD),
        (UI_NIGHT, "884358", "e8a371", "ffe4ae"),
        (UI_NIGHT, "692346", "dc5281", "ffc494"),
    ])
    # The two-line wordmark on the original plate, including its warm shadow.
    p.palette(0, 0, 20, 7, 1)
    for y in range(8, 56):
        for x in range(20, 140):
            ink = {SKY: 0, "78424d": 1, "ffefbc": 3}[bytes(title.getpixel((x, y))).hex()]
            p.point(x, y-3, ink)
    p.text(80, 56, "ARCADE", 2, center=True, gap=3)
    for flip in (False, True):
        p.stamp(106 if flip else 29, 57, "...................2..... ...................32.... "
                "..11111222222222222332... ...................32.... ...................2.....", mirror=flip)

    # The house lights are down. Donut and Mongo have the last balcony.
    p.palette(0, 8, 20, 2, 2)
    p.palette(0, 10, 20, 2, 4)
    for x in (0, 20, 35, 105, 122, 144):
        p.stamp(x, 88, HOUSES)
    for x, y, flip in ((7, 72, False), (131, 74, True)):
        p.stamp(x, y, SPIRE, mirror=flip)
    p.palette(13, 8, 2, 2, 3)
    p.stamp(104, 66, MOON)
    p.palette(8, 10, 2, 1, 5)
    p.palette(8, 11, 2, 1, 6)
    cast(p, atlas, 64, 80, 80)
    p.palette(11, 11, 1, 1, 7)
    mongo = Canvas(8, 8)
    cast(mongo, atlas, 0, 0, 142, 1)
    for i, row in enumerate(mongo.rows):
        p.rows[88+i][88:96] = row[::-1]
    p.palette(10, 9, 1, 2, 7)
    p.stamp(80, 77, HEART)
    p.palette(0, 12, 20, 1, 4)
    p.bar(0, 96, 160, 1, 2)
    p.bar(0, 97, 160, 2, 1)
    for x in range(0, 160, 16):
        p.point(x, 97, 0)
        p.point(x, 98, 0)
    for x, y in ((26, 70), (50, 81), (96, 75), (146, 68), (69, 72)):
        p.stamp(x, y, STAR)
    byline(p, 105)
    display(p, 122, "THE END", 2)
    for x, flip in ((24, False), (118, True)):
        p.stamp(x, 124, ".............2.... ............232... 11111222222223222. ............232... .............2....", mirror=flip)
    p.button(145, 130, "A")
    p.bake()
    twinkle(p, [(5, 9), (15, 9), (7, 8), (11, 8)])
    # A two-pixel lift timed like the glint on Donut's tiara.
    p.reserve("HeartTiles", 10, 9, 1, 2)
    poses = bytearray()
    for top in (5, 4, 3, 3, 3, 4):
        heart = Canvas(8, 16)
        heart.stamp(0, top, HEART)
        poses.extend(heart.patterns())
    assert poses[:32] == b"".join(p.slots[-2:])
    p.extras["HeartLift"] = poses
    return p
