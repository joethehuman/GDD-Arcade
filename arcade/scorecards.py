"""Reusable signed BG tiles for in-game collection cards.

Both $9000 pages are outside the games' unsigned tile sheets. Page zero
has an ASCII face and small ornaments. Page one sets the denser lines
proportionally. Every game uses the same four UI ramps and a two-tone action strip.
"""
import ghost
from lettering import Canvas, FACE, colors, strip, width
from interface import UI_ACTIONS, UI_INKS
from trophies import AWARDS, LAUREL, masters
from routes import NAMES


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
    def emit(label, data, *, export=False):
        print(label + ("::" if export else ":"), file=f)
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
        if ch not in " &-.:=":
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

    def emblem(pixels):
        padded = bytearray()
        for y in range(3):
            for x in range(2):
                col = pixels[x*16:x*16+16] + pixels[32+x*16:48+x*16]
                padded.extend((bytes(8)+col+bytes(8))[16*y:16*y+16])
        return bytes(padded)

    # Only the active game's six-tile badge and last six footer tiles
    # need to be resident. This leaves four slots for the ending verb.
    end = Canvas(32, 8)
    end.text(0, 1, "ENDING", narrow=True)
    store(20, end.patterns())
    store(24, emblem(prizes[6].patterns()))
    # Engraved rails. The column ends and center join have their own cuts.
    icon(91, "........ ........ ........ 11111111 ........ ........ ........ ........")
    icon(92, "........ ........ ......2. .....232 ......2. ........ ........ ........")
    icon(93, "........ ........ .2...... 232..... .2...... ........ ........ ........")
    icon(94, "........ ........ ........ 12222222 ........ ........ ........ ........")
    icon(95, "........ ........ ........ 22222221 ........ ........ ........ ........")
    store(96, emblem(prizes[8].patterns()))
    store(102, strip("STAGE", 5))
    # Tiny front-facing royal head and a glint for the live power examples.
    icon(112, "..2.2.2. ..22222. 3.23332. 23333332 .313313. .323323. ..3333.. ........")
    icon(113, "........ ........ ..2..... .2332... ..2..... ........ ........ ........")
    store(114, strip("CLEAR!", 5))
    # Cracked heart for the loss heading, in the free cell after CLEAR!
    icon(119, ".33..33. 3233.222 333.2222 33.22222 .22.222. ..2.22.. ...2.... ........")
    icon(121, "...22... ...22... ...22... 22211222 22211222 ...22... ...22... ...22...")
    icon(122, "...3.... ..232... .23332.. 2333332. .23332.. ..232... ...3.... ........")
    icon(123, "..222... .2...2.. .2...2.. 3333333. 3330333. 3330333. 3333333. ........")
    # Pull the top and bottom of the animated orbit in by three pixels
    # so there is clear space between the preview, the list and the keys.
    icon(124, "........ ........ ........ ...22... ..2322.. .223222. ..2..2.. .2......")
    icon(125, "...22... ..2322.. .223222. ..2..2.. .2...... ........ ........ ........")
    icon(126, "........ ........ ........ ........ ...2.... ..232... ...2.... ........")
    icon(127, "........ ...2.... ..232... ...2.... ........ ........ ........ ........")
    # Mongo falls between tile rows on the Upgrades screen.
    # Reuse the O to match the full-width lettering on both neighbours.
    middle = tiles[4] + tiles[30] + b"".join(tiles[ord(ch)] for ch in "MONG")
    halves = ((45, 46, 58, 59, 60, 61), (62, 64, 107, 108, 109, 110))
    for i, (top, bottom) in enumerate(zip(*halves)):
        glyph = middle[16*i:16*i+16]
        store(top, bytes(8) + glyph[:8])
        store(bottom, glyph[8:] + bytes(8))
    print('SECTION "Card lettering", ROMX, BANK[13], ALIGN[4]', file=f)
    emit("CardLetters", b"".join(tiles))

    # IDs of the pre-set strips. Allocate by unique pattern across all
    # variants so switching actions never touches an active sprite bank.
    numerals = figures()
    assert len(numerals) == 20 * 16
    book = {}
    print('SECTION "Card strips", ROMX, BANK[14], ALIGN[4]', file=f)
    rows = {}

    def save(name, c, tail=b""):
        cells = range(c.w//8 - len(tail))
        rows[name] = bytes(book.setdefault(c.tile(i, 0), 20 + len(book)) for i in cells) + tail

    # Align repeated button groups with the same tile boundaries.
    for name, items in (
        ("Advance", [(8, "A", "NEXT"), (49, "START", "RETRY"), (124, "B", "MAP")]),
        ("Retry", [(24, "A", "RETRY"), (104, "B", "MAP")]),
        ("Board", [(8, "A", "CHOOSE"), (89, "SELECT", "GAMES")]),
    ):
        c = Canvas(160, 8)
        for x, key, label in items:
            c.button(x, 0, key)
            c.text(x + {"START": 27, "SELECT": 31}.get(key, 11), 1, label, narrow=True)
        save("Keys" + name, c)
    for text, name in (("SCORE", "SmallScore"), ("BEST", "SmallBest")):
        c = Canvas(32, 8)
        c.text(0, 0, text, narrow=True)
        save(name, c)
    # Mirror a single bough with CGB attributes. Keep the middle
    # sixteen columns free for the longest victory line.
    wreath = Canvas(16, 32)
    wreath.stamp(0, 0, LAUREL, mirror=True)
    for y in range(4):
        left = bytes(book.setdefault(wreath.tile(x, y), 20+len(book)) for x in range(2))
        rows["Bough" + str(y)] = left + left[::-1]
    # GAMES and ENDING start on a tile boundary. Keep a five-pixel
    # margin on both sides, even for the longer Upgrades prompt.
    def finish(court):
        row = Canvas(160, 8)
        for x, key, text in ((5, "A", "GAMES"), (52 if court else 60, "B", "MAP"),
                             (85 if court else 97, "START", "UPGRADES" if court else "REPLAY")):
            row.button(x, 0, key)
            row.text(x + (27 if key == "START" else 11), 1, text, narrow=True)
        return row

    replay, upgrades = finish(False), finish(True)
    emit("CardVariants", b"".join(emblem(frames[0]) + row.patterns()[14*16:]
                                  for frames, row in zip(badges, (replay, upgrades, replay))))
    save("KeysFinal", replay, bytes(range(12, 18)))
    rows["EndingWord"] = bytes(range(20, 24))

    # Only one game is active. Magic uses the same slots as Court's
    # power rows to set the two extra lines on a 12-pixel pitch.
    split = 20 + len(book)
    print(f"DEF GameTypeStart EQU {split}", file=f)
    for name, items in (
        ("Court", [(8, "A", "NEXT"), (49, "START", "UPGRADES"), (124, "B", "MAP")]),
        ("CourtRetry", [(8, "A", "RETRY"), (49, "START", "UPGRADES"), (124, "B", "MAP")]),
        ("Upgrade", [(8, "A", "UPGRADE"), (61, "START", "EQUIP"), (120, "B", "BACK")]),
    ):
        c = Canvas(160, 8)
        for x, key, label in items:
            c.button(x, 0, key)
            c.text(x + (27 if key == "START" else 11), 1, label, narrow=True)
        save("Keys" + name, c)
    save("KeysCourtFinal", upgrades, bytes(range(12, 18)))
    c = Canvas(40, 8)
    c.text(0, 0, "EQUIPPED", narrow=True)
    save("EquippedWord", c)
    c = Canvas(56, 8)
    c.text(0, 0, "NEXT POINT", narrow=True)
    save("NextPoint", c)
    c = Canvas(48, 8)
    c.text(4, 1, "ALL STAGES", small=True)
    save("AllStages", c)
    spare = {bytes(16): book[bytes(16)]}
    lookup = bytearray(2*(ord("Z")-31))
    for letter in sorted(set("".join(NAMES[0]) + "ONE POUNCE +500TWO SWEEPS +1000")):
        glyph = strip(letter, 1)
        for j, half in enumerate((bytes(8)+glyph[:8], glyph[8:]+bytes(8))):
            lookup[2*(ord(letter)-32)+j] = spare.setdefault(half, split+len(spare)-1)
    magic = b"".join(list(spare)[1:])
    assert split + len(magic)//16 <= 114
    # The final fourteen patterns stream the title of the latest trophy.
    count = 20 + len(book)
    assert count <= 114, count
    print(f"Card pages: 128 + 114 signed tiles ({count} occupied before ribbons)")
    emit("CardStrips", (numerals + b"".join(book)).ljust(114*16, bytes(1)))
    print("CardStripsEnd:", file=f)
    emit("MagicType", magic.ljust((114-split)*16, bytes(1)))
    print("MagicTypeEnd:", file=f)
    print('SECTION "Result ribbons", ROMX, BANK[15], ALIGN[4]', file=f)
    words = bytearray()
    for title, *_ in AWARDS:
        c = Canvas(112, 8)
        c.text(56, 0, title, center=True, narrow=width(title) > 102)
        words.extend(c.patterns())
    emit("ResultWords", words)
    print("ResultWordsEnd:", file=f)
    # Both halves of the middle row's level fit in the trophy slots
    # while viewing upgrades. Neither map nor gameplay VRAM is touched.
    halves_by_level = bytearray()
    for y in (0, 1):
        for code in [123, *b"LV1MAX"]:
            glyph = tiles[code]
            halves_by_level += bytes(8) + glyph[:8] if not y else glyph[8:] + bytes(8)
    assert len(halves_by_level) == 14*16
    emit("LevelHalves", halves_by_level)
    for name, drop, tail in ghost.POSES:
        pose = bytearray()
        for tile in ghost.tiles(drop, tail):
            c = Canvas(8, 8)
            c.stamp(0, 0, tile)
            pose.extend(c.patterns())
        assert len(pose) == 14 * 16
        emit("Ghost" + name, pose)
    print('SECTION "Card labels", ROM0', file=f)
    assert len(UI_INKS) == 4
    emit("UIColors", colors(UI_INKS), export=True)
    emit("ActionColors", colors([UI_ACTIONS]), export=True)
    mongo = [bytes([h[0], h[1], 32, *h[2:], h[3]]) for h in halves]
    for y, row in enumerate(mongo):
        emit("GuideMongo" + str(y), row)
    emit("BowGlyphs", lookup)
    for name, row in rows.items():
        emit(name, row)
