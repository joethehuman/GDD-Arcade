"""Compile the arcade's two-bit pages and the approved Aseprite sources.

Titles, badges and variable fields stay editable. All frame and label packing
is done ahead of time, including checking the one-bank-per-page tile limit.
"""

import subprocess
import sys
from io import StringIO
from pathlib import Path

from PIL import Image

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))
from compile_art import CARD_PALETTES, encode_card, encode_tile, plate_footer, rgb
from interface import UI_AMBER, UI_CREAM, UI_GOLD, UI_ICE, UI_MENU, UI_NIGHT, UI_RED, UI_SELECTED
from lettering import Canvas, Page, strip, width
from routes import NAMES, map_page
from scorecards import scorecard_tiles
from trophies import inscriptions, trophy_pages, trophy_words
from ending import champion, credits

BUILD = Path("build/arcade")
TITLES = ("MAGIC MISSILE MAYHEM", "ROYAL COURT CHAOS", "PRINCESS PUDDLE JUMPER")
LENGTHS = tuple(map(len, NAMES))

# Zero-based game and trophy IDs are persistent. Only their positions move.
GAME_ORDER = (2, 0, 1)  # Puddle, Magic, Court
CASE_ORDER = (*GAME_ORDER, 3, 4, *(5 + g for g in GAME_ORDER), 8,
              *(9 + 3 * g + i for g in GAME_ORDER for i in range(3)))

# The painted plates keep their own ground. The action row shares a palette
# with the two tiles where ARCADE and the portrait meet.
OPENING_KEYS = ("#171322", "#4c3440", "#" + UI_GOLD, "#" + UI_CREAM)
TITLE_TYPE = (*CARD_PALETTES[1][:3], "#" + UI_CREAM)
# Reserve the frame, lettering, coat and crown. The encoder finds the
# remaining ramps in the ornaments, arch, peach highlights and amber eyes.
TIARA = ("#171322", "#bc7836", "#f8d048", "#ffefbc")
TITLE_PALETTES = [
    CARD_PALETTES[0], TITLE_TYPE,
    ("#171322", "#4c3440", "#b56c49", "#ffe4ae"),
    TIARA, OPENING_KEYS,
]
BADGES = (
    ("1c1738", "493677", "907df6", "99fbff"),
    ("28132d", "752245", "e75176", "ffd39a"),
    ("102536", "17516c", "41cecc", "fff59e"),
)


def opening_art(editor, source, *options):
    out = BUILD / Path(source).with_suffix(".png").name
    subprocess.run([editor, "-b", *options, source, "--save-as", out], check=True)
    with Image.open(out) as src:
        return src.convert("RGBA")


def opening(editor, name):
    # Keep the old portrait in the original master. Only the arcade title
    # substitutes the layered 48×56 portrait, aligned to the tile grid.
    layers = ("--ignore-layer", "Princess Donut", "--ignore-layer", "Gold tiara") if name == "Title" else ()
    plate = opening_art(editor, f"art/{name}.aseprite", *layers)
    art = plate_footer(plate.convert("RGB"), name)
    if name == "Dedication":
        # The original inscription and frame stay in the master. Reuse
        # the same lettering as the title inside the bottom double rule.
        ground = art.getpixel((0, 0))
        art.paste(ground, (0, 136, 160, 144))
        art.paste(ground, (56, 124, 104, 136))
        c = Canvas()
        c.button(63, 126, "A")
        c.text(76, 127, "SKIP")
        palettes = [*CARD_PALETTES, OPENING_KEYS]
    if name == "Title":
        portrait = opening_art(editor, "arcade/Princess-Donut.aseprite")
        assert portrait.size == (48, 56)
        art.paste(portrait, (56, 64), portrait)
        # Lift the full logotype four pixels.
        art.paste(art.crop((20, 4, 140, 56)), (20, 0))
        art.paste(rgb(CARD_PALETTES[0][0]), (20, 52, 140, 63))
        art.paste(rgb(CARD_PALETTES[0][0]), (0, 128, 160, 144))
        art.paste(rgb(CARD_PALETTES[0][0]), (72, 120, 88, 128))
        # Remap only the lettering above the portrait. The tiara keeps
        # its original glint even though it used the old title cream.
        old_cream = rgb(CARD_PALETTES[1][3])
        for y in range(52):
            for x in range(160):
                if art.getpixel((x, y)) == old_cream:
                    art.putpixel((x, y), rgb(TITLE_TYPE[3]))
        palettes = TITLE_PALETTES
        c = Canvas()
        c.text(80, 54, "ARCADE", center=True, gap=3)
        for flip in [False, True]:
            c.stamp(
                103 if flip else 27,
                55,
                ".........................2.... .........................32... "
                "...1111122222222222222222332.. .........................32... "
                ".........................2....",
                mirror=flip,
            )
        c.button(13, 128, "A")
        c.text(24, 129, "PLAY")
        c.stamp(55, 129, "..2.. .222. 22222 .222. ..2..")
        c.button(71, 128, "SELECT")
        c.text(102, 129, "TROPHIES")
    for y, row in enumerate(c.rows):
        for x, n in enumerate(row):
            if n:
                ramp = OPENING_KEYS if y >= 120 else TITLE_TYPE
                art.putpixel((x, y), rgb(ramp[n]))
    data = encode_card(art, name, palettes)
    p = Page(name, data[:64])
    for dest, start in ((p.ids, 64), (p.attrs, 424)):
        for y in range(18):
            dest[y][:] = data[start + 20 * y : start + 20 * y + 20]
    for i in range(786, len(data), 16):
        p.add(data[i : i + 16])
    if name == "Title":
        # A tiny sweep of light across the two tiles of the tiara.
        p.constants["Tiara"] = len(p.slots)
        for x in (9, 10):
            old = p.ids[8][x]
            p.ids[8][x] = p.add(p.slots[old])
        poses = bytearray()
        gold, light = rgb(TIARA[2]), rgb(TIARA[3])
        for x in (-1, 2, 5, 8, 11, 14):
            pose = art.copy()
            if x >= 0:
                for j in range(64, 72):
                    for i in range(72, 88):
                        if 0 <= (i - 72) + (j - 67) // 2 - x <= 1 and art.getpixel((i, j)) == gold:
                            pose.putpixel((i, j), light)
            for i in (9, 10):
                poses.extend(encode_tile(pose, 8 * i, 64, TIARA))
        assert poses[:32] == b"".join(p.slots[-2:])
        p.extras["CrownLight"] = poses
    return p


def badge_sheet(editor):
    sheet = BUILD / "badges.png"
    subprocess.run(
        [
            editor,
            "-b",
            "arcade/Channel-Badges.aseprite",
            "--sheet-type",
            "vertical",
            "--sheet",
            sheet,
            "--data",
            BUILD / "badges.json",
        ],
        check=True,
    )
    with Image.open(sheet) as im:
        levels = im.convert("L")
    assert levels.size == (48, 64) and set(levels.get_flattened_data()) == {0, 85, 170, 255}
    return [[badge_pose(levels, i, t) for t in range(4)] for i in range(3)]


def badge_pose(levels, game, pose):
    c = Canvas(16, 16)
    for y in range(16):
        for x in range(16):
            c.point(x, y, levels.getpixel((game * 16 + x, pose * 16 + y)) // 85)
    return c.patterns()


def crest(c, y, game):
    """The animated 16px masters sit in three different 32px settings."""
    c.palette(0, y // 8, 4, 4, 5 + game)
    if game == 0:
        # Moonlit turrets, low bands of mist.
        c.stamp(
            0,
            y + 6,
            """
        .....2.. .....3.. ....121. ....121. ...11211 ..112221
        ....211. ....131. .1..111. .2..121. 121.111. 2221111.
        1111211. 12211111 12111111 11112111 11111111
        """,
        )
        c.stamp(
            24,
            y + 4,
            """
        ..2..... ..3..... .121.... .121.... 11211... 122211..
        .211.... .131..2. .111.121 .111.121 .1111222 .121.211
        .111.231 .111.211 .121.211 .1111211 11111111 11111111
        """,
        )
        c.stamp(5, y + 24, "..1111.......111...... .1222111....122211...1 1111111111122111111111")
        c.stamp(7, y + 4, ".2. 232 .2.")
        c.point(17, y + 5, 2)
    elif game == 1:
        # Heavy velvet folds and a braided hem.
        for x, mirror in [(0, False), (24, True)]:
            c.stamp(
                x,
                y + 3,
                """
            22121211 21121211 2112121. 2112111. 212111.. 212111..
            21211... 2211.... 2211.... 211..... 21...... 31......
            22...... 11...... 121..... 1211.... 1211.... 12121...
            12121... 121211.. 121121.. 1211211. 2111111. 21111111
            """,
                mirror=mirror,
            )
        c.stamp(8, y + 3, "111..........111 .111........111. ..1211....1121.. ....12222221....")
        c.stamp(10, y + 25, ".11..22..11. ..12233221..")
    else:
        # Rippling canal and two masonry posts.
        c.stamp(
            0,
            y + 12,
            """
        ....3... ...232.. ..11111. ..22222. ...121.. ...121.. ...121..
        ..11211. ..12221. .1111111 22211112 11111221
        """,
        )
        c.stamp(
            24,
            y + 9,
            """
        ...3.... ..232... .11111.. .22222.. ..121... ..121... ..121...
        ..121... ..121... .11211.. .12221.. 11111111 21121111 22111122 11112211
        """,
        )
        c.stamp(
            1,
            y + 24,
            "11111...1111111111111111...111 ..2211111..222111113211..12111 .....122......111221...11.....",
        )
        c.stamp(8, y + 5, ".1. 131 .1.")
        c.point(19, y + 4, 2)


def masthead(c, label):
    c.text(80, 6, label, 2, center=True, gap=2)
    for x in (12, 141):
        c.stamp(x, 6, "...2... ...2... ..232.. 2233322 ..232.. ...2... ...2...", inks="0112")


def picker(badges):
    p = Page(
        "Menu",
        [
            UI_MENU,  # header sparks, keys, body
            (UI_NIGHT, "884358", "ffbb54", UI_CREAM),  # cup, gold when unread
            (UI_NIGHT, "4c416c", UI_RED, UI_ICE),  # empty and full, warning
            (UI_SELECTED, "72568a", UI_AMBER, UI_GOLD),
            (UI_SELECTED, "635583", "ded1f9", UI_ICE),
            *BADGES,
        ],
    )
    masthead(p, "CHOOSE A GAME")
    for i, title in enumerate(TITLES):
        row = GAME_ORDER.index(i)
        p.constants[f"PickerRow{i}"] = row
        y = 16 + 32 * row
        crest(p, y, i)
        # A single pointer and a solid highlight. Keep the same footprint
        # and bearings for each label when the selection moves.
        p.text(37, y + 6, title, narrow=True)
        p.text(129, y + 17, f"/{LENGTHS[i]}")
    p.button(6, 128, "A")
    p.text(17, 129, "MAP", narrow=True)
    p.button(38, 128, "SELECT")
    p.text(69, 129, "TROPHIES", narrow=True)
    p.button(117, 128, "B")
    p.text(128, 129, "TITLE", narrow=True)
    p.bake()
    p.constants["MenuDigits"] = len(p.slots)
    for d in range(10):
        cell = Canvas(8, 8)
        cell.text(3, 1, str(d))
        p.add(cell.patterns())
    p.constants["BadgeStart"] = len(p.slots)
    for i in range(3):
        p.reserve(f"Badge{i}", 1, 3 + 4 * GAME_ORDER.index(i), 2, 2)
        for j in range(4):
            p.slots[-4 + j] = badges[i][0][16 * j : 16 * j + 16]
    cursor = Canvas(8, 16)
    cursor.stamp(0, 3, "....2 ...22 ..223 .2233 22333 .2233 ..223 ...22 ....2")
    p.constants["CursorTop"] = p.add(cursor.tile(0, 0), cursor.tile(0, 1))
    p.extras["BadgeMotion"] = b"".join(pose for game in badges for pose in game)

    def ids(c):
        return bytes(p.unique(c.tile(x, 0)) for x in range(c.w // 8))

    p.constants["MenuBlank"] = p.unique(bytes(16))
    # Totals follow the highlight. A status can occupy the other half
    # without displacing the total or the controls.
    total = Canvas(104, 8)
    total.text(8, 1, "TOTAL")
    p.extras["TotalLabel"] = ids(total)
    shelf = Canvas(56, 8)
    shelf.stamp(6, 1, "13222231 32333323 32333323 .122221. ...22... ...32... .233332.")
    shelf.text(33, 1, "/18")
    p.extras["ShelfLabel"] = ids(shelf)
    news = Canvas(56, 8)
    news.stamp(0, 1, "13222231 32333323 32333323 .122221. ...22... ...32... .233332.")
    news.text(32, 1, "NEW")
    p.extras["NewsLabel"] = ids(news)
    error = Canvas(160, 8)
    error.text(80, 1, "SAVE FAILED!", 2, center=True)
    p.extras["SaveFailedLabel"] = ids(error)

    # Each full segment represents one clear. Leave an indexable
    # 16-byte stride so changing the selection needs no pattern uploads.
    for g, n in enumerate(LENGTHS):
        data = bytearray()
        for cleared in range(n + 1):
            c = Canvas(80, 8)
            step = 72 // n
            for i in range(n):
                c.bar(5 + i * step, 3, step - 1, 3, 3 if i < cleared else 1)
            data.extend(ids(c).ljust(16, b"\0"))
        p.extras[f"Status{g}"] = data
    return p


def emit(stream, page, bank):
    print(f'SECTION "{page.name} art", ROMX, BANK[{bank}], ALIGN[4]', file=stream)
    for key, n in page.constants.items():
        print(f"DEF {key} EQU {n}", file=stream)
    for label, data in page.blocks():
        print(label + ":", file=stream)
        for i in range(0, len(data), 16):
            print("    db " + ",".join(f"${v:02x}" for v in data[i : i + 16]), file=stream)


def compile_menu(editor):
    with StringIO() as f:
        emit(f, opening(editor, "Dedication"), 7)
        title = opening(editor, "Title")
        emit(f, title, 7)
        badges = badge_sheet(editor)
        emit(f, picker(badges), 7)
        scorecard_tiles(f, badges)
        print('SECTION "Map numerals", ROM0\nMapDigits:', file=f)
        for digit in "0123456789 ":
            print("    db " + ",".join(map(str, strip(digit, 1, top=1))), file=f)
        print("CaseOrder: db " + ",".join(map(str, CASE_ORDER)), file=f)
        slots = [CASE_ORDER.index(i) for i in range(18)]
        print("CaseSlots: db " + ",".join(map(str, slots)), file=f)
        for g in range(3):
            page = map_page(g, TITLES[g])
            emit(f, page, 28 + g)
        sheet = BUILD / "dungeon.png"
        subprocess.run([editor, "-b", "art/Dungeon-Tiles.aseprite", "--save-as", sheet], check=True)
        with Image.open(sheet) as src:
            atlas = src.convert("L")
            shelf, prize = trophy_pages(atlas, CASE_ORDER)
        emit(f, shelf, 31)
        emit(f, prize, 31)
        with Image.open(BUILD / "Princess-Donut.png") as cat, Image.open(BUILD / "Title.png") as plate:
            victory = champion(cat.convert("RGBA"))
            # The same tiara, frame for frame, in the ending's own bank.
            sweep = title.extras["CrownLight"]
            assert sweep[:32] == b"".join(victory.slots[-2:])
            victory.extras["AwardLight"] = sweep
            emit(f, victory, 15)
            emit(f, credits(plate.convert("RGB"), atlas), 15)
        # Separate banks keep both sheets at their original resolution.
        names = b"".join(name.center(20).encode("ascii") for group in NAMES for name in group)
        assert len(names) == sum(LENGTHS) * 20
        for bank, label, data in ((13, "TrophyWords", trophy_words()), (13, "CardNames", names),
                                  (14, "Inscriptions", inscriptions())):
            print(f'SECTION "{label}", ROMX, BANK[{bank}]\n{label}:', file=f)
            for i in range(0, len(data), 16):
                print("    db " + ",".join(map(str, data[i:i+16])), file=f)
        (BUILD / "menu.inc").write_text(f.getvalue())


if __name__ == "__main__":
    compile_menu(sys.argv[1])
