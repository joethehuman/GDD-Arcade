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
from lettering import Canvas, Page, strip, width
from routes import map_page
from scorecards import scorecard_tiles
from trophies import inscriptions, trophy_pages, trophy_words

BUILD = Path("build/arcade")
TITLES = ("MAGIC MISSILE MAYHEM", "ROYAL COURT CHAOS", "PRINCESS PUDDLE JUMPER")
UNITS = ("ROOM", "WAVE", "BOARD")
LENGTHS = (18, 9, 9)

NIGHT = "171322"
GOLD = (NIGHT, "884358", "ffbb54", "ffefbc")
MINT = (NIGHT, "4c416c", "a9a1ce", "86f9db")
CREAM = (NIGHT, "453960", "b6afd7", "fff4db")
# Reserve the frame, lettering, coat and crown. The encoder finds the
# remaining ramps in the ornaments, arch, peach highlights and amber eyes.
TIARA = ("#171322", "#bc7836", "#f8d048", "#ffefbc")
TITLE_PALETTES = CARD_PALETTES[:2] + [
    ("#171322", "#4c3440", "#b56c49", "#ffe4ae"),
    TIARA,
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
    if name == "Title":
        portrait = opening_art(editor, "arcade/Princess-Donut.aseprite")
        assert portrait.size == (48, 56)
        art.paste(portrait, (56, 64), portrait)
        # Lift the full logotype four pixels.
        art.paste(art.crop((20, 4, 140, 56)), (20, 0))
        art.paste(rgb(CARD_PALETTES[0][0]), (20, 52, 140, 63))
        art.paste(rgb(CARD_PALETTES[0][0]), (0, 128, 160, 144))
        c = Canvas()
        c.text(80, 54, "ARCADE", 2, center=True, gap=3)
        for flip in [False, True]:
            c.stamp(
                103 if flip else 27,
                55,
                ".........................2.... .........................32... "
                "...1111122222222222222222332.. .........................32... "
                ".........................2....",
                mirror=flip,
            )
        c.button(21, 131, "A")
        c.text(33, 131, "PLAY")
        c.button(79, 131, "B")
        c.text(91, 131, "TROPHIES")
        for y, row in enumerate(c.rows):
            for x, n in enumerate(row):
                if n:
                    art.putpixel((x, y), rgb(CARD_PALETTES[1][n]))
    data = encode_card(art, name, TITLE_PALETTES if name == "Title" else CARD_PALETTES)
    p = Page(name, [GOLD] * 8)
    p.colors = data[:64]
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
    c.palette(0, 0, 20, 2, 1)
    c.text(80, 5, label, 3, center=True, gap=2)
    for flip in (False, True):
        x = 129 if flip else 4
        c.stamp(
            x,
            5,
            """
        ...........1...............
        ..........12...............
        .....122222221.....1.......
        .1222333333332222223222221.
        .....122222221.....1.......
        ..........12...............
        ...........1...............
        """,
            mirror=flip,
        )


def picker(badges):
    p = Page(
        "Menu",
        [
            CREAM,
            GOLD,
            MINT,
            ("433065", "e7a450", "ffbd5c", "fff6cb"),
            ("433065", "665289", "ded1f9", "8affdf"),
            *BADGES,
        ],
    )
    masthead(p, "CHOOSE A GAME")
    for i, title in enumerate(TITLES):
        y = 16 + 32 * i
        crest(p, y, i)
        # A rim and an inset bar in the active row. The title lettering,
        # rather than the entire screen, changes emphasis on selection.
        for yy in [y + 1, y + 29]:
            p.bar(5, yy, 149, 1, 1)
            p.bar(8, yy, 16, 1, 2)
            p.bar(7, yy + 1, 19, 1, 1)
        p.stamp(0, y + 1, "...121.. ..12.... .11..... .1......")
        p.stamp(0, y + 26, ".1...... .11..... ..12.... ...121..")
        p.stamp(153, y + 1, ".211... ...21.. ....11. .....1. .....1. .....1. .....1.")
        p.stamp(153, y + 24, ".....1. .....1. .....1. .....1. ....11. ...21.. .211...")
        p.bar(158, y + 8, 1, 16, 1)
        p.text(36, y + 8, title, 3, narrow=True)
        p.text(49, y + 17, f"/{LENGTHS[i]:02}")
        p.text(73, y + 18, "TOTAL", 2, small=True)
        p.palette(4, y // 8 + 2, 15, 1, 2)
    p.palette(0, 14, 20, 1, 0)
    p.palette(15, 14, 5, 1, 2)
    p.palette(14, 14, 1, 1, 1)
    p.stamp(112, 113, "13222231 32333323 32333323 .122221. ...22... ...32... .233332.")
    p.text(137, 113, "/18")
    p.bar(4, 124, 152, 1, 1)
    p.palette(0, 16, 20, 2, 1)
    p.button(4, 131, "A")
    p.text(15, 132, "MAP", narrow=True)
    p.button(39, 131, "B")
    p.text(50, 132, "TITLE", narrow=True)
    p.button(81, 131, "SELECT")
    p.text(112, 132, "TROPHIES", narrow=True)
    p.bake()
    p.constants["MenuDigits"] = len(p.slots)
    for d in range(10):
        cell = Canvas(8, 8)
        cell.text(1, 1, str(d))
        p.add(cell.patterns())
    p.constants["BadgeStart"] = len(p.slots)
    for i in range(3):
        p.reserve(f"Badge{i}", 1, 3 + 4 * i, 2, 2)
        for j in range(4):
            p.slots[-4 + j] = badges[i][0][16 * j : 16 * j + 16]
    cursor = Canvas(8, 16)
    cursor.bar(6, 0, 1, 16, 1)
    cursor.stamp(0, 3, "....3 ...33 ..332 .3322 33222 .3322 ..332 ...32 ....2")
    p.constants["EdgeTile"] = p.ids[3][19]
    p.constants["CursorTop"] = p.add(cursor.tile(0, 0), cursor.tile(0, 1))
    p.extras["BadgeMotion"] = b"".join(pose for game in badges for pose in game)
    def ids(c):
        return bytes(p.unique(c.tile(x, 0)) for x in range(c.w // 8))

    p.constants["MenuBlank"] = p.unique(bytes(16))
    legend = Canvas(112, 8)
    legend.text(4, 1, "TOTAL", narrow=True)
    legend.text(35, 1, "=")
    legend.text(44, 1, "SUM OF BESTS", narrow=True)
    p.extras["TotalLegend"] = ids(legend)
    news = Canvas(112, 8)
    news.text(29, 1, "NEW TO VIEW")
    p.extras["NewsLegend"] = ids(news)
    old = Canvas(104, 8)
    old.text(5, 1, "OLD")
    p.extras["OldLabel"] = ids(old)
    error = Canvas(112, 8)
    error.text(8, 1, "SAVE FAILED!")
    p.extras["SaveFailedLabel"] = ids(error)

    # Put one readable total on every row. Each segment below it is one
    # clear. Reuse the existing frame's thin gold lower rim.
    for g, n in enumerate(LENGTHS):
        data = bytearray()
        for cleared in range(n + 1):
            c = Canvas(120, 8)
            c.bar(0, 5, 120, 1, 1)
            step = 108 // n
            for i in range(n):
                c.bar(4 + i * step, 1, step - 1, 2, 2 if i < cleared else 1)
            data.extend(ids(c))
            data.append(0)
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
        for name in ("Dedication", "Title"):
            emit(f, opening(editor, name), 7)
        badges = badge_sheet(editor)
        emit(f, picker(badges), 7)
        scorecard_tiles(f, badges)
        print('SECTION "Map numerals", ROM0\nMapDigits:', file=f)
        for digit in "0123456789 ":
            print("    db " + ",".join(map(str, strip(digit, 1, top=1))), file=f)
        for g in range(3):
            page = map_page(g, TITLES[g], UNITS[g], [CREAM, GOLD, MINT])
            emit(f, page, 28 + g)
        sheet = BUILD / "dungeon.png"
        subprocess.run([editor, "-b", "art/Dungeon-Tiles.aseprite", "--save-as", sheet], check=True)
        with Image.open(sheet) as src:
            shelf, prize = trophy_pages([CREAM, GOLD, MINT], src.convert("L"))
        emit(f, shelf, 31)
        emit(f, prize, 31)
        # Separate banks keep both sheets at their original resolution.
        for bank, label, data in ((13, "TrophyWords", trophy_words()), (14, "Inscriptions", inscriptions())):
            print(f'SECTION "{label}", ROMX, BANK[{bank}]\n{label}:', file=f)
            for i in range(0, len(data), 16):
                print("    db " + ",".join(map(str, data[i:i+16])), file=f)
        (BUILD / "menu.inc").write_text(f.getvalue())


if __name__ == "__main__":
    compile_menu(sys.argv[1])
