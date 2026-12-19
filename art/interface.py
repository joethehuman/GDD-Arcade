"""Shared arcade colors and 1:1 masters for small type and controls.

Each digit is one pixel. The font occupies a 3×5 ink box on a 4-pixel pitch.
Labels sit inside an eight-pixel-high cell; primary keys have a filled face.
"""

from PIL import Image

# Bank 1 stores studio illustrations below these interface tiles.
UI_TILE_START = 96

FONT = dict(zip(
    "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789 ",
    (
        "010/101/111/101/101", "110/101/110/101/110", "011/100/100/100/011",
        "110/101/101/101/110", "111/100/110/100/111", "111/100/110/100/100",
        "011/100/101/101/011", "101/101/111/101/101", "111/010/010/010/111",
        "001/001/001/101/010", "101/101/110/101/101", "100/100/100/100/111",
        "101/111/111/101/101", "101/111/111/111/101", "010/101/101/101/010",
        "110/101/110/100/100", "010/101/101/111/011", "110/101/110/101/101",
        "011/100/010/001/110", "111/010/010/010/010", "101/101/101/101/111",
        "101/101/101/101/010", "101/101/111/111/101", "101/101/010/101/101",
        "101/101/010/010/010", "111/001/010/100/111",
        "111/101/101/101/111", "010/110/010/010/111", "110/001/010/100/111",
        "110/001/010/001/110", "101/101/111/001/001", "111/100/110/001/110",
        "011/100/110/101/010", "111/001/010/010/010", "010/101/010/101/010",
        "010/101/011/001/110", "000/000/000/000/000",
    ),
))

# Additional marks in short field dialogue.
FONT.update({
    "'": "010/010/000/000/000", ".": "000/000/000/000/010",
    ":": "000/010/000/010/000", "!": "010/010/010/000/010", "?": "110/001/010/000/010",
    ",": "000/000/000/010/100", "-": "000/000/111/000/000",
})


# Shared menu colors. Source RGB, without '#'. The cartridge stores RGB555.
# Reuse a role here for new text or controls. See arcade/Interface.md.
UI_NIGHT = "110f25"
UI_CREAM = "fff2ce"
UI_GOLD = "ffda69"
UI_ICE = "78ffec"
UI_RED = "ff7581"
UI_MUTED = "9c9ebb"
UI_RULE = "393956"
UI_SELECTED = "39295c"
UI_AMBER = "d58b42"
UI_LILAC = "dfa5ff"

# Slots within each row are surface, shadow, midtone, foreground.
# Keep the row order used by the game asset compilers and CardFrame.
UI_PAPER = (UI_NIGHT, UI_RULE, UI_MUTED, UI_CREAM)
UI_HEART = (UI_NIGHT, "493049", "c8415b", UI_RED)
UI_CROWN = (UI_NIGHT, "4d3646", UI_AMBER, UI_GOLD)
UI_GHOST = (UI_NIGHT, "2c3752", "55adc9", UI_ICE)
UI_INKS = (UI_PAPER, UI_HEART, UI_CROWN, UI_GHOST)
# On compact rows a single tile can contain both a key face and a verb.
# Ink 2 draws the key, ink 3 draws the label. UI_PAPER dims the same key.
UI_ACTIONS = (UI_NIGHT, UI_RED, UI_GOLD, UI_CREAM)
# The selector and trophy room use the same keys with orange spark shadows.
UI_MENU = (UI_NIGHT, "ffbb54", UI_GOLD, UI_CREAM)

FACE_LETTERS = {
    "A": ("0110", "1001", "1111", "1001", "1001"),
    "B": ("1110", "1001", "1110", "1001", "1110"),
}


def face_button(label, ink=3):
    """One rounded, filled 8×8 key for the menus and all three live HUDs."""
    face = str(ink)
    edge = "0" + face * 6 + "0"
    rows = [face * 2 + "".join("0" if v == "1" else face for v in line) + face * 2
            for line in FACE_LETTERS[label]]
    return [edge, *rows, face * 8, edge]


def field_strip(label):
    strip = Image.new("L", (80, 8))
    left = 4
    text = label
    if label.startswith("@ "):
        button = key("A", True).point(lambda p: 3 if p == 0 else 0)
        strip.paste(button, (left, 0))
        left += button.width + 4
        text = label[2:]
    # Full-width marks keep their shape. A twenty-character spoken aside
    # borrows only the necessary pixels from the spaces between its words.
    tighten = max(0, left + len(text) * 4 - 1 - strip.width)
    for char in text:
        if char == " " and tighten:
            adjustment = min(2, tighten)
            left -= adjustment
            tighten -= adjustment
        else:
            glyph = lettering(char)
            if glyph.getbbox() and left + glyph.getbbox()[2] > strip.width:
                raise ValueError(f"Field text is wider than the HUD: {label}")
            strip.paste(glyph, (left, 0))
        left += 4
    return strip


# The compact page type has a one-pixel bearing on the same left guide
# as the first ink in the large dialogue letters.
def lettering(word, bearing=0):
    pixels = Image.new("L", (max(1, 4 * len(word)), 8))
    for i, letter in enumerate(word):
        for y, row in enumerate(FONT[letter].split("/"), 1):
            for x, bit in enumerate(row):
                if bit == "1":
                    pixels.putpixel((bearing + 4 * i + x, y + 1), 3)
    return pixels


def key(word, filled=False):
    width = (4 * len(word) + 4 + 7) // 8 * 8
    pixels = Image.new("L", (width, 8), 1)
    face = 0 if filled else 1
    rim = 0 if filled else 2
    for y in range(8):
        inset = 1 if y in (0, 7) else 0
        for x in range(inset, width - inset):
            edge = x in (inset, width - inset - 1) or y in (0, 7)
            pixels.putpixel((x, y), rim if edge else face)
    ink = lettering(word)
    pixels.paste(3, ((width - ink.width + 1) // 2, -1,
                      (width - ink.width + 1) // 2 + ink.width, 7), ink.point(lambda p: 255 if p else 0))
    return pixels


def tile(rows):
    pixels = Image.new("L", (8, 8))
    pixels.putdata([int(n) for row in rows.split("/") for n in row])
    return pixels


def hud_key():
    # The HUD's established BG5 uses ink 3 for light and ink 0 for shadow.
    return key("A", True).point(lambda p: 255 if p == 0 else 0).convert("RGB")


def symbols():
    cap = tile("11111100/11111000/11110000/11110000/11110000/11110000/11111000/11111100")
    return {
        "Void": Image.new("L", (8, 8), 1),
        "TagLeft": tile("11111111/11111111/11111110/11111110/11111110/11111110/11111111/11111111"),
        "TagRight": cap.transpose(Image.Transpose.FLIP_LEFT_RIGHT),
        "Rule": tile("00000000/00000000/00000000/22222222/00000000/00000000/00000000/00000000"),
        "A": key("A", True), "B": key("B"), "Start": key("START"),
        "Select": key("SELECT"), "Directions": tile("00000000/00000000/00200200/02200220/22200222/02200220/00200200/00000000"),
    }


def plate_footer(image, name):
    """Stamp shared button masters onto the visible footer of a painted plate."""
    image = image.copy()
    ground = image.getpixel((0, 0))
    if name == "Title":
        # Only the old PRESS START legend below the portrait is replaced.
        image.paste(ground, (0, 127, 160, 144))
    if name == "Intro":
        image.paste(ground, (0, 124, 160, 144))
        legend = lettering("MOVE WITH THE D-PAD. HOLD A TO CAST.")
        origin = (160 - legend.width) // 2
        for y in range(8):
            for dx in range(legend.width):
                if legend.getpixel((dx, y)):
                    image.putpixel((origin + dx, 124 + y), (146, 115, 145))
    label = "SKIP" if name == "Dedication" else "PLAY" if name == "Title" else "BEGIN"
    pieces = [(key("A", True), True), (lettering(label), False)]
    x = (160 - sum(p.width for p, _ in pieces) - 4) // 2
    baseline = 136 if name == "Dedication" else 134
    for pixels, primary in pieces:
        ramp = ("#d79558", ground, "#927391", ground) if primary else (ground, ground, "#927391", "#ffefbc")
        for dy in range(8):
            for dx in range(pixels.width):
                color = ramp[pixels.getpixel((dx, dy))]
                if isinstance(color, str):
                    color = tuple(bytes.fromhex(color[1:]))
                image.putpixel((x + dx, baseline + dy), color)
        x += pixels.width + 4
    return image
