"""Reusable signed BG tiles for in-game collection cards.

Both $9000 pages are outside the games' unsigned tile sheets. Page zero
has an ASCII face and small ornaments. Page one sets the denser lines
proportionally. Art and type use the active game's own stable HUD inks.
"""
from lettering import Canvas, FACE, strip
from trophies import LAUREL, masters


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
    # A five-tile title fits between the stage number and crown.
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
    for j, word in enumerate(("ROOM", "WAVE", "BOARD")):
        store(102 + 4*j, strip(word, 4))
    store(114, strip("CLEAR!", 5))
    store(119, strip("TO TOTAL", 5, small=True))
    store(124, strip("CHAIN", 4))
    print('SECTION "Card lettering", ROMX, BANK[13], ALIGN[4]', file=f)
    emit("CardLetters", b"".join(tiles))

    # IDs of the pre-set strips. Allocate by unique pattern across all
    # variants so switching actions never touches an active sprite bank.
    book = {}
    print('SECTION "Card strips", ROMX, BANK[14], ALIGN[4]', file=f)
    rows = {}

    def save(name, c):
        ids = bytes(book.setdefault(c.tile(i, 0), len(book)) for i in range(c.w//8))
        rows[name] = ids

    for name, text in (("Score", "SCORE"), ("Best", "BEST"), ("Total", "TOTAL"),
                       ("Record", "NEW BEST")):
        c = Canvas(56, 8)
        c.text(0, 0, text, 3)
        save("Set" + name, c)
    for name, items in (
        ("Advance", [(7, "A", "NEXT"), (52, "B", "RETRY"), (107, "START", "MAP")]),
        ("Pick", [(7, "A", "PICK"), (52, "B", "RETRY"), (107, "START", "MAP")]),
        ("Finish", [(27, "A", "MAP"), (91, "B", "RETRY")]),
        ("Retry", [(22, "A", "RETRY"), (81, "START", "MAP")]),
        ("Resume", [(8, "START", "RESUME"), (89, "SELECT", "GAMES")]),
    ):
        c = Canvas(160, 8)
        for x, key, label in items:
            c.button(x, 0, key)
            c.text(x + {"START": 27, "SELECT": 31}.get(key, 11), 1, label, narrow=True)
        save("Keys" + name, c)
    c = Canvas(160, 8)
    c.text(80, 0, "TOTAL = SUM OF STAGE BESTS", 2, center=True, narrow=True)
    save("SetExplanation", c)
    # The two laurel branches frame only a game finish. Use paired
    # columns and mirror the gold leaves around the display center.
    wreath = Canvas(32, 32)
    wreath.stamp(0, 0, LAUREL, mirror=True)
    wreath.stamp(16, 0, LAUREL)
    for y in range(4):
        rows["Bough" + str(y)] = bytes(
            book.setdefault(wreath.tile(x, y), len(book)) for x in range(4))
    # The final twenty patterns stream the actual title from the shelf.
    assert len(book) <= 108, len(book)
    print(f"Card pages: 128 + {len(book)} signed tiles")
    emit("CardStrips", b"".join(book))
    print("CardStripsEnd:", file=f)
    print('SECTION "Card labels", ROM0', file=f)
    for name, row in rows.items():
        emit(name, row)
