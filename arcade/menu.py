"""Pack the project's Aseprite type and character art for the arcade menu."""
from pathlib import Path
import subprocess
import sys

from PIL import Image

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))
from compile_art import encode_card, plate_footer
from interface import FONT, key, lettering

BUILD = Path("build/arcade")
COLORS = [
    ("131126", "131126", "494368", "fff5e0"),  # rest
    ("131126", "ffcf68", "e29255", "ffdb73"),  # title, arrow and keys
    ("131126", "131126", "81769e", "b4add1"),  # rest detail
    ("493078", "ffdb73", "ac79e3", "fff4bd"),  # selection
    ("493078", "ffdb73", "ac79e3", "94ffde"),  # selection detail
    ("131126", "503030", "b86838", "ffe0a0"),  # Donut
    ("131126", "582050", "c85088", "ffa8c8"),  # Mongo
    ("131126", "403465", "7a65b2", "82f4da"),  # live accent
]


# While A or Start is held, both selected lines turn gold. Their text and
# cursor use dark ink. Releasing the pad launches the selected game.
PRESSED = [
    ("ffdb73", "783153", "a85065", "201530"),
    ("ffdb73", "783153", "a85065", "50324e"),
]


def rgb555(code):
    r, g, b = (v >> 3 for v in bytes.fromhex(code))
    return (r + (g << 5) + (b << 10)).to_bytes(2, "little")


def plates(editor):
    """Use the adventure's approved CGB art and exact shared footer pixels.

    Pad each map row for direct VRAM DMA. Each whole block is 16-byte aligned.
    """
    for name in ("Dedication", "Title"):
        out = BUILD / f"{name}.png"
        subprocess.run([editor, "-b", f"art/{name}.aseprite", "--save-as", out], check=True)
        with Image.open(out) as source:
            art = plate_footer(source.convert("RGB"), name)
            if name == "Title":
                ground = art.getpixel((0,0))
                art.paste(ground, (0,128,160,144))
                for x,icon,word in ((16,"A","PLAY"),(64,"B","ACHIEVEMENTS")):
                    for glyph,offset in ((key(icon,True),0),(lettering(word),12)):
                        for yy in range(8):
                            for xx in range(glyph.width):
                                v = glyph.getpixel((xx,yy))
                                if offset and v or not offset and v == 0:
                                    art.putpixel((x+offset+xx,132+yy),(255,239,188) if offset else (215,149,88))
            plate = encode_card(art, name)
        yield name+"Colors", plate[:64]
        for start, part in ((64, "Map"), (424, "Attrs")):
            yield name+part, b"".join(plate[i:i+20] + bytes(12)
                                       for i in range(start, start + 360, 20))
        size = int.from_bytes(plate[784:786], "little")
        assert size == len(plate[786:]) <= 4096 and not size % 16
        yield name+"Tiles", plate[786:]
        yield name+"End", b""


def compile_menu(editor):
    sheet = BUILD / "dungeon.png"
    subprocess.run([editor, "-b", "art/Dungeon-Tiles.aseprite", "--save-as", sheet], check=True)
    with Image.open(sheet) as image:
        atlas = image.convert("L")

    def original(tile):
        x, y = (tile % 16) * 8, (tile // 16) * 8
        return tuple(tuple(atlas.getpixel((x + c, y + r)) // 85 for c in range(8))
                     for r in range(8))

    def custom(rows):
        pixels = tuple(tuple(map(int, row)) for row in rows.split())
        assert len(pixels) == 8 and all(len(r) == 8 and max(r) < 4 for r in pixels)
        return pixels

    def pack(grid):
        return bytes(sum(((v >> plane) & 1) << (7 - x) for x, v in enumerate(row))
                     for row in grid for plane in (0, 1))

    # Character codes double as tile indices. All menu art is background.
    tiles = [original(13)] * 224
    for n, ch in enumerate("ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"):
        tiles[ord(ch)] = original(31 + n)
    tiles[1:5] = [original(n) for n in range(96, 100)]
    tiles[5] = original(142)
    tiles[39] = custom("00033000 00033000 00330000 00000000 00000000 00000000 00000000 00000000")
    tiles[7] = custom("00000000 00000000 00000000 11111111 00000000 00000000 00000000 00000000")
    tiles[8] = custom("00000000 00000000 00000000 11122332 00000000 00000000 00000000 00000000")
    tiles[9] = custom("00000000 00000000 00000000 00010000 00011000 00011100 00011110 00011111")
    tiles[12] = custom("00011111 00011110 00011100 00011000 00010000 00000000 00000000 00000000")
    tiles[10] = custom("00030000 00333000 03333300 33333330 00333000 00333000 00333000 00000000")
    tiles[11] = custom("03333330 33300333 33033033 33033033 33000033 33033033 33033033 03333330")

    badges = BUILD / "badges.png"
    subprocess.run([editor, "-b", "arcade/Channel-Badges.aseprite", "--sheet-type", "vertical",
                    "--sheet", badges, "--data", BUILD / "badges.json"], check=True)
    motion = bytearray()
    with Image.open(badges) as image:
        assert image.size == (48, 64)
        cells = image.convert("L")
        assert set(cells.get_flattened_data()) == {0, 85, 170, 255}
        for n in range(3):
            for frame in range(4):
                for part in range(4):
                    x, y = n * 16 + part % 2 * 8, frame * 16 + part // 2 * 8
                    cell = tuple(tuple(cells.getpixel((x+i, y+j)) // 85
                                       for i in range(8)) for j in range(8))
                    if frame:
                        motion.extend(pack(cell))
                    else:
                        tiles[96 + 4*n + part] = cell

    # Use the adventure's 3 x 5 lettering for static verbs. Keep scores
    # and the names of the three games at the large, full tile size.
    def small(start, phrase):
        phrase = phrase.ljust(len(phrase) + len(phrase) % 2)
        labels = []
        for offset in range(0, len(phrase), 2):
            a, b = (FONT[ch].split("/") for ch in phrase[offset:offset+2])
            lines = ["00000000"] * 2 + [x+"0"+y+"0" for x, y in zip(a, b)] + ["00000000"]
            labels.append(start + offset//2)
            tiles[labels[-1]] = custom(" ".join(lines).replace("1", "3"))
        return labels

    grid = bytearray(32 * 18)
    attrs = bytearray(32 * 18)

    def put(x, y, text, ink):
        data = text.encode("ascii") if isinstance(text, str) else bytes(text)
        assert x >= 0 and x + len(data) <= 20
        start = 32 * y + x
        grid[start:start+len(data)] = data
        attrs[start:start+len(data)] = bytes([ink]) * len(data)

    put(0, 1, [1, 2], 5)
    put(0, 2, [3, 4], 5)
    put(3, 1, "GODDAMNIT DONUT", 1)
    put(18, 2, [5], 6)
    put(7, 2, "ARCADE", 7)
    put(2, 2, [7, 7, 7, 7, 8], 7)
    put(13, 2, [8, 7, 7, 7, 7], 7 | 32)

    # Five by seven display capitals, packed into 16 tiles per title.
    alphabet = dict(zip("ABCDEFGHIJKLMNOPQRSTUVWXYZ", (
        "0e11111f111111","1e11111e11111e","0f10101010100f","1e11111111111e",
        "1f10101e10101f","1f10101e101010","0f10101711110f","1111111f111111",
        "0e04040404040e","0702020212120c","11121418141211","1010101010101f",
        "111b1515111111","11191513111111","0e11111111110e","1e11111e101010",
        "0e11111115120d","1e11111e141211","0f10100e01011e","1f040404040404",
        "1111111111110e","11111111110a04","1111111515150a","11110a040a1111",
        "11110a04040404","1f01020408101f")))
    def label(start, text):
        rows = [""] * 8
        for ch in text:
            for y in range(7):
                glyph = bytes.fromhex(alphabet[ch])[y] if ch != " " else 0
                rows[y] += ("000" if ch == " " else f"{glyph:05b}"+"0")
        assert len(rows[0]) <= 128
        for i in range(16):
            tiles[start+i] = custom(" ".join(r.ljust(128,"0")[i*8:i*8+8].replace("1","3") for r in rows))
        return range(start, start+16)

    for n,(title,ink) in enumerate(zip(("MAGIC MISSILE MAYHEM", "ROYAL COURT CHAOS",
                                          "PRINCESS PUDDLE JUMPER"), (7,6,5))):
        y,icon = 4+n*3,96+4*n
        put(0,y,[9],0)
        put(0,y+1,[12],0)
        put(1,y,[icon,icon+1],ink)
        put(1,y+1,[icon+2,icon+3],ink)
        put(3,y,label(128+16*n,title),0)
        put(3,y+1,small(108,"NEW GAME"),2)
        put(9,y+1,small(123,"BEST"),2)
        put(12,y+1,"0000000",2)
    small(112,"ROOM  ")
    small(115,"WAVE  ")
    small(118,"BOARD ")
    small(176,"CLEARED ")
    tiles[13] = custom("03333330 33000333 33033033 33000333 33033033 33000333 33333333 03333330")
    tiles[14] = custom("00000000 00000000 00000000 00000000 00000000 00000000 00000000 00000000")
    put(1,13,[7]*8+[8],7)
    put(10,13,[8]+[7]*8,7|32)
    put(1,14,[11],1)
    put(3,14,"MAP",0)
    put(11,14,[13],1)
    put(13,14,"TITLE",0)
    put(2,16,small(180,"SELECT  ACHIEVEMENTS"),2)
    put(13,16,[195],1)
    put(15,16,[48,198,57],7)
    small(202,"DONE")
    small(204,"NEXT")
    small(206,"LOCKED")
    tiles[201] = custom("00000000 00000000 00020000 00232000 00020000 00000000 00000000 00000000")
    for i,pattern in enumerate((
        "00000000 00000000 00000000 00220220 00000000 00000000 00000000 00000000",
        "00000000 00000003 00000033 30000330 33003300 03333000 00330000 00000000",
        "00000000 00222000 02000200 02222200 02202200 02222200 00000000 00000000",
        "00030000 30030030 33030330 33333330 03333300 00000000 03333300 00000000",
        "00000000 00030000 00333000 03333300 00333000 00030000 00000000 00000000",
        "00000000 00333000 03000300 00003000 00030000 00000000 00030000 00000000",
        "00000000 00000300 00003000 00030000 00300000 03000000 00000000 00000000",
        "00020000 00000000 00020000 00000000 00020000 00000000 00020000 00000000")):
        tiles[192+i] = custom(pattern)

    variants = bytearray()
    for n in range(3):
        attribute = attrs.copy()
        start = (4 + 3 * n) * 32
        attribute[start] = attribute[start+32] = 1
        attribute[start+3:start+19] = bytes([3]) * 16
        attribute[start+35:start+51] = bytes([4]) * 16
        variants.extend(attribute)
    with (BUILD / "menu.inc").open("w") as f:
        for label, data in (
                ("MenuTiles", b"".join(map(pack, tiles))),
                ("MenuMap", grid), ("MenuAttributes", variants),
                ("MenuColors", b"".join(rgb555(code) for colors in COLORS for code in colors)),
                ("PressedColors", b"".join(rgb555(code) for colors in PRESSED for code in colors)),
                ("BadgeMotion", motion),
                *plates(editor)):
            print(label + ":", file=f)
            for i in range(0, len(data), 16):
                print("    db " + ",".join(f"${v:02x}" for v in data[i:i+16]), file=f)


if __name__ == "__main__":
    compile_menu(sys.argv[1])
