"""Pack the project's Aseprite type and character art for the arcade menu."""
from pathlib import Path
import subprocess
import sys

from PIL import Image

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))
from compile_art import encode_card, plate_footer
from interface import FONT

BUILD = Path("build/arcade")
COLORS = [
    ("131126", "131126", "494368", "fff5e0"),  # rest
    ("131126", "ffcf68", "e29255", "ffdb73"),  # title, arrow and keys
    ("131126", "131126", "494368", "b4add1"),  # rest detail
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
            plate = encode_card(plate_footer(source.convert("RGB"), name), name)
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
    tiles = [original(13)] * 128
    for n, ch in enumerate("ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"):
        tiles[ord(ch)] = original(31 + n)
    tiles[1:5] = [original(n) for n in range(96, 100)]
    tiles[5] = original(142)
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

    games = (("MAGIC PLATFORMER", "TRAP - POP", 7), ("ARCADE SURVIVAL", "DASH, NOVA", 6),
             ("DUNGEON CROSSING", "HOP - RIDE", 5))
    for n, (title, hint, ink) in enumerate(games):
        y = 4 + 3 * n
        icon = 96 + n * 4
        put(0, y, [9], 0)
        put(0, y + 1, [12], 0)
        put(1, y, [icon, icon+1], ink)
        put(1, y + 1, [icon+2, icon+3], ink)
        put(3, y, title, 0)
        put(3, y + 1, small(108+5*n, hint), 2)
        put(9, y + 1, small(123, "BEST"), 2)
        put(12, y + 1, "0000000", 2)
    put(1, 13, [7] * 8 + [8], 7)
    put(10, 13, [8] + [7] * 8, 7 | 32)
    put(1, 14, [10], 1)
    put(2, 14, [10], 1 | 64)
    put(4, 14, "CHOOSE", 0)
    put(13, 14, [11], 1)
    put(15, 14, "PLAY", 0)
    put(1, 16, "SELECT", 1)
    put(8, 16, "RETURN HERE", 0)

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
