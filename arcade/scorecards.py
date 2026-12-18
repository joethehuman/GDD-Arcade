"""Reusable signed BG tiles for in-game collection cards.

Both $9000 pages are outside the games' unsigned tile sheets. Page zero
has an ASCII face and small ornaments. Page one sets the denser lines
proportionally. Art and type use the active game's own stable HUD inks.
"""
from lettering import Canvas, FACE, strip, width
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
    # Mongo falls between tile rows on the guide and power results.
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

    def save(name, c):
        ids = bytes(book.setdefault(c.tile(i, 0), 20 + len(book)) for i in range(c.w//8))
        rows[name] = ids

    # Align repeated button groups with the same tile boundaries.
    for name, items in (
        ("Advance", [(7, "A", "NEXT"), (52, "B", "RETRY"), (107, "START", "MAP")]),
        ("Finish", [(27, "A", "MAP"), (92, "B", "RETRY")]),
        ("Retry", [(20, "A", "RETRY"), (83, "START", "MAP")]),
        ("Board", [(8, "A", "CHOOSE"), (89, "SELECT", "GAMES")]),
    ):
        c = Canvas(160, 8)
        for x, key, label in items:
            c.button(x, 0, key)
            c.text(x + {"START": 27, "SELECT": 31}.get(key, 11), 1, label, narrow=True)
        save("Keys" + name, c)
    start = Canvas(24, 8)
    start.button(0, 0, "START")
    save("KeyStart", start)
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

    # Only one game is active. Magic uses the same slots as Court's
    # power rows to set the two extra lines on a 12-pixel pitch.
    split = 20 + len(book)
    print(f"DEF GameTypeStart EQU {split}", file=f)
    c = Canvas(160, 8)
    for x, key, label in ((7, "A", "PLAY"), (52, "B", "RETRY"), (107, "START", "MAP")):
        c.button(x, 0, key)
        c.text(x + (27 if key == "START" else 11), 1, label, narrow=True)
    save("KeysPlay", c)
    for text, name, cells in (("PICK A POWER FOR STAGE", "PowerPrompt", 14),
                              ("BOOST", "Boost", 4)):
        c = Canvas(cells*8, 8)
        c.text(c.w//2, 0, text, center=True, narrow=len(text) > 5)
        save(name, c)
    for text, cells in (("ADD", 3), ("BOOST", 4), ("MAX", 3)):
        line = Canvas(32, 16)
        line.text(32-4*cells, 4, text, center=True)
        for y in range(2):
            rows[text + str(y)] = bytes(book.setdefault(line.tile(x, y), 20+len(book)) for x in range(4))
    # The eighteen slots after the advance strip are free while
    # choosing a power. Load the explanation there on a cursor change.
    effect = max(rows["KeysAdvance"]) + 1
    assert effect+18 <= split
    print(f"DEF EffectStart EQU {effect}", file=f)
    for name in ("KeysPlay", "Boost", "PowerPrompt", "ADD0", "ADD1", "BOOST0", "BOOST1", "MAX0", "MAX1"):
        assert not set(rows[name]).intersection(range(effect, effect+18))
    spare = {bytes(16): book[bytes(16)]}
    lookup = bytearray(2*(ord("Z")-31))
    for letter in sorted(set("".join(NAMES[0]) + "ONE POUNCE +500 B TRAPS A JUMPS STARS POP TOGETHER")):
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
    # Fix the cup and status in place, then fit the title between
    # them. A choice result labels the trophy explicitly.
    print('SECTION "Result ribbons", ROMX, BANK[15], ALIGN[4]', file=f)
    for compact, label in enumerate(("ResultWords", "PowerWords")):
        words = bytearray()
        for title, *_ in AWARDS:
            c = Canvas(112, 8)
            if compact and width(title, narrow=True) <= 70:
                c.text(3, 0, "TROPHY", narrow=True)
                c.text(41, 0, title, narrow=True)
            else:
                c.text(56, 0, title, center=True, narrow=width(title) > 102)
            words.extend(c.patterns())
        emit(label, words)
    # Effect captions sit between the bottom power row and footer.
    # The blank ranks are never offered on an earned choice.
    effects = bytearray()
    for text in ("4 SHOTS/SEC", "6 SHOTS/SEC", "", "AUTO BITES",
                 "TWINS BITE", "", "DASH + BOOM", "WIDE X2"):
        c = Canvas(72, 16)
        if text:
            c.text(36, 3, text, center=True)
        effects.extend(c.patterns())
    emit("PowerEffects", effects)
    for name, text in (("DozerHint", "HIT AFTER CRASH"), ("KeeperHint", "HIT FROM BEHIND"),
                       ("QueenHint", "DODGE 2 RUSHES")):
        c = Canvas(112, 8)
        c.text(0, 0, text, narrow=True)
        c.text(81, 0, "BOSS +", narrow=True)
        emit(name, c.patterns())
    pending = bytearray()
    for n, name in enumerate(NAMES[1], 1):
        c = Canvas(112, 8)
        c.text(56, 0, f"STAGE {n}  {name}", narrow=True, center=True)
        pending.extend(c.patterns())
    emit("PendingNames", pending)
    c = Canvas(112, 8)
    c.text(0, 0, "SPEND TO PLAY")
    emit("SpendPrompt", c.patterns())
    # The help screen has no trophy. Its fourteen streamed slots
    # can hold both halves of the middle power's 0/2, 1/2 or 2/2.
    fractions = bytearray()
    for y in (0, 1):
        for ch in "012/":
            glyph = tiles[ord(ch)]
            fractions += bytes(8) + glyph[:8] if not y else glyph[8:] + bytes(8)
    emit("GuideDigits", fractions.ljust(14*16, bytes(1)))
    print('SECTION "Card labels", ROM0', file=f)
    mongo = [bytes([h[0], h[1], 32, *h[2:], h[3]]) for h in halves]
    for y, row in enumerate(mongo):
        emit("GuideMongo" + str(y), row)
    emit("BowGlyphs", lookup)
    for name, row in rows.items():
        if name not in {"Boost", "ADD0", "ADD1", "MAX0", "MAX1", "BOOST0", "BOOST1"}:
            emit(name, row)

    # A row always occupies columns 1–18. Only the final four cells
    # can use page 1. The visible cursor is cleared on unselected rows.
    choices = bytearray()
    for power, icon, name in ((0, 5, "FAST CAST"), (1, 30, "MONGO"), (2, 31, "DASH BLAST"),
                              (3, None, None), (4, None, None)):
        if power < 3:
            prefix = bytes([4, icon, 32]) + name.encode()
            suffixes = (b" ADD", rows["Boost"], b" MAX")
        else:
            prefix = mongo[power-3]
            suffixes = [rows[label + str(power-3)] for label in ("ADD", "BOOST", "MAX")]
        for status in suffixes:
            choices.extend(prefix.ljust(14, b" ") + status)
    assert len(choices) == 5*3*18
    emit("ChoiceRows", choices)
