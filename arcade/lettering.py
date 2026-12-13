"""Handheld menu lettering and tile packing. Coordinates are in screen pixels.

Most labels are set once in ROM. A strip of dynamic type (a level name,
for instance) can also be streamed into reserved 8×8 patterns at VBlank.
One two-bit canvas, one palette choice per cell, no image quantization.
"""

import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "art"))
from interface import FONT

# Five by seven. Use narrow bearings for I and punctuation to leave room
# for the full game titles. A zero has a slash, O has a vertical counter.
FACE = dict(
    zip(
        "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789",
        (
            "0e11111f111111",
            "1e11111e11111e",
            "0f10101010100f",
            "1e11111111111e",
            "1f10101e10101f",
            "1f10101e101010",
            "0f10101711110e",
            "1111111f111111",
            "07020202020207",
            "0701010101110e",
            "11121418141211",
            "1010101010101f",
            "111b1515111111",
            "11191513111111",
            "0e11111111110e",
            "1e11111e101010",
            "0e11111115120d",
            "1e11111e141211",
            "0f10100e01011e",
            "1f040404040404",
            "1111111111110e",
            "11111111110a04",
            "11111115151b11",
            "11110a040a1111",
            "11110a04040404",
            "1f01020408101f",
            "0e11131519110e",
            "040c040404040e",
            "0e11010204081f",
            "1e01010e01011e",
            "02060a121f0202",
            "1f101e0101110e",
            "0708101e11110e",
            "1f010204080808",
            "0e11110e11110e",
            "0e11110f01021c",
        ),
    )
)
FACE.update(
    {
        " ": "00000000000000",
        "'": "01010100000000",
        "!": "01010101010001",
        "/": "01010202040408",
        ",": "00000000000102",
        ".": "00000000000001",
        "=": "00001f001f0000",
        "+": "0004041f040400",
        "-": "0000000f000000",
        "?": "0e110102040004",
        "&": "0c12140815120d",
        ":": "00010000000100",
    }
)
WIDTH = {" ": 3, "I": 3, "'": 1, "!": 1, ".": 1, ":": 1, ",": 2, "-": 4, "/": 4}

# Narrow alternates for labels on the selector. Keep the counters open
# rather than shrinking the whole face to a 3×5 caption.
NARROW = {
    "D": "0e09090909090e",
    "E": "0f08080e08080f",
    "L": "0808080808080f",
    "P": "0e09090e080808",
    "J": "07010101010906",
    "C": "07080808080807",
    "S": "0708080601010e",
    "F": "0f08080e080808",
    "R": "0e09090e0a0909",
}


def advance(c, small, narrow):
    if small:
        return 3
    if narrow and c in NARROW:
        return 4
    return WIDTH.get(c, 5)


def width(s, gap=1, small=False, narrow=False):
    return sum(advance(c, small, narrow) + gap for c in s) - gap


def pack(lines):
    return bytes(
        sum(((n >> bit) & 1) << (7 - x) for x, n in enumerate(row)) for row in lines for bit in (0, 1)
    )


class Canvas:
    def __init__(self, w=160, h=144):
        self.w, self.h = w, h
        self.rows = [bytearray(w) for _ in range(h)]
        self.attrs = [bytearray(w // 8) for _ in range(h // 8)]

    def palette(self, x, y, w, h, ink):
        """Attribute rectangle in 8×8 cells."""
        assert 0 <= x <= x + w <= self.w // 8 and 0 <= y <= y + h <= self.h // 8
        for line in self.attrs[y : y + h]:
            line[x : x + w] = bytes([ink]) * w

    def point(self, x, y, ink):
        assert 0 <= x < self.w and 0 <= y < self.h, (x, y)
        self.rows[y][x] = ink

    def bar(self, x, y, w, h, ink):
        assert 0 <= x <= x + w <= self.w and 0 <= y <= y + h <= self.h, (x, y, w, h)
        for row in self.rows[y : y + h]:
            row[x : x + w] = bytes([ink]) * w

    def stamp(self, x, y, pattern, *, mirror=False, inks="0123"):
        """Dots leave the underlying surface intact. Zero paints the ground."""
        for dy, line in enumerate(pattern.split()):
            for dx, c in enumerate(line[::-1] if mirror else line):
                if c != ".":
                    self.point(x + dx, y + dy, int(inks[int(c)]))

    def text(self, x, y, s, ink=3, *, gap=1, center=False, small=False, narrow=False):
        n = width(s, gap, small, narrow)
        if center:
            x -= n // 2
        assert 0 <= x <= self.w - n, (s, x, n)
        for c in s:
            w = advance(c, small, narrow)
            rows = (
                [int(row, 2) for row in FONT[c].split("/")]
                if small
                else bytes.fromhex(NARROW.get(c, FACE[c]) if narrow else FACE[c])
            )
            for j, row in enumerate(rows):
                for i in range(w):
                    if row & (1 << (w - i - 1)):
                        self.point(x + i, y + j, ink)
            x += w + gap

    def button(self, x, y, label, ink=2):
        if label in ("A", "B"):
            self.stamp(
                x,
                y,
                "01111110 11111111 11111111 11111111 11111111 11111111 11111111 01111110",
                inks=f"0{ink}",
            )
            self.stamp(
                x + 2,
                y + 1,
                ("0110 1001 1111 1001 1001" if label == "A" else "1110 1001 1110 1001 1110"),
                inks=f"{ink}0",
            )
        else:
            w = width(label, small=True) + 5
            self.bar(x + 1, y, w - 2, 8, ink)
            self.bar(x, y + 1, w, 6, ink)
            self.text(x + 2, y + 1, label, 0, small=True)

    def tile(self, x, y):
        return pack(row[x * 8 : x * 8 + 8] for row in self.rows[y * 8 : y * 8 + 8])

    def patterns(self):
        return b"".join(self.tile(x, y) for y in range(self.h // 8) for x in range(self.w // 8))


def colors(palettes):
    assert len(palettes) == 8

    def convert(code):
        r, g, b = (v >> 3 for v in bytes.fromhex(code))
        return (r + (g << 5) + (b << 10)).to_bytes(2, "little")

    return b"".join(convert(c) for ramp in palettes for c in ramp)


def padded(rows):
    return b"".join(bytes(row).ljust(32, b"\0") for row in rows)


class Page(Canvas):
    """A page occupies one VRAM bank. Dynamic slots are never deduplicated."""

    def __init__(self, name, palettes):
        super().__init__()
        self.name = name
        self.colors = colors(palettes)
        self.slots = []
        self.index = {}
        self.ids = [bytearray(20) for _ in range(18)]
        self.extras = {}
        self.constants = {}

    def add(self, *tiles):
        first = len(self.slots)
        assert all(len(tile) == 16 for tile in tiles)
        self.slots.extend(tiles)
        return first

    def unique(self, tile):
        if tile not in self.index:
            self.index[tile] = self.add(tile)
        return self.index[tile]

    def bake(self):
        for y in range(18):
            for x in range(20):
                self.ids[y][x] = self.unique(self.tile(x, y))

    def reserve(self, tag, x, y, w, h=1):
        self.constants[tag] = len(self.slots)
        for j in range(y, y + h):
            for i in range(x, x + w):
                self.ids[j][i] = self.add(self.tile(i, j))

    def animate(self, cells, poses):
        """Four small pattern changes, with repeats sharing the same slots."""
        assert not self.extras and len(poses) == 4
        assert all(len(frame) == 64 for frame in poses)
        start = self.add(*(poses[0][i : i + 16] for i in range(0, 64, 16)))
        self.constants[self.name + "Frame"] = start
        for x, y, index in cells:
            assert 0 <= index < 4
            self.ids[y][x] = start + index
        self.extras[self.name + "Motion"] = b"".join(poses)

    def blocks(self):
        n = len(self.slots)
        assert n <= 256, (self.name, n)
        print(f"{self.name}: {n} tiles")
        yield self.name + "Colors", self.colors
        yield self.name + "Map", padded(self.ids)
        yield self.name + "Attrs", padded(self.attrs)
        yield self.name + "Tiles", b"".join(self.slots)
        yield self.name + "End", b""
        yield from self.extras.items()


def strip(text, cells=20, *, gap=1, small=False, ink=3, center=True, top=0):
    line = Canvas(cells * 8, 8)
    line.text(cells * 4 if center else 0, 2 if small else top, text, ink, small=small, gap=gap, center=center)
    return line.patterns()


def twinkle(page, cells):
    """Offset the four glints so only a single star shines at a time."""
    glints = (
        "..... ..1.. .131. ..1..",
        "..... ..... ..2..",
        "..... ..... ..1..",
        "..1.. ..2.. 12321 ..2.. ..1..",
    )
    poses = []
    for frame in range(4):
        c = Canvas(32, 8)
        for i in range(4):
            c.stamp(i * 8 + 1, 1, glints[(frame + i) % 4])
        poses.append(c.patterns())
    page.animate([(x, y, i) for i, (x, y) in enumerate(cells)], poses)
