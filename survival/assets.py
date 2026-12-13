"""Native 8x8 graphics, field layouts and motion tables for Arcade Survival."""

import math
from pathlib import Path
import subprocess
import sys

from PIL import Image

build = Path("build/survival")
src = build / "dungeon.png"
subprocess.run([sys.argv[1], "-b", "art/Dungeon-Tiles.aseprite", "--save-as", str(src)], check=True)
sheet = Image.open(src).convert("RGB")
assert sheet.size == (128, 96)


def cell(rows):
    if isinstance(rows, str):
        rows = rows.split("/")
    assert len(rows) == 8 and all(len(r) == 8 for r in rows), rows
    data = bytearray()
    for row in rows:
        for bit in (0, 1):
            data.append(sum(((int(v) >> bit) & 1) << (7-i) for i, v in enumerate(row)))
    return bytes(data)


def master(i, source=sheet):
    cols = source.width // 8
    def index(x, y):
        return ((0, 0, 0), (85,)*3, (170,)*3, (255,)*3).index(
            source.getpixel((i % cols * 8 + x, i // cols * 8 + y)))
    return cell([[index(x, y) for x in range(8)] for y in range(8)])


# ASCII letters and digits are the campaign's 5x7 lettering.
bg = [bytes(16)] * 248
bg[48:58] = [master(i) for i in range(57, 67)]
bg[65:91] = [master(i) for i in range(31, 57)]
bg[26:28] = [master(26), master(27)]
bg[1] = cell("00000000/00000000/00000000/00000000/00000000/00000000/00000000/00000000")
bg[2] = cell("00000000/00000000/00000000/00000000/00000100/00000000/00000000/00000000")
bg[3] = cell("00000000/00000000/00100000/01000000/00000000/00000000/00000000/00000000")
bg[4] = cell("11111111/00000000/00000000/00000000/00000000/00000000/00000000/10000000")
bg[5] = cell("11111111/10000000/10000000/10000000/10000000/10000000/10000000/10000000")
bg[6] = cell("11111111/10000001/10000010/10000100/10001010/10000001/10000000/10000000")
bg[7] = cell("00010000/00010000/00000000/10010001/00000000/00000000/00010000/00010000")
# Border studs and inlaid lane markers. Ink 3 of all floor ramps marks XP.
bg[8] = cell("11111111/21222212/11011011/00000000/00000000/00000000/00000000/00000000")
bg[9] = cell("11111111/11122111/21122112/01211210/00122100/00011000/00000000/00000000")
bg[10] = cell("11100000/12100000/11000000/12000000/12000000/11000000/12100000/11100000")
bg[11] = cell("11111111/12222211/12211110/12100000/12100000/12100000/11000000/11000000")
bg[12] = cell("11111111/12121212/11212121/01010101/00000000/00000000/00000000/00000000")
bg[13] = cell("00000000/01111111/10000000/10111111/10000000/10000000/10000000/10000000")
bg[14] = cell("00000000/11111111/00000000/11111111/00000000/00000000/00000000/00000000")
bg[15] = cell("00010000/00101000/01000100/10000010/01000100/00101000/00010000/00000000")
bg[16] = cell("10000000/01000000/00100000/00010000/00001000/00000100/00000010/00000001")
bg[17] = cell("00001000/00001000/00001000/11112111/00001000/00001000/00001000/00001000")
bg[18] = cell("00000000/00000000/00000000/11111111/00000000/00000000/00000000/00000000")
bg[19] = cell("00001000/00001000/00001000/00001000/00001000/00001000/00001000/00001000")
bg[20] = cell("00000000/00030000/00333000/03303300/00333000/00030000/00000000/00000000")
bg[21] = cell("00030000/00333000/03313300/33131330/03313300/00333000/00030000/00000000")
bg[22] = cell("00333000/00333000/33333330/33303330/33333330/00333000/00333000/00000000")
bg[23] = cell("00000000/00000000/00000000/11111111/11111111/00000000/00000000/00000000")
bg[24] = cell("00000000/00333000/00030000/00030000/00030000/00030000/00030000/00000000")
bg[25] = cell("00330000/00000000/03333000/30200300/30330300/30000300/03333000/00000000")
bg[28] = cell("00000000/00000000/01111110/01000010/01111110/00000000/00000000/00000000")
bg[29] = cell("00000000/00000000/03333330/02222220/02222220/00000000/00000000/00000000")
bg[30] = cell("00000000/00000000/00000000/00111000/00000000/00000000/00000000/00000000")
bg[31] = cell("00000000/00030000/00333000/03333300/00222000/00020000/00000000/00000000")
bg[33] = cell("00033000/00033000/00033000/00033000/00000000/00033000/00033000/00000000")
bg[34] = cell("00033000/33333333/32231223/32231223/03231230/03231230/00333300/00033000")
bg[37] = cell("00000000/03333330/33223233/33223233/33333333/03233230/00300300/00000000")
# The link leans toward the chain count to its right.
bg[38] = cell("00003330/00030003/00030303/00333030/03030300/03000300/00333000/00000000")
# The Keeper's HUD arrow points to the back until the 2x applies.
rear = ["00033000", "00330000", "03300000", "33333333",
        "33333333", "03300000", "00330000", "00033000"]
bg[39] = cell(rear)
bg[40] = cell([r[::-1] for r in rear])
bg[41] = cell(list(zip(*rear)))
bg[44] = cell(list(reversed(list(zip(*rear)))))
bg[42] = cell("00030000/00030000/00333000/33333330/00333000/00030000/00030000/00000000")
bg[43] = cell("00000000/00030000/00030000/03333300/00030000/00030000/00000000/00000000")
bg[45] = cell("00000000/00000000/00000000/03333300/00000000/00000000/00000000/00000000")
bg[46] = cell("00000000/00000000/00000000/00000000/00000000/00033000/00033000/00000000")
bg[47] = cell("00000300/00000300/00003000/00030000/00300000/03000000/03000000/00000000")
bg[58] = cell("00000000/00033000/00033000/00000000/00033000/00033000/00000000/00000000")
# Rank editor. Up/down to choose, then the two horizontal arrowheads.
bg[59] = cell("00030000/00333000/03333300/00000000/03333300/00333000/00030000/00000000")
bg[60] = cell("00000000/00003000/00033000/00333000/00033000/00003000/00000000/00000000")
bg[62] = cell("00000000/00300000/00330000/00333000/00330000/00300000/00000000/00000000")
bg[94] = cell("00000000/00000000/00000000/00330000/00000000/00000000/00000000/00000000")
bg[95] = cell("00000000/00000000/00000000/11111111/00000000/00000000/00000000/00000000")
for num, template in enumerate(["00011000/00100100/00100100/00111100/00100100", "00111000/00100100/00111000/00100100/00111000"]):
    rows = ["03333330", *["".join('0' if p == '1' else '3' for p in r) for r in template.split("/")], "03333330", "00000000"]
    bg[96 + num] = cell(rows)
    # Outline while recharging, solid as soon as the ability is ready.
    dim = ["1" + row[1:-1].replace("1", "2") + "1" for row in template.split("/")]
    bg[109 + num] = cell(["01111110", *dim, "01111110", "00000000"])
bg[98] = cell("00000000/00000000/00000000/00030000/00000000/00000000/00000000/00000000")
bg[99] = cell("00000000/33211233/33322333/02333320/00233200/00022000/00000000/00000000")
bg[100] = cell("00000000/00022000/00233200/02333320/33322333/33211233/00000000/00000000")
bg[101] = cell("00000000/00000000/00333300/03222230/03222230/00333300/00000000/00000000")
bg[102] = cell("00000000/00020000/00202000/02000200/00202000/00020000/00000000/00000000")
bg[103] = cell("00000000/00000000/00000000/22222222/33333333/00000000/00000000/00000000")
bg[104] = master(142)
bg[105] = master(16)
bg[106] = cell("00000030/00003300/00033300/03333330/00333000/00330000/03000000/00000000")
bg[107] = cell("00000000/03000030/03333330/03222230/03222230/03222230/03333330/00000000")
bg[108] = cell("00030000/00333000/03313300/03333300/00323000/00323000/00323000/00000000")
for i in range(9):
    bg[112 + i] = cell(['0'*8, '0'*8, '3'*i+'1'*(8-i), '2'*i+'1'*(8-i), '2'*i+'1'*(8-i), '2'*i+'1'*(8-i), '0'*8, '0'*8])
def artwork(name, size):
    path = build / f"{name}.png"
    subprocess.run([sys.argv[1], "-b", f"survival/art/{name}.aseprite",
                    "--save-as", str(path)], check=True)
    bitmap = Image.open(path).convert("RGB")
    assert bitmap.size == size
    return bitmap


def square(atlas, i):
    cols = atlas.width // 8
    first = (i // (cols // 2)) * 2*cols + 2*(i % (cols // 2))
    return [master(first+j, atlas) for j in (0, 1, cols, cols+1)]


cast = artwork("Arena-Cast", (32, 24))
champions = artwork("Pit-Champions", (64, 80))
bg[121:124] = [master(i, cast) for i in (0, 2, 4)]
bg[124:128] = square(champions, 0)

# Three poses share one set of tile numbers along each wall. VBlank copies
# the ten changing tiles together. XP can occupy one of those cells
# without losing the doorway underneath it.
shutters = artwork("Loading-Dock", (48, 32))
closed, warning, open_gate = [
    [master(2*x+i, shutters) for i in (0, 1, 6, 7)] for x in range(3)]
vent = [master(i, shutters) for i in (18, 19)]
signal = [master(i, shutters) for i in (20, 21)]
poses = [open_gate + closed + vent, open_gate + warning + vent,
         closed + open_gate + vent, warning + open_gate + vent,
         open_gate + closed + signal, closed + open_gate + signal]
bg[128:138] = poses[0]
bg[138:144] = [master(i, shutters) for i in range(12, 18)]
fixtures = artwork("Venue-Fixtures", (96, 64))
for index in range(24):
    bg[144+4*index:148+4*index] = square(fixtures, index)
bg[240] = cell("00000000/03000030/00300300/00033000/00033000/00300300/03000030/00000000")
bg[241] = cell("00000000/00000000/00200200/00022000/00022000/00200200/00000000/00000000")
bg[242] = cell("00000000/00330000/00033000/00003300/00003300/00033000/00330000/00000000")
bg[243] = cell("00000000/00020000/00002000/00000200/00000200/00002000/00020000/00000000")
bg[244] = cell("00000000/00003300/00033000/00330000/00330000/00033000/00003300/00000000")
bg[245] = cell("00000000/00002000/00020000/00200000/00200000/00020000/00002000/00000000")
bg[246] = cell("33300000/00303030/33300300/30003030/33300000/00000000/33333330/00000000")
bg[247] = cell("33300000/00303030/33300300/00303030/33300000/00000000/33333330/00000000")
(build / "hatches.bin").write_bytes(b"".join(b"".join(pose) for pose in poses))
(build / "tiles.bin").write_bytes(b"".join(bg))
obj = [master(i) for i in range(144)]
obj[0] = cell("00000000/00020000/00232000/02333200/00232000/00020000/00000000/00000000")
obj[1] = cell("00000000/00200200/00033000/02333320/02333320/00033000/00200200/00000000")
obj[2] = cell("00000000/00033000/00333300/03322330/03322330/00333300/00033000/00000000")
obj[3] = cell("00000000/00030000/00333000/03333300/00333000/00030000/00000000/00000000")
obj[4] = cell("00000000/00000000/00033000/00322300/00322300/00033000/00000000/00000000")
obj[5] = cell("00000000/00000000/00000000/00022000/00022000/00000000/00000000/00000000")
obj[6] = cell("00000000/02300320/03200230/00000000/00000000/03200230/02300320/00000000")
obj[7] = cell("03000030/30000003/00000000/00000000/00000000/00000000/30000003/03000030")
obj[8] = cell("33300333/31000013/30022003/00233200/00233200/30022003/31000013/33300333")
obj[9] = cell("00000000/00000000/00022000/00233200/00233200/00022000/00000000/00000000")
obj[10] = cell("00000000/00000000/00000000/00033000/00033000/00000000/00000000/00000000")
# A large, outlined gold star, distinct from the two small bolt poses.
obj[21] = cell("00011000/00133100/11133111/13333331/01233210/01333310/13211231/11000011")
obj[16] = cell("00111100/00133100/00133100/00133100/00122100/00111100/00133100/00111100")
# A shield around the same warning mark indicates deflected bolts.
obj[17] = cell("00333300/33211233/32211223/32211223/03222230/03211230/00333300/00033000")
for i, tile in enumerate((18, 11, 19, 12, 14, 15, 20, 25, 26, 27)):
    obj[tile] = master(i, cast)
# Four poses per boss view. Leave player tiles 80–103 and Mongo 142–143 intact.
for view, start in enumerate((28, 44, 60, 104, 120)):
    for pose in range(4):
        at = start + 4*pose
        obj[at:at+4] = square(champions, 4*view + pose)
assert obj[80:104] == [master(i) for i in range(80, 104)]
assert obj[142:144] == [master(i) for i in (142, 143)]
(build / "sprites.bin").write_bytes(b"".join(obj))


def landmarks(stage, cells, attr):
    # Each 16×16 fixture is a native illustration in Venue-Fixtures.
    # Reflections take place on the tile map. Keep the center walkable.
    def mount(id, x, y, ink=1, left=False, up=False):
        assert 0 <= x <= 18 and 1 <= y <= 15 and 0 <= id < 24
        for row in range(2):
            for col in range(2):
                i = (y+row)*32+x+col
                cells[i] = 144+4*id+2*(row^up)+(col^left)
                attr[i] = ink+32*left+64*up

    def pair(id, x, y, ink=1, up=False):
        mount(id, x, y, ink, False, up)
        mount(id, 18-x, y, ink, True, up)

    if stage == 0:
        pair(0, 0, 1)
        pair(1, 4, 1, 2)
        pair(2, 0, 14)
    elif stage == 1:
        pair(3, 0, 1)
        pair(3, 0, 15, up=True)
        pair(5, 4, 1)
        pair(4, 5, 15, 2)
    elif stage == 2:
        pair(6, 0, 1)
        pair(6, 0, 15, up=True)
        pair(7, 4, 1, 2)
        pair(7, 4, 15, 2, True)
        pair(8, 2, 5, 0)
        pair(8, 2, 11, 0)
    elif stage == 4:
        pair(11, 0, 1)
        pair(9, 4, 1, 2)
        pair(10, 0, 5)
        pair(10, 0, 11)
    elif stage == 5:
        pair(12, 0, 1)
        mount(13, 9, 1, 2)
        for y in (3, 5, 7, 9, 11, 13, 15):
            pair(14, 0, y)
    elif stage == 6:
        pair(15, 0, 1, 2)
        pair(15, 0, 15, 2, True)
        for y in (4, 8, 12):
            pair(16, 0, y)
        mount(17, 4, 6, 0)
        mount(17, 14, 10, 0, True)
    elif stage == 7:
        pair(20, 0, 1)
        pair(20, 0, 15, up=True)
        pair(18, 4, 1, 2)
        pair(18, 4, 15, 2, True)
        pair(19, 0, 8)
    elif stage == 8:
        pair(22, 0, 1)
        mount(21, 9, 1, 2)
        pair(23, 0, 13)
        pair(7, 4, 15, 2, True)


def arena(stage):
    """One map and its attributes. All interior floor markings are walkable."""
    cells = [0] * (18 * 32)
    attr = [0] * (18 * 32)
    attr[:20] = [4]*5 + [5]*8 + [3]*7
    attr[17*32:17*32+20] = [6]*5 + [7]*5 + [3]*2 + [5]*2 + [6]*6
    for y in range(1, 17):
        for x in range(20):
            u, v = min(x, 19-x), min(y-1, 16-y)
            tile = [1,1,1,2,1,3,1,1,1,1,2][(x*11 + y*17 + x*y*7 + stage*19) % 11]
            if stage == 0:
                if (u, v) in ((2,2),(2,5),(5,2),(5,5)):
                    tile = 7
                if u == 8 and v == 6:
                    tile = 16
                if u == 9 and v == 7:
                    tile = 15
            elif stage == 1:
                if v in (3,5):
                    tile = 18 if u % 4 else 17
                elif v == 4 and u % 4 == 0:
                    tile = 19
                elif (u,v) in ((4,1),(4,7)):
                    tile = 15
            elif stage == 2:
                if u in (3,7):
                    tile = 19 if v != 4 else 17
                elif v == 4:
                    tile = 18
                if u+v == 14:
                    tile = 16
                if (u,v) in ((1,1),(5,6)):
                    tile = 7
            elif stage == 4:
                tile = 18 if v == 3 and 2 <= u <= 5 else 1
                if (u,v) in ((3, 2), (7, 6)):
                    tile = 3
            elif stage == 5:
                tile = 19 if u == 4 and 3 <= v <= 7 else 1
                if (u,v) == (4, 3):
                    tile = 17
                if u + v == 9 and 4 < u < 9:
                    tile = 16
            elif stage == 6:
                if v == 1 and u in (2, 3, 6, 7):
                    tile = 18
            elif stage == 7:
                tile = 1
                if (u, v) in ((2, 6), (3, 4), (5, 3), (7, 2)):
                    tile = 7
            elif stage == 8:
                tile = 1
                if u+v in (6, 8) and 1 <= v <= 5:
                    tile = 16
                elif (u,v) in ((8, 6), (9, 7)):
                    tile = 15
            if u == 0:
                tile = 10
            if v == 0:
                tile = 9 if u in (3,9) else (12 if stage else 8)
            if not u and not v:
                tile = 11
            palette = 2 if tile == 9 else 1 if 8 <= tile <= 12 else 0
            flips = (32 if x >= 10 else 0) + (64 if y > 8 else 0)
            if stage == 3:
                # Plank joints, freight bumpers, amber stripes and three
                # matching hatch pairs. A broad empty lane crosses the room.
                tile, palette = 1, 0
                if v == 0:
                    tile = 11 if not u else 8
                    palette = 1
                    if 3 <= u <= 6:
                        tile, palette = 138 + u - 3, 2
                    if u == 9:
                        tile, palette = 136 + (x >= 10), 2
                        flips &= 64
                elif u == 0:
                    tile, palette = 10, 1
                elif u in (4, 8) and v in (2, 3, 4, 5):
                    tile = 19
                elif u in (3, 6) and v == 1:
                    tile = 142
                elif u == 1 and v in (4, 5):
                    tile, palette = 142, 1
                if u <= 1 and y in (2, 3, 8, 9, 14, 15):
                    tile = 128 + u + 2*(y%2) + 4*(x >= 10)
                    palette, flips = 2, 32 if x >= 10 else 0
            cells[32*y+x] = tile
            attr[32*y+x] = palette | flips
    landmarks(stage, cells, attr)
    return bytes(cells + attr)


(build / "boards.bin").write_bytes(b"".join(arena(i) for i in range(9)))


def rgb15(rgb):
    r, g, b = (int(rgb[k:k+2], 16) >> 3 for k in (0,2,4))
    return (r | (g << 5) | (b << 10)).to_bytes(2, "little")


floors = [
    ["1c1932 2b2946 405071 67f9f7", "15172d 364066 8378b2 67f9f7", "15172d 5f506d f7bc5a 67f9f7"],
    ["24192f 392540 75415b 67f9f7", "24162e 6b3250 c95569 67f9f7", "24162e 966064 ffb44c 67f9f7"],
    ["141c32 20344a 455970 67f9f7", "161b2e 405672 708299 67f9f7", "161b2e 92443c ff854a 67f9f7"],
    ["131e2d 1a3342 33515d 67f9f7", "10182a 304454 5c8586 67f9f7", "131e2d 544342 ffa948 67f9f7"],
    ["10142b 192544 303c61 67f9f7", "11142b 423a69 9386c4 67f9f7", "10142b 473f73 f4ae59 67f9f7"],
    ["281b24 3a2532 6d4754 67f9f7", "251924 724139 a16b48 67f9f7", "251924 8c5335 ffd971 67f9f7"],
    ["122528 223938 3f5543 67f9f7", "122528 526144 98835a 67f9f7", "122528 6c3a2e ff9357 67f9f7"],
    ["211633 322347 543467 67f9f7", "1c1631 623d76 9d69bf 67f9f7", "211633 8b4266 f6b563 67f9f7"],
    ["1d182b 31263d 644762 67f9f7", "1d182b 775234 ba7748 67f9f7", "1d182b 855536 ffcf60 67f9f7"],
]
interface = [
    "110f25 393956 9c9ebb fff2ce", "110f25 493049 c8415b ff7581",
    "110f25 4d3646 d58b42 ffda69", "110f25 2c3752 55adc9 78ffec",
    "110f25 392c56 9768c9 dfa5ff"
]
actors = [
    "000000 503030 b86838 ffe0a0", "000000 503030 b86838 ffd048",
    "000000 24152e 68b161 d3f77a", "000000 581850 d65092 ffa7d0",
    "000000 561c32 dd5337 ffcc54", "000000 45132e ff8a54 fff3be",
    "000000 703b91 dca3ee fff6dc", "000000 392257 9975d8 f6d7ff",
]


def ramps(colors):
    return b"".join(rgb15(c) for row in colors for c in row.split())


def pairs(angles, radius):
    return bytes((int(round(f(2*math.pi*i/angles)*radius)) & 255)
                 for i in range(angles) for f in (math.cos, math.sin))


# Four eight-bar bass parts. One cell is a pulse, '-' leaves the effects
# exposed. The motifs answer in a different register every four bars.
notes = "- G2 A2 Bb2 B2 C3 D3 E3 F3 G3 A3 Bb3 B3 C4 D4 E4".split()
pitch = [0, 43, 45, 46, 47, 48, 50, 52, 53, 55, 57, 58, 59, 60, 62, 64]
parts = [
    # Warm-up in A minor
    """A2 - E3 - A3 E3 - G3    A2 - - E3 C3 - E3 -
       G2 - D3 G3 - D3 - B2    C3 - G3 - B2 - - E3
       A2 - E3 - A3 - G3 E3    A2 C3 - E3 - - G3 -
       D3 - A3 - G3 F3 - D3    E3 - - B2 E3 - - -""",
    # The freight shift, a broken pulse around D
    """D3 - D3 A3 - F3 - C3    D3 - - A2 D3 - - F3
       G2 - D3 - - G3 D3 -    A2 E3 - C3 - E3 - -
       D3 - F3 A3 - D4 - A3    C3 - G3 - E3 - - D3
       G2 - - D3 - G3 F3 D3    A2 - A2 E3 - - C3 -""",
    # Last Call, short syncopated climbs with a long rest
    """G2 D3 - G3 - D3 G2 -    Bb2 - D3 - G3 A3 - F3
       C3 - G3 C4 - G3 - C3    D3 - A3 - - - - -
       G2 D3 - G3 - Bb3 G3 -   F3 - C3 - F3 A3 - C4
       C3 - E3 G3 - C4 - E3    D3 - A3 D4 - - F3 -""",
    # Boss ostinato, silence around the high answering notes
    """D3 - - D3 A2 - D3 -     F3 - - A3 - - E3 -
       D3 - D3 - A2 - D3 -     F3 G3 - F3 - - - A2
       D3 - - D3 A2 - D3 -     F3 - - C4 - - G3 -
       Bb2 - D3 - G2 - D3 -    A2 - E3 - A3 - - -""",
]
assert len(notes) == len(pitch) and all(len(part.split()) == 64 for part in parts)
wave_words = [0] + [round(2048 - 65536 / (440*2**((m-69)/12))) for m in pitch[1:]]


with (build / "assets.inc").open("w") as asm:
    def data(label, values):
        print(f"{label}:", file=asm)
        for i in range(0, len(values), 16):
            print("    db " + ",".join(map(str, values[i:i+16])), file=asm)
    print('PUSHS\nSECTION "Court inks", ROMX, BANK[SURVIVAL_ART]', file=asm)
    data("BgRamps", b"".join(ramps(floor + interface) for floor in floors))
    data("ObjRamps", ramps(actors))
    print("POPS", file=asm)
    data("Orbit", pairs(64, 20))
    data("BlastVectors", b"".join(pairs(8, r) for r in range(4, 41, 4)))
    data("BlastInlay", b"".join(
        bytes((int(round(f(2*math.pi*(i+.5)/8)*(r-1))) & 255)
              for i in range(8) for f in (math.cos, math.sin))
        for r in range(4, 41, 4)))
    data("HeroRamps", ramps(actors[:2] + [
        "000000 382456 62cef2 efffff", "000000 382456 88f7ff ffffff",
        "000000 5a172a fc5163 fff1db", "000000 5a172a fc5163 fde2ad",
        "000000 493851 bd8fae f8e4dc", "000000 493851 bd8fae ffdb95",
        "000000 822c33 ff8e43 fff49f", "000000 822c33 ff9b43 ffffd3",
    ]))
    data("NovaGauge", bytes((240-t)*32//240 for t in range(241)))
    data("Seconds", bytes((i//10)*16 + i%10 for i in range(100)))
    print('PUSHS\nSECTION "Court score", ROMX, BANK[SURVIVAL_ART]', file=asm)
    data("BassPitch", b"".join(word.to_bytes(2, "little") for word in wave_words))
    data("SetList", bytes(notes.index(note) for part in parts for note in part.split()))
    print("POPS", file=asm)
