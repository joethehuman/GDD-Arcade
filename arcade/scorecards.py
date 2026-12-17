"""Reusable signed BG tiles for in-game collection cards.

Both $9000 pages are outside the games' unsigned tile sheets. Page zero
has an ASCII face and small ornaments. Page one sets the denser lines
proportionally. Art and type use the active game's own stable HUD inks.
"""
from lettering import Canvas, FACE, strip
from trophies import LAUREL, masters


# Seven-pixel figures on an eight-pixel pitch. Rows are written from the
# left, one byte per row, with the foot picked out in the second ink.
# The long diagonal through zero matches the small face above the maps.
FIGURES = (
    "7c fe c6 c6 ce d6 e6 c6 c6 c6 fe 7c",
    "18 38 78 18 18 18 18 18 18 18 7e 7e",
    "7c fe c6 06 06 0c 18 30 60 c0 fe fe",
    "fc fe 06 06 0c 78 7c 06 06 06 fe fc",
    "0c 1c 3c 6c cc cc fe fe 0c 0c 0c 0c",
    "fe fe c0 c0 fc fe 06 06 06 06 fe fc",
    "3c 7c c0 c0 fc fe c6 c6 c6 c6 fe 7c",
    "fe fe 06 06 0c 0c 18 18 30 30 30 30",
    "7c fe c6 c6 c6 7c fe c6 c6 c6 fe 7c",
    "7c fe c6 c6 c6 c6 fe 7e 06 06 7c 78",
)


def figures():
    c = Canvas(80, 16)
    for i, mask in enumerate(FIGURES):
        rows = bytes.fromhex(mask)
        assert len(rows) == 12
        for y, row in enumerate(rows):
            for x in range(8):
                if row & (128 >> x):
                    c.point(i*8+x, y+1, 3 if y < 11 else 2)
    return c.patterns()


def scorecard_tiles(f, badges):
    def emit(label, data):
        print(label + ":", file=f)
        for i in range(0, len(data), 16):
            print("    db " + ",".join(map(str, data[i:i+16])), file=f)

    tiles = [bytes(16)] * 128

    def store(index, buf):
        assert len(buf) % 16 == 0 and index + len(buf)//16 <= 128
        for i in range(0, len(buf), 16):
            n = index + i//16
            assert tiles[n] == bytes(16)
            tiles[n] = buf[i:i+16]

    for ch in FACE:
        if ch not in " &":
            store(ord(ch), strip(ch, 1))

    def icon(index, pattern):
        c = Canvas(8, 8)
        c.stamp(0, 0, pattern)
        store(index, c.patterns())

    # Dim and bright four-point stars, a small cup, pointer and power emblems.
    icon(1, "........ ........ ...1.... ..121... ...1.... ........ ........ ........")
    icon(2, "...2.... ...2.... ..232... 1233321. ..232... ...2.... ...2.... ........")
    icon(3, "13333331 32333323 32333323 .122221. ...32... ...32... .233332. ........")
    icon(4, ".2...... .32..... .332.... .3332... .332.... .32..... .2...... ........")
    icon(5, "........ ....32.. ...32... .223333. ..1123.. ...32... ..32.... ........")
    for i, key in enumerate(("A", "B")):
        cap = Canvas(8, 8)
        cap.button(0, 0, key, 3)
        store(40+i, cap.patterns())
    # Center every suffix to leave a visible gap after both digits.
    store(34, strip("PAUSED", 5))
    icon(42, ".22..22. 23322332 23222222 22222222 .222222. ..2222.. ...22... ........")
    icon(30, "....222. ...33232 ...21222 ..222... 222221.. ..2.2... .21.21.. ........")
    icon(31, "...3.... .2.2.2.. ..212... 3213123. ..212... .2.2.2.. ...3.... ........")
    # Give even the tallest tiara four pixels of air at the top. The
    # last four rows stop just before the center rule.
    prizes = list(masters())

    def emblem(index, pixels):
        for y in range(3):
            for x in range(2):
                col = pixels[x*16:x*16+16] + pixels[32+x*16:48+x*16]
                store(index+2*y+x, (bytes(8)+col+bytes(8))[16*y:16*y+16])

    for i, frames in enumerate(badges):
        emblem(6+6*i, frames[0])
    emblem(24, prizes[6].patterns())
    # Engraved rails. The column ends and center join have their own cuts.
    icon(91, "........ ........ ........ 11111111 ........ ........ ........ ........")
    icon(92, "........ ........ ......2. .....232 ......2. ........ ........ ........")
    icon(93, "........ ........ .2...... 232..... .2...... ........ ........ ........")
    icon(94, "........ ........ ........ 12222222 ........ ........ ........ ........")
    icon(95, "........ ........ ........ 22222221 ........ ........ ........ ........")
    emblem(96, prizes[8].patterns())
    store(102, strip("STAGE", 5))
    # Tiny front-facing royal head and a glint for the live power examples.
    icon(112, "..2.2.2. ..22222. 3.23332. 23333332 .313313. .323323. ..3333.. ........")
    icon(113, "........ ........ ..2..... .2332... ..2..... ........ ........ ........")
    store(114, strip("CLEAR!", 5))
    icon(119, "........ ..2..... .22..... 2222222. .22..... ..2..... ........ ........")
    icon(120, "........ .....2.. .....22. .2222222 .....22. .....2.. ........ ........")
    icon(121, "...22... ...22... ...22... 22211222 22211222 ...22... ...22... ...22...")
    icon(122, "...3.... ..232... .23332.. 2333332. .23332.. ..232... ...3.... ........")
    store(123, strip("SETUP", 5))
    print('SECTION "Card lettering", ROMX, BANK[13], ALIGN[4]', file=f)
    emit("CardLetters", b"".join(tiles))

    # IDs of the pre-set strips. Allocate by unique pattern across all
    # variants so switching actions never touches an active sprite bank.
    numerals = figures()
    assert len(numerals) == 20 * 16
    book = {}
    print('SECTION "Card strips", ROMX, BANK[14], ALIGN[4]', file=f)
    rows = {}

    def save(name, c):
        ids = bytes(book.setdefault(c.tile(i, 0), 20 + len(book)) for i in range(c.w//8))
        rows[name] = ids

    # Align repeated button groups with the same tile boundaries.
    for name, items in (
        ("Advance", [(7, "A", "NEXT"), (52, "B", "RETRY"), (107, "START", "MAP")]),
        ("Pick", [(7, "A", "PICK"), (52, "B", "RETRY"), (107, "START", "MAP")]),
        ("Finish", [(27, "A", "MAP"), (92, "B", "RETRY")]),
        ("Retry", [(20, "A", "RETRY"), (83, "START", "MAP")]),
        ("Board", [(8, "A", "CHOOSE"), (89, "SELECT", "GAMES")]),
        ("Resume", [(8, "START", "RESUME"), (89, "SELECT", "GAMES")]),
    ):
        c = Canvas(160, 8)
        for x, key, label in items:
            c.button(x, 0, key)
            c.text(x + {"START": 27, "SELECT": 31}.get(key, 11), 1, label, narrow=True)
        save("Keys" + name, c)
    # The slash crosses the middle of a 16px pair. The two halves
    # combine independently, so 1/4 through 4/4 use the same margins.
    legend = Canvas(16, 8)
    legend.text(0, 0, "NEW", narrow=True)
    save("RibbonNew", legend)
    halves = [bytearray(), bytearray()]
    for n in range(1, 10):
        pair = Canvas(16, 8)
        pair.text(0, 0, f"{n}/{n}")
        for x, table in enumerate(halves):
            table.append(book.setdefault(pair.tile(x, 0), 20+len(book)))
    rows["RibbonIndex"], rows["RibbonTotal"] = halves

    # The two laurel branches frame only a game finish. Use paired
    # columns and mirror the gold leaves around the display center.
    wreath = Canvas(32, 32)
    wreath.stamp(0, 0, LAUREL, mirror=True)
    wreath.stamp(16, 0, LAUREL)
    for y in range(4):
        rows["Bough" + str(y)] = bytes(
            book.setdefault(wreath.tile(x, y), 20 + len(book)) for x in range(4))
    # The final twenty patterns stream the actual title from the shelf.
    count = 20 + len(book)
    assert count <= 108, count
    print(f"Card pages: 128 + {count} signed tiles")
    emit("CardStrips", numerals + b"".join(book))
    print("CardStripsEnd:", file=f)
    print('SECTION "Card labels", ROM0', file=f)
    for name, row in rows.items():
        emit(name, row)
