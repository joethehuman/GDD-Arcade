"""Reusable signed BG tiles for in-game collection cards.

Both $9000 pages are outside the games' unsigned tile sheets. Page zero
has an ASCII face and small ornaments. Page one sets the denser lines
proportionally. Art and type use the active game's own stable HUD inks.
"""
from lettering import Canvas, FACE, strip
from trophies import AWARDS, masters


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
        if ch != " ":
            store(ord(ch), strip(ch, 1))

    def icon(index, pattern):
        c = Canvas(8, 8)
        c.stamp(0, 0, pattern)
        store(index, c.patterns())

    # Dim and bright four-point stars, a small cup, rank pointer, heart.
    icon(1, "........ ........ ...1.... ..121... ...1.... ........ ........ ........")
    icon(2, "...2.... ...2.... ..232... 1233321. ..232... ...2.... ...2.... ........")
    icon(3, "13333331 32333323 32333323 .122221. ...32... ...32... .233332. ........")
    icon(4, ".2...... .32..... .332.... .3332... .332.... .32..... .2...... ........")
    icon(5, ".22..22. 23322332 23222222 22222222 .222222. ..2222.. ...22... ........")
    for i, frames in enumerate(badges):
        store(6+4*i, frames[0])
    prizes = list(masters())
    store(18, prizes[8].patterns())
    store(22, prizes[6].patterns())
    store(26, prizes[5].patterns())
    for i, key in enumerate(("A", "B")):
        cap = Canvas(8, 8)
        cap.button(0, 0, key, 3)
        store(30+i, cap.patterns())
    # Engraved rails. The column ends and center join have their own cuts.
    icon(91, "........ ........ ........ 11111111 ........ ........ ........ ........")
    icon(92, "........ ........ ......2. .....232 ......2. ........ ........ ........")
    icon(93, "........ ........ .2...... 232..... .2...... ........ ........ ........")
    icon(94, "........ ........ ........ 12222222 ........ ........ ........ ........")
    icon(95, "........ ........ ........ 22222221 ........ ........ ........ ........")
    store(96, prizes[0].patterns())
    store(100, prizes[2].patterns())
    store(104, prizes[7].patterns())
    store(108, prizes[13].patterns())
    store(112, prizes[3].patterns())
    store(116, prizes[14].patterns())
    store(120, prizes[9].patterns())
    store(124, prizes[16].patterns())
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
        ("Advance", [(5, "A", "NEXT"), (45, "B", "RETRY"), (93, "START", "MAP")]),
        ("Finish", [(27, "A", "MAP"), (91, "B", "RETRY")]),
        ("Retry", [(22, "A", "RETRY"), (81, "START", "MAP")]),
        ("Resume", [(4, "START", "RESUME"), (83, "SELECT", "GAMES")]),
    ):
        c = Canvas(160, 8)
        for x, key, label in items:
            c.button(x, 0, key)
            c.text(x + {"START": 27, "SELECT": 31}.get(key, 11), 1, label, narrow=True)
        save("Keys" + name, c)
    c = Canvas(160, 8)
    c.text(80, 0, "TOTAL = SUM OF STAGE BESTS", 2, center=True, narrow=True)
    save("SetExplanation", c)
    assert len(book) <= 128, len(book)
    print(f"Card pages: 128 + {len(book)} signed tiles")
    emit("CardStrips", b"".join(book))
    print("CardStripsEnd:", file=f)
    print('SECTION "Card labels", ROM0', file=f)
    for name, row in rows.items():
        emit(name, row)
    for title, *_ in AWARDS:
        assert len(title) <= 20 and set(title) <= FACE.keys()
    emit("CardPrizes", "".join(a[0].center(20) for a in AWARDS).encode("ascii"))
