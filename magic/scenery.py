"""Stage lighting, scenery inlays and cut stone at one dot per pixel.

The source ramps in stages.py are the lookup keys of the layered paintings.
The ramps here light those same four sets of inks on the CGB. Slots 0–3
belong to the shared HUD. Within each room only the last lamp ink breathes.
"""

# Distant architecture / playing ledge / foundation / lantern or skyline.
LIGHTS = {
    "Moon-Court":    "161733 212349 383c68 585887   211938 544588 a18ae1 ffe9fe   201837 49355d 99608c ffbbbc   161733 383469 6d6ca5 b8b6e5",
    "Furnace":       "21152a 341c34 52263c 763446   2a1930 894044 e67543 ffe097   29162d 712d43 b94535 ff9952   21152a 55223a a54032 ef7d3c",
    "High-Keep":     "10223d 173954 1e506d 387790   102235 275172 45bbaa c5ffcb   12263f 1d4c62 398184 99e5b0   10223d 244967 4f86a0 9fc7bf",
    "Feed-Run":      "101d32 153042 204b55 386361   2b1f31 824138 d27a44 ffdf92   212239 614944 b38149 ffce7e   101d32 284349 58765b b4ac64",
    "Open-Cages":    "141932 1e2a46 2b4259 426275   311f37 8b4145 e87350 ffe1a1   241b36 69415a b66154 ffb26f   141932 462439 8a3942 d07149",
    "Hatchery":      "101e2e 193040 21494a 38695f   292033 895439 d79540 fff5a7   1f2632 49483e 978449 ffce65   101e2e 464239 806744 c49f5c",
    "Bell-Tower":    "171c41 252f5d 39467f 6069a0   271c41 693459 cd6276 ffdea6   241c40 533358 a45966 ffaf7c   171c41 4b2c50 935060 e39861",
    "Sky-Market":    "221939 382451 583161 825483   361b3d 812a55 e75a78 ffe8bf   2b1a3e 77315a c85871 ffb677   221939 52204a 983156 eb8159",
    "Rooftops":      "21152f 412042 6a3152 9b4d5b   301831 7a374a dd6660 ffdda3   281832 652b47 ae4d53 ff995c   21152f 572547 a14445 f79357",
    "Platform-83":   "101d34 182b46 1e4763 346782   101f37 294e71 50b8c5 d2ffff   162138 314d64 678589 ffc878   101d34 1e3e55 407f83 8bc7af",
    "Transfer":      "111930 1b2741 2a3b5b 475d79   1c1f3e 414579 789dda d3faff   221c3b 44416c 6f7899 ffaf76   111930 452640 9b4340 eb9250",
    "Iron-Tangle":   "1e152a 331e39 533451 754962   291733 73324a dd6446 ffdd95   251730 522e4a 96514c ff9b50   1e152a 56233c a64537 f99546",
    "Sand-Castle":   "281735 462039 693442 94484a   34172b 934439 e5934c fff2b0   34172b 78323b c96648 ffbc61   281735 5e2a40 b05b41 f49d54",
    "Watchtower":    "231431 3f1c37 622937 863b3e   2d172e 894039 f48248 ffe596   29172f 652b3d b84640 ff995e   231431 572038 a03b39 ef8955",
    "Hump-Town":     "141736 27244d 473567 79517b   271831 773f5b dc7564 ffe2a3   241633 5c3356 a45b66 ffb970   141736 49284b 8b4659 d98e70",
    "Trophy-Hall":   "21122c 3a1636 5a2050 87395d   2e1531 73304e da8652 fff2aa   2e1531 632245 b33b5f ffbb6c   21122c 54263e 935140 d28c4d",
    "Backstage":     "12132d 211b41 3b2759 623b74   241a38 603a69 c9698c ffe3a7   241a38 482957 985178 f59b75   12132d 4a1d46 87264e c04459",
    "Best-in-Show":  "1c1635 301e49 502860 814283   311935 944241 e8963b fffbb8   321936 6a325a c74d76 ffbd5c   1c1635 542c49 9c5340 e59d53",
}


def lighting(stage):
    colors = LIGHTS[stage["set"]].split()
    assert len(colors) == 16 and colors[12] == colors[0]
    return [colors[k:k+4] for k in range(0, 16, 4)]


def lantern(stage):
    """Fade between 7/8 and full value over 128 frames, then a chain accent."""
    rgb = bytes.fromhex(lighting(stage)[3][3])
    return [bytes(min(255, (n*amount+16)//32) for n in rgb).hex()
            for amount in (28, 29, 30, 31, 32, 31, 30, 29, 36, 40, 46, 51)]


# Read across from the cap. The second and third tiles repeat along the
# shelf. Bottom courses alternate in pairs. Never punch through the top.
MATERIALS = (
    # Moonstone. A beveled crystal set in a swept bracket.
    """
    02333333 33333333 33333333 33333333 33333333
    23322222 22222222 22222222 22322222 22222222
    32221111 11111111 11122111 11121111 11111111
    12211122 21111112 21233212 11211111 11111111
    01221211 11111111 11122111 12111111 11111111
    00122111 11111111 11111111 11011111 11111111
    00011000 00000000 00000000 11001111 11111111
    00000000 00000000 00000000 00000000 00000000
    """,
    # Folded brass, hinged faceplate, planks.
    """
    02333333 33333333 33333333 33333333 33333333
    32222222 22222222 23222222 22222222 22222222
    13211111 11111111 12111111 11111111 11111111
    01321111 11111111 12121111 11111112 11111111
    00122222 22222222 12212222 11200000 00000002
    00011111 11111111 11111111 11011111 11111111
    00000000 00000000 00000000 11011111 11111111
    00000000 00000000 00000000 00000000 00000000
    """,
    # Curved terracotta and a tiled cornice.
    """
    33333333 33333333 33333333 33333333 33333333
    23222222 22222222 22222222 22222222 22222222
    12221112 11221112 11221112 11111211 11111211
    01212211 22112211 22112211 10001110 00001110
    00111111 11111111 11111111 11111111 11111111
    00011111 11111111 11221111 11111111 11111111
    00000000 00000000 00110000 11111111 11111111
    00000000 00000000 00000000 00000000 00000000
    """,
    # Enameled steel and a box girder.
    """
    23333333 33333333 33333333 33333333 33333333
    32222222 22222222 22222222 22222222 22222222
    12111111 11111111 11122111 11111111 11111111
    01211000 00000000 00122100 10100111 11111111
    00122222 22222222 22222222 10110000 00000000
    00011111 11111111 11111111 10111111 11111111
    00000000 00000000 00000000 10111111 11111111
    00000000 00000000 00000000 00000000 00000000
    """,
    # Stepped sandstone and worn paving.
    """
    02333333 33333333 33333333 33333333 33333333
    23222222 22222222 22222222 22222222 22222222
    32111111 11111111 11221111 11111111 11211111
    12111111 11111111 12112111 11111111 11211111
    01222222 22222222 11221122 11111111 12011111
    00111111 11111111 11111111 11111111 10011111
    00001111 11111111 11111111 11111111 00111111
    00000000 00000000 00000000 00000000 00000000
    """,
    # Gilt molding with scallops under the rail.
    """
    23333333 33333333 33333333 33333333 33333333
    33222222 22222222 22222222 22222222 22222222
    22111111 11111111 11111111 11111111 11111111
    01212111 11121112 11232112 11121111 11111111
    00122222 22222222 22222222 11212111 11111111
    00011111 11111111 11121111 12111211 11111111
    00000000 00000000 00010000 11111111 11111111
    00000000 00000000 00000000 00000000 00000000
    """,
)


def molding(theme):
    parts = [line.split() for line in MATERIALS[theme].strip().splitlines()]
    assert len(parts) == 8 and all(len(row) == 5 for row in parts)
    return tuple(zip(*parts, strict=True))

# Inlays are stamped before the collision-driven trim. A dot leaves the
# painting alone, a digit is a local ink. All coordinates are tile columns
# and screen rows, including the top status row.
CLOUD = """
................................
................1111............
..............11222211..........
...........111222111111.........
.......11222211111111111111.....
....12211111111111111111111111..
..1111111.......11111...........
................................
"""
LANCET = """
......1111......
.....121121.....
....12100121....
...1210000121...
..121001100121..
.12100122100121.
.21001322310012.
.21013211231012.
.21022100122012.
.21022100122012.
.21022100122012.
.21012100121012.
.21011100111012.
.21001000010012.
.11000000000011.
.11000000000011.
"""
FIRE = """
..........1.....
.........12.....
.....1..122.....
.....2112231..1.
..1..2222332121.
..2112232332221.
.122222333323211
1222323333333221
1223333333333321
1223111311131121
1123111311131121
1112111211121111
1111111111111111
2111111111111112
1222222222222221
0111111111111110
"""
LOUVER = """
1111111111111111
1222222222222221
1200000000000011
1021221221221201
1021221221221201
1021221221221201
1000000000000001
0111111111111110
"""
WHEAT = """
.......21.......
.....1.32.......
.....2121.......
.....122.12.....
......22221.....
....111221.1....
....02221121....
....1.22221.....
....221221.1....
.....2221121....
......12221.....
.......21.......
..111112111111..
...2221211221...
......1111......
................
"""
SWAG = """
0000000000000000
2100000000000012
3211000000001123
2311221111221132
1211132222311121
1100123223210011
0100012222100010
0000001111000000
"""
COLUMN = """
0122221111222210
0011211001121100
0011211001121100
0011211001121100
0011211001121100
0011211001121100
0011211001121100
0011211001121100
"""
GARLAND = """
21000000000000000000000000000012
12111000000000000000000000011121
01222111111000000000011111122210
01211001222111111111122210011210
00110001221000122100012210001100
00100000121000133100012100000100
00000000110000122100001100000000
00000000000000011000000000000000
"""
VENT = """
1111111111111111
0222222222222220
0101110111011100
0102210221022100
0101110111011100
0101110111011100
0101110111011100
0000000000000000
"""
CHAIN = """
00011000
00112100
00102100
00102100
00021000
00012000
00012000
00011000
"""
WHEEL = """
.....111111.....
...1122222111...
..122111111211..
.12101100110111.
.12100100110011.
1211001111001111
1210112222110111
1210012112100111
1110012112100111
1110112222110111
1111001111001111
.11100100110011.
.11101100110111.
..111111111111..
...1111111111...
.....111111.....
"""
FAN = """
.......11.......
......1221......
.....123321.....
.....123321.....
...1112222111...
.12221122112221.
.11222122122211.
...1222222221...
....11222211....
..111111111111..
...1222222221...
....11111111....
.....122221.....
.....112211.....
......1221......
......1111......
"""
GOTHIC = """
.......11.......
.....112211.....
....12100121....
...1210000121...
..121000000121..
.12100111100121.
.21001122110012.
.21001122110012.
.21001111110012.
.21000111100012.
.21000011000012.
.21000011000012.
.21000011000012.
.21000011000012.
.21000011000012.
.21000011000012.
"""
STAR = """
................
.......1........
.......2........
.......2........
......121.......
......121.......
....1123211.....
.1222233322221..
....1123211.....
......121.......
......121.......
.......2........
.......2........
.......1........
................
................
"""
SPOT = """
.122221.
.122221.
12333321
.122221.
..1111..
..1111..
.111111.
.111111.
"""
# A soft 1:4 rake extends the pool of light from one tile to three.
BEAM = ("00000001", "00000011", "00000111", "00001111",
        "00011111", "00111111", "01111111", "11111111")
# (x, y, mask, palette, horizontal flip)
def decorate(screen, name, tiles):
    def stamp(x, y, mask, pal=4, flip=False):
        rows = mask.split()
        assert len(rows) % 8 == len(rows[0]) % 8 == 0
        assert all(len(row) == len(rows[0]) for row in rows), mask
        if flip:
            rows = [row[::-1] for row in rows]
        for top in range(0, len(rows), 8):
            for left in range(0, len(rows[0]), 8):
                col, row = x + left//8, y + top//8
                pos = row*32 + col
                original = tiles[screen.cells[pos]]
                attr = screen.attrs[pos]
                if attr & 0x40:
                    original = original[::-1]
                if attr & 0x20:
                    original = [line[::-1] for line in original]
                block = [line[left:left+8] for line in rows[top:top+8]]
                painted = tuple("".join(c if c != "." else back
                                        for c, back in zip(line, prior, strict=True))
                                for line, prior in zip(block, original, strict=True))
                screen.put(col, row, painted, pal)
    def plaque(mask):
        return mask.replace(".", "0")

    def pair(x, y, mask, pal=4):
        stamp(x, y, mask, pal)
        stamp(20-x-len(mask.split()[0])//8, y, mask, pal, True)

    if name == "Moon-Court":
        pair(2, 8, plaque(GOTHIC))
        stamp(6, 5, CLOUD)
        stamp(10, 6, CLOUD, flip=True)
    elif name == "Furnace":
        stamp(9, 3, FIRE, 7)
        pair(1, 7, LOUVER, 7)
        pair(4, 13, LOUVER)
    elif name == "High-Keep":
        stamp(8, 2, CLOUD)
        stamp(11, 10, CLOUD)
        pair(2, 10, plaque(LANCET), 7)
    elif name == "Feed-Run":
        pair(3, 6, plaque(WHEAT), 7)
        pair(1, 2, LOUVER)
    elif name == "Open-Cages":
        pair(4, 4, LOUVER)
        for y in (7, 8, 9, 10, 11):
            pair(8, y, CHAIN)
        pair(7, 12, WHEEL)
        pair(4, 10, LOUVER)
    elif name == "Hatchery":
        pair(1, 13, VENT)
        stamp(14, 3, plaque(WHEAT), 7)
        stamp(2, 8, VENT)
    elif name == "Bell-Tower":
        stamp(1, 8, CLOUD)
        stamp(15, 5, CLOUD, flip=True)
        pair(2, 1, SWAG, 7)
    elif name == "Sky-Market":
        stamp(8, 2, GARLAND, 7)
        pair(1, 9, SWAG, 7)
        pair(1, 10, COLUMN)
    elif name == "Rooftops":
        stamp(5, 4, CLOUD)
        stamp(8, 7, CLOUD, flip=True)
    elif name == "Platform-83":
        pair(2, 4, VENT, 7)
        pair(5, 8, LOUVER)
        for x in (0, 5, 10, 15):
            stamp(x+1, 14, VENT, 7)
    elif name == "Transfer":
        stamp(9, 2, WHEEL)
        for y in range(1, 16):
            pair(8, y, CHAIN)
        pair(1, 10, LOUVER)
    elif name == "Iron-Tangle":
        pair(1, 6, WHEEL, 7)
        pair(4, 11, LOUVER)
    elif name == "Sand-Castle":
        pair(5, 8, GOTHIC)
        stamp(12, 3, CLOUD)
        stamp(1, 4, CLOUD)
    elif name == "Watchtower":
        pair(2, 4, plaque(LANCET), 7)
        pair(2, 8, GOTHIC)
        stamp(8, 5, CLOUD)
    elif name == "Hump-Town":
        stamp(8, 7, GARLAND, 7)
        stamp(4, 3, CLOUD)
        stamp(11, 4, CLOUD, flip=True)
        pair(1, 7, GOTHIC)
    elif name == "Trophy-Hall":
        stamp(14, 2, GARLAND, 7)
        stamp(9, 5, plaque(FAN), 7)
        stamp(14, 12, GOTHIC)
        stamp(16, 12, GOTHIC)
    elif name == "Backstage":
        pair(6, 2, SPOT)
        # A widening shaft under each downlight. Stop on the stage.
        for y in range(3, 13):
            width = 4 + (y-3)*2
            outer = 6-width//8
            a = width % 8
            pair(outer, y, " ".join([BEAM[a]]*4 + [BEAM[a+1]]*4))
            for col in range(outer+1, 7):
                pair(col, y, "11111111 " * 8)
        stamp(9, 10, STAR)
    elif name == "Best-in-Show":
        pair(1, 4, plaque(FAN), 7)
        pair(1, 10, GOTHIC)
        pair(4, 2, plaque(STAR), 7)
        stamp(8, 4, GARLAND, 7)
