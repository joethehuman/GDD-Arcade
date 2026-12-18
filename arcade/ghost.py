"""Ghost Donut, drawn for the shared loss screen. One digit per pixel.

The badge is centered on the screen seam. The crown, head and curled
forepaws reflect across it. Read the last row in full for the ghost tail.
The CGB mirrors the cells in the map, so the portrait fits one ribbon.
"""

# 0 background, 1 deepest shade, 2 mid-tone, 3 highlight.
# The first row uses the crown palette. All other rows use the cool ink.
CROWN = """
.......3
.3....33
.33..322
..333221
..322233
..211222
..333333
..122222
"""

EARS = """
.33..... ........
.333.... ........
.32333.. ....3333
.3212333 .3333222
.3211223 33222233
.3211122 22233333
.3211222 23333333
.3222223 33333333
"""

FACE = """
........ 33223333 33333333
.......3 32233333 33333333
......33 22333003 33003333
..33..32 23333300 30033333
....3332 33333330 00333333
....3322 33233300 30033333
...33233 33333003 33003333
.....322 33333333 33333300
"""

PAWS = """
..333333 33332222 23333330
....3222 23333333 33333330
...33222 33333333 33300003
..3..322 23333333 33303333
.....32. 22223333 33333333
........ 12222332 22223333
........ ..122032 33323333
........ ...10323 33332332
"""

COAT = """
....3233 33333222
....3233 23233222
....3223 23232223
....2322 22222233
....1222 22223333
.....322 22333333
.....132 22333333
......13 22223333
"""

TAIL = """
32222233 33333322 223....3
13222222 22233222 2223..33
.1322222 22222222 22233323
..113222 22222222 22222223
....1133 22222222 22222231
......11 33322222 2222331.
........ ..133333 333311..
........ .....111 111.....
"""

# Three silhouettes keep the tail distinct from the paws as she floats.
# The right tip curls up late, then trails the rising body.
TAIL_DOWN = """
32222233 33333322 223.....
13222222 22233222 2223...3
.1322222 22222222 22233.23
..113222 22222222 22223323
....1133 22222222 22222231
......11 33322222 2222231.
........ ..133333 333331..
........ .....111 11111...
"""

TAIL_LOW = """
32222233 33333322 223.....
13222222 22233222 2223....
.1322222 22222222 22233...
..113222 22222222 22222333
....1133 22222222 22222231
......11 33322222 2222231.
........ ..133333 333331..
........ .....111 11111...
"""

TAIL_UP = """
32222233 33333322 223...23
13222222 22233222 2223.333
.1322222 22222222 22233223
..113222 22222222 22222231
....1133 22222222 2222231.
......11 33322222 222331..
........ ..133333 33311...
........ .....111 111.....
"""

# Keep the crown aloft. The face and paws settle into the ruff by two
# scanlines, and the tail changes shape a beat after the change of direction.
POSES = (("High", 0, TAIL), ("Down", 1, TAIL_DOWN),
         ("Low", 2, TAIL_LOW), ("Up", 1, TAIL_UP))


def _rows(band):
    rows = [line.replace(" ", "").replace(".", "0") for line in band.strip().splitlines()]
    assert len(rows) == 8 and all(len(r) == len(rows[0]) for r in rows)
    assert len(rows[0]) % 8 == 0
    return rows


def tiles(drop, tail):
    """Fourteen 8×8 patterns, ordered as in the LossCard map."""
    head = ["0" * 24] * drop
    for band in (EARS, FACE, PAWS):
        head.extend(r.rjust(24, "0") for r in _rows(band))
    # Nest the last rows of the paws in the thicker top of the coat.
    paws = [r[8:] for r in head[24:]]
    body = paws + _rows(COAT)[drop:]
    assert not any(int(r[:8]) for r in head[:8] + head[24:])
    for rows in (_rows(CROWN), [r[8:] for r in head[:8]], head[8:16],
                 head[16:24], body, _rows(tail)):
        for x in range(0, len(rows[0]), 8):
            yield " ".join(r[x:x + 8] for r in rows)
