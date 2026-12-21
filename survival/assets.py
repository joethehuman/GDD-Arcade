"""Native 8x8 graphics, field layouts and motion tables for Arcade Survival."""

import math
from pathlib import Path
import subprocess
import sys

from PIL import Image

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "art"))
from interface import FACE_LETTERS, UI_INKS, UI_LILAC, UI_NIGHT, face_button
from royal_inks import DONUT, GOLD

from arrangements import score
from inlays import quarters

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
bg = [bytes(16)] * 254
bg[48:58] = [master(i) for i in range(57, 67)]
bg[65:91] = [master(i) for i in range(31, 57)]
bg[26:28] = [master(26), master(27)]
# Inlays use 0–2 only. The fourth floor ink belongs to live pickups.
bg[2] = cell("00000000/00000000/00000000/00001110/00001000/00001000/00000000/00000000")
bg[3] = cell("00000000/00000000/00000110/00011000/00000000/00110000/00000000/00000000")
# Sleeper, bevel, top drape and a four-pointed fleck.
bg[4] = cell("00000000/11111111/01000001/01000001/01000001/01000001/11111111/00000000")
bg[6] = cell("11111111/22222222/11111111/21111112/12211221/01122110/00011000/00000000")
bg[7] = cell("00000000/00010000/00010000/01121100/00010000/00010000/00000000/00000000")
bg[8] = cell("11111111/22222222/11111111/00000000/00000000/00000000/00000000/00000000")
bg[9] = cell("11111111/22111122/11222211/01211210/00122100/00011000/00000000/00000000")
bg[10] = cell("12100000/12100000/12100000/11110000/11210000/12100000/12100000/12100000")
bg[11] = cell("11111111/12222222/12111111/12110000/12110000/12100000/12100000/12100000")
bg[12] = cell("11111111/22211222/21112221/11122211/11111111/00000000/00000000/00000000")
bg[13] = cell("00000000/00011111/00100000/01000000/01001111/01001000/01001000/01001000")
bg[14] = cell("00000000/11111111/00000000/00000000/11111111/00000000/00000000/00000000")
bg[15] = cell("00000000/00001000/00010100/00100010/01000001/00100010/00010100/00001000")
bg[16] = cell("10000000/01000000/00100000/00010000/00001000/00000100/00000010/00000001")
bg[17] = cell("00001000/00001000/00001000/00011100/11110111/00011100/00001000/00001000")
bg[18] = cell("00000000/00000000/00000000/00000000/11111111/00000000/00000000/00000000")
bg[19] = cell("00001000/00001000/00001000/00001000/00001000/00001000/00001000/00001000")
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
# A matched crest in the counter and above a priority target. Keep all
# three points distinct against both metal armor and a dark arena.
assert not any(bg[61]) and not any(bg[253])
bg[61] = cell("00000000/00030000/30030030/33333330/23232320/03333300/02222200/00000000")
bg[253] = cell("00333000/03222300/32030230/32333230/32030230/03222300/00333000/00000000")
# Rank editor. Up/down to choose, then the two horizontal arrowheads.
bg[59] = cell("00030000/00333000/03333300/00000000/03333300/00333000/00030000/00000000")
bg[60] = cell("00000000/00003000/00033000/00333000/00033000/00003000/00000000/00000000")
bg[62] = cell("00000000/00300000/00330000/00333000/00330000/00300000/00000000/00000000")
bg[94] = cell("00000000/00000000/00000000/00330000/00000000/00000000/00000000/00000000")
bg[95] = cell("00000000/00000000/00000000/11111111/00000000/00000000/00000000/00000000")
for num, key in enumerate(("A", "B")):
    bg[96 + num] = cell(face_button(key))
    # A hollow, dim key beside the meter is unavailable until it fills.
    dim = ["10" + row.replace("1", "2") + "01" for row in FACE_LETTERS[key]]
    bg[109 + num] = cell(["01111110", *dim, "01111110", "00000000"])
bg[98] = cell("00000000/00000000/00000000/00030000/00000000/00000000/00000000/00000000")
bg[99] = cell("00000000/33211233/33322333/02333320/00233200/00022000/00000000/00000000")
bg[100] = cell("00000000/00022000/00233200/02333320/33322333/33211233/00000000/00000000")
bg[101] = cell("00000000/00000000/00333300/03222230/03222230/00333300/00000000/00000000")
bg[102] = cell("00022000/00200200/02000020/02000020/02000020/02000020/00200200/00022000")
# The filled HUD chip leaves a gutter even when all five are lit.
bg[111] = cell("00033000/00333300/03333330/03311330/03311330/03333330/00333300/00033000")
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


cast = artwork("Arena-Cast", (32, 32))
fx = artwork("Court-FX", (64, 32))
bg[20:22] = [master(i, fx) for i in (3, 4)]
bg[35] = master(30, fx)
# Objects may select either unsigned bank. Reuse the empty punctuation
# slots for a second lock and angular dash fragments. Leave the old
# split crest slots blank. All three Mongos share the original 142–143.
# These slots are below the replaceable dock range and the signed cards.
assert not any(any(bg[n]) for n in (36, 63, 64, 91, 92, 93))
assert [master(i, fx) for i in (24, 25)] == [master(142), master(143)]
bg[36] = master(15, cast)
bg[91:94] = [master(i, fx) for i in (11, 12, 13)]
champions = artwork("Pit-Champions", (64, 80))
bg[121:124] = [master(i, cast) for i in (0, 2, 4)]
bg[124:128] = square(champions, 0)

# Stage 9 owns the upper scenery window while the other eight arenas
# are off screen. Use one aligned transfer. Keep signed card ink, pickups,
# both HUDs, the original bosses and the complete bank-1 sheet resident.
scythe = artwork("Scythe", (96, 48))
quill = artwork("Quill", (32, 16))
ruins = artwork("Hunting-Grounds", (64, 32))
hunt = [master((pose//4*3+y)*12 + pose%4*3+x, scythe)
        for pose in range(8) for y in range(3) for x in range(3)]
hunt += [master(i, quill) for i in range(8)]
for index in range(8):
    hunt.extend(square(ruins, index))
assert len(hunt) == 112
assert not any(a & b for tile in hunt[80:] for a, b in zip(tile[::2], tile[1::2]))
(build / "grounds.bin").write_bytes(b"".join(hunt))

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
# Paired chevrons contract rather than blinking out. Keep a strong
# lower plane to show the direction even in the dim interval.
bg[240] = cell("32000023/23200232/02322320/00233200/00233200/02322320/23200232/32000023")
bg[241] = cell("00000000/02000020/00200200/00033000/00033000/00200200/02000020/00000000")
arrow = ["00330000", "00033000", "00003300", "00000330",
         "00000330", "00003300", "00033000", "00330000"]
dim_arrow = ["00000000", "00220000", "00022000", "00003300",
             "00003300", "00022000", "00220000", "00000000"]
bg[242], bg[243] = cell(arrow), cell(dim_arrow)
bg[244], bg[245] = (cell([r[::-1] for r in a]) for a in (arrow, dim_arrow))
bg[246] = cell("33300000/00303030/33300300/30003030/33300000/00000000/33333330/00000000")
bg[247] = cell("33300000/00303030/33300300/00303030/33300000/00000000/33333330/00000000")
# Velvet cord, footlights, checker, rivet, parapet and ring hairline.
bg[248] = cell("12100000/12100000/11110000/11211000/11121000/11121000/11110000/12100000")
bg[249] = cell("11111111/12211111/12211111/11111111/00000000/00000000/00000000/00000000")
bg[250] = cell(["11111111"]*8)
bg[252] = cell("00000000/00111100/01000010/01011010/01011010/01000010/00111100/00000000")
bg[5] = cell("11111111/12221122/12221122/11111111/11112111/11211111/00000000/00000000")
bg[251] = cell("11111111/00000000/11111111/00000000/00000000/00000000/00000000/00000000")
(build / "hatches.bin").write_bytes(b"".join(b"".join(pose) for pose in poses))
(build / "tiles.bin").write_bytes(b"".join(bg))
obj = [master(i) for i in range(144)]
# Bright head and taper, followed by the collector glints, Nova,
# the two common warnings, the star, impact, debris and trail.
for index, tile in enumerate((0, 1, 13, None, None, None, 9, 10, 2, 3, 24,
                              None, None, None, 16, 17, 23, None, 78, 79, 7, 6,
                              136, 137, None, None, 4, 140, 139, 5, None, 141)):
    if tile is not None:
        obj[tile] = master(index, fx)
for i, tile in enumerate((18, 11, 19, 12, 14, 15, 22, 25, 26, 27, 76, 77)):
    obj[tile] = master(i, cast)
# The three-stripe shield uses the former target slot in OBJ bank 1.
obj[8] = cell("33333333/31313123/31313123/31313123/32222223/03122130/00333300/00033000")
obj[138] = cell("00000000/00000000/00032000/00233000/00022000/00000000/00000000/00000000")
# Four poses per boss view. Leave player tiles 80–103 and Mongo 142–143 intact.
for view, start in enumerate((28, 44, 60, 104, 120)):
    for pose in range(4):
        at = start + 4*pose
        obj[at:at+4] = square(champions, 4*view + pose)
assert obj[80:104] == [master(i) for i in range(80, 104)]
assert obj[142:144] == [master(i) for i in (142, 143)]
# Reuse the unused part of VRAM bank one for the nine floor seals.
# tileEdit only replaces a tile ID, so pickups MUST agree in both
# banks. Reflection is safe because the cuts are symmetric.
obj[20:22] = bg[20:22]
INLAY = len(obj)
obj.extend(cell(tile) for tile in quarters())
assert INLAY == 144 and len(obj) == 216


def stride(start, feet):
    """Keep the approved head, crown and coat. Redraw just the moving paws."""
    def texel(x, y):
        tile = obj[start + (y//8)*2 + x//8]
        bit = 7 - (x % 8)
        return str(sum(((tile[(y%8)*2+n] >> bit) & 1) << n for n in (0, 1)))
    rows = ["".join(texel(x, y) for x in range(16)) for y in range(16-len(feet))]
    rows += feet
    for y in (0, 8):
        for x in (0, 8):
            obj.append(cell([r[x:x+8] for r in rows[y:y+8]]))


# 216–239, two passing positions for each approved facing.
stride(80, ["0001222222233100", "0001331111133100", "0000111000013310", "0000000000000000"])
stride(80, ["0000122222233100", "0000012211331000", "0000133100133100", "0000000000000000"])
stride(88, ["0000122233112221", "0000133112222210", "0000133101133100", "0000000000000000"])
stride(88, ["0000122233112221", "0000123112222110", "0000133101133100", "0000011000000000"])
stride(96, ["0000122333321000", "0000122332211000", "0000013301331000", "0000011100111000"])
stride(96, ["0000122333321000", "0000122332211000", "0000133100131000", "0000111000111000"])
# 240–251, stretched follow-through at dash speed.
stride(80, ["0012222211133310", "0012222211133331", "0133222222331110",
            "0011113311100000", "0000011100000000", "0000000000000000"])
stride(88, ["0000122233311121", "0000122233112221", "0001221112222210",
            "0001331001133100", "0000110000111000"])
stride(96, ["0000113333331100", "0001222333322100", "0013222332223100",
            "0013311111133100", "0001100000011000"])
# The crouched arrival of each small pursuer lasts five frames.
assert len(obj) == 252
obj += [master(i, cast) for i in (12, 13, 14)]
obj.append(master(5, fx))
assert len(obj) == 256 and all(len(t) == 16 for t in obj)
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
        pair(2, 0, 15)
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
        # Both sets of broadcast fittings stay on the bill for Last Call.
        pair(22, 0, 1)
        pair(18, 4, 1, 2)
        mount(21, 9, 1, 2)
        pair(23, 0, 3, up=True)
        pair(19, 0, 8, 2)
        pair(23, 0, 13)
        pair(20, 0, 15, up=True)
        pair(7, 4, 15, 2, True)
    elif stage == 8:
        # IDs 16..23 map to slots 208..239 in the local scenery window.
        # Preserve open lanes at the center and every warning position.
        for x in (2, 6, 8):
            pair(18, x, 1)
        pair(16, 0, 1)
        pair(16, 4, 1)
        mount(19, 9, 1, 2)
        for y in (3, 13):
            pair(17, 0, y, 2)
        mount(18, 0, 5)
        mount(18, 18, 11, 1, True)
        for x in (2, 8):
            pair(22, x, 15, 2)
        pair(20, 0, 15)
        pair(20, 6, 15)
        mount(20, 14, 15, 1, True)
        mount(22, 4, 15, 2)
        mount(21, 3, 6, 0)
        mount(21, 14, 11, 0)
        mount(23, 15, 3, 1, True)
        mount(23, 2, 13, 1)


def arena(stage):
    """One map and its attributes. All interior floor markings are walkable."""
    cells = [0] * (18 * 32)
    attr = [0] * (18 * 32)
    # The opening banner uses gold from the very first frame.
    attr[:20] = [4]*4 + [5]*16
    # Gold keycaps. The two action names and their meters keep their own colors.
    attr[17*32:17*32+20] = [5] + [6]*4 + [3, 5] + [7]*4 + [5]*3 + [6]*6
    for y in range(1, 17):
        for x in range(20):
            u, v = min(x, 19-x), min(y-1, 16-y)
            tile, palette = 1, 0
            flips = (32 if x >= 10 else 0) + (64 if y > 8 else 0)
            if stage == 0:
                if (u, v) in ((2,3), (6,2), (5,6)):
                    tile = 7
                if u+v == 11 and 4 <= u <= 7:
                    tile = 16
                if u == 8 and v == 4:
                    tile = 15
            elif stage == 1:
                if v in (3,5):
                    tile = 18 if u % 4 else 17
                elif v == 4 and u % 4 == 0:
                    tile = 19
                if (u, v) in ((2, 2), (6, 6)):
                    tile = 252
                if v <= 1 and u >= 2:
                    tile = 250 if (u+v)%2 else 1
            elif stage == 2:
                if u in (2, 3):
                    tile = 19
                elif v in (2, 5):
                    tile = 18 if u != 6 else 17
                elif v in (3,4) and u == 6:
                    tile = 19
                elif (u, v) in ((5, 6), (8, 4)):
                    tile = 252
            elif stage == 4:
                if (u, v) in ((3, 2), (7, 5), (5, 6)):
                    tile = 7
                if (u, v) in ((5, 3), (7, 1), (3, 5)):
                    tile = 3
                if u >= 8 and v == 2:
                    tile = 14
                if (u, v) == (7, 2):
                    tile = 13
            elif stage == 5:
                if u == 4:
                    tile = 19 if v != 4 else 17
                if u+v == 10 and 4 < u < 9:
                    tile = 16
                if u in (2,3) and (u+v)%2:
                    tile = 250
                if v == 1 and 5 <= u <= 7:
                    tile = 14
                if (u, v) in ((7, 7), (9, 4)):
                    tile = 15
            elif stage == 6:
                if v == 1 and u >= 2:
                    tile = 4
                if (u, v) in ((3, 2), (6, 3), (8, 5), (2, 6)):
                    tile = 3
                if (u, v) in ((4, 4), (7, 6), (9, 2)):
                    tile = 2
            elif stage == 7:
                if u+v in (8, 10) and 2 <= v <= 6:
                    tile = 16
                if (u, v) in ((6, 6), (9, 4), (3, 3)):
                    tile = 7
                if v in (1, 2) and 2 <= u <= 7 and (u+v) % 2:
                    tile = 250
                if u == 1 and 4 <= v <= 7:
                    tile = 19
            elif stage == 8:
                if (u, v) in ((2, 3), (5, 2), (7, 4), (6, 7)):
                    tile = 3
                if (u, v) in ((3, 2), (8, 3), (5, 5)):
                    tile = 2
            if not u:
                tile, palette = (248 if stage in (0,1,7) else 10), 1
            if not v:
                tile, palette = (6, 8, 12, 8, 8, 5, 5, 249, 8)[stage], 1
                if u in (3,9) and stage not in (2,7,8):
                    tile, palette = 9, 2
                elif stage == 7:
                    palette = 2
                elif stage == 8:
                    tile, palette = 5, 1
            if not u and not v:
                tile, palette = 11, 1
            if stage == 3:
                # Plank joints, freight bumpers, amber stripes and three
                # matching hatch pairs. A broad empty lane crosses the room.
                tile, palette = 1, 0
                if v == 6 and 2 <= u <= 6:
                    tile = 251
                if v in (2,5) and u in (3,7):
                    tile = 252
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
    for row in range(4):
        for col in range(4):
            i = (row+7)*32 + col+8
            cells[i] = INLAY + stage*8 + row*2 + min(col, 3-col)
            attr[i] = 8 | (32 if col >= 2 else 0)
    landmarks(stage, cells, attr)
    for tile, flags in zip(cells[32:17*32], attr[32:17*32]):
        assert (flags & 7) <= 2 and tile < len(obj if flags & 8 else bg)
    return bytes(cells + attr)


(build / "boards.bin").write_bytes(b"".join(arena(i) for i in range(9)))


def rgb15(rgb):
    r, g, b = (int(rgb[k:k+2], 16) >> 3 for k in (0,2,4))
    return (r | (g << 5) | (b << 10)).to_bytes(2, "little")


floors = [
    ["151630 202444 303860 6ffff0", "151630 373565 70669f 6ffff0", "151630 644564 e5af63 6ffff0"],
    ["1e152a 30203a 4a2d47 6ffff0", "1e152a 623149 9b4c53 6ffff0", "1e152a 885350 ed9f47 6ffff0"],
    ["111b2a 202c40 304159 6ffff0", "111b2a 394557 657886 6ffff0", "111b2a 733639 de7841 6ffff0"],
    ["101d28 182f39 254652 6ffff0", "101d28 294554 527883 6ffff0", "101d28 595052 ec9d47 6ffff0"],
    ["10132d 1d2143 303664 6ffff0", "10132d 34345f 7466a8 6ffff0", "10132d 55487d e9b468 6ffff0"],
    ["211522 322030 472838 6ffff0", "211522 613134 a16346 6ffff0", "211522 773630 edba55 6ffff0"],
    ["0c2125 183131 284438 6ffff0", "0c2125 354e3c 777350 6ffff0", "0c2125 583535 d8844c 6ffff0"],
    ["171328 282038 463047 6ffff0", "171328 624036 a46b45 6ffff0", "171328 77402f ecb552 6ffff0"],
    ["0b1c26 132932 203838 6ffff0", "0b1c26 184236 468554 6ffff0", "0b1c26 383e36 897451 6ffff0"],
]
interface = [
    *(" ".join(row) for row in UI_INKS),
    f"{UI_NIGHT} 392c56 9768c9 {UI_LILAC}"
]
actors = [
    *(" ".join(row) for row in DONUT),
    "000000 19342f 60c052 e4f983", "000000 601644 ec5398 ffd5dd",
    "000000 481028 f05838 ffe890", "000000 541530 fd9251 fff3cf",
    "000000 562675 c982f3 fff5de", "000000 282050 7a89f8 eeedff",
]


def ramps(colors):
    return b"".join(rgb15(c) for row in colors for c in row.split())


def pairs(angles, radius):
    return bytes((int(round(f(2*math.pi*i/angles)*radius)) & 255)
                 for i in range(angles) for f in (math.cos, math.sin))


# Five eight-bar bass parts. One cell is a pulse, '-' leaves the effects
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
    # A 3 + 3 + 2 tread in the overgrowth. Wait for the last pounce.
    """D3 - - A2 - - F3 -     D3 - - A2 - - E3 -
       D3 - - C3 - - G2 -     Bb2 - F3 - A2 - - -
       D3 - - A2 - - A3 -     D3 - - A2 - - G3 -
       Bb2 - - G2 - - D3 -    A2 - E3 - - - - -""",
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
    # Two palette writes shared by the inlay and lit wall fittings.
    # Warm gold during Surge and a two-step lavender wash for Nova.
    # Never change the pickup or HUD inks.
    lights = bytearray()
    for floor, _, trim in floors:
        base, lamp = (p.split()[2] for p in (floor, trim))
        for engraving, light in ((base, lamp), ("594351", "ffda72"),
                                 ("573558", "f8bff2"), ("454463", "efd8e9")):
            lights += rgb15(engraving) + rgb15(light)
    data("FloorLights", lights)
    data("Orbit", pairs(64, 20))
    data("BlastVectors", b"".join(pairs(8, r) for r in range(4, 41, 4)))
    data("BlastInlay", b"".join(
        bytes((int(round(f(2*math.pi*(i+.5)/8)*(r-1))) & 255)
              for i in range(8) for f in (math.cos, math.sin))
        for r in range(4, 41, 4)))
    # Same five palette pairs and 16-byte palette load. The crown
    # stays gold and the eyes dark across every pose. The state changes
    # read in the coat, with the muzzle left pale against busy floors.
    data("HeroRamps", ramps(actors[:2] + [
        "000000 231947 71b4df fff1cf", f"000000 231947 71b4df {GOLD}",  # dash
        "000000 500e2f ff5069 fff6e0", f"000000 500e2f ff5069 {GOLD}",  # hit
        "000000 371c48 cc91a0 ffe7cb", f"000000 371c48 cc91a0 {GOLD}",  # grace
        "000000 491744 e59753 fff9d4", f"000000 491744 e59753 {GOLD}",  # Surge
    ]))
    data("NovaGauge", bytes((240-t)*32//240 for t in range(241)))
    data("Seconds", bytes((i//10)*16 + i%10 for i in range(100)))
    print('PUSHS\nSECTION "Court score", ROMX, BANK[SURVIVAL_ART]', file=asm)
    data("BassPitch", b"".join(word.to_bytes(2, "little") for word in wave_words))
    lead_words = [0] + [round(2048 - 32768 / (440*2**((m-69)/12))) for m in pitch[1:]]
    data("LeadPitch", b"".join(word.to_bytes(2, "little") for word in lead_words))
    data("SetList", bytes(score(notes, parts)))
    print("POPS", file=asm)
