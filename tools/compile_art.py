"""Export the editable Aseprite cards and encode them for the CGB PPU."""

from pathlib import Path
import sys

from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
ART = ROOT / "art"
BUILD = ROOT / "build"
sys.path.insert(0, str(ART))
from interface import plate_footer

INK = "#171322"
CARD_PALETTES = [
    (INK, "#32273f", "#584664", "#927391"),
    (INK, "#78424d", "#d79558", "#ffefbc"),
    (INK, "#4c3440", "#b17050", "#efd2a1"),
    (INK, "#25414d", "#4f8584", "#bbecd9"),
    (INK, "#572d48", "#ac5b7b", "#f6b3aa"),
]
INDEX_COLORS = ("#000000", "#555555", "#aaaaaa", "#ffffff")


def rgb(hex_color):
    return tuple(bytes.fromhex(hex_color[1:]))


def cgb_color(hex_color):
    r, g, b = (channel >> 3 for channel in rgb(hex_color))
    return (r | (g << 5) | (b << 10)).to_bytes(2, "little")


def encode_tile(image, x, y, palette):
    indices = {rgb(color): number for number, color in enumerate(palette)}
    encoded = bytearray()
    for row in range(y, y + 8):
        low = high = 0
        for col in range(x, x + 8):
            value = indices[image.getpixel((col, row))]
            low = (low << 1) | (value & 1)
            high = (high << 1) | (value >> 1)
        encoded.extend((low, high))
    return bytes(encoded)


def encode_card(image, name, presets=CARD_PALETTES):
    if image.size != (160, 144):
        raise ValueError(f"{name} must be 160×144")
    palettes = list(presets)
    tile_map, attributes = bytearray(), bytearray()
    tile_ids = {}
    for y in range(0, 144, 8):
        for x in range(0, 160, 8):
            used_colors = {"#" + bytes(color).hex() for color in image.crop((x, y, x + 8, y + 8)).get_flattened_data()}
            if len(used_colors) > 4:
                raise ValueError(f"{name} tile ({x // 8}, {y // 8}) uses {len(used_colors)} colors")
            for palette_id, palette in enumerate(palettes):
                if used_colors.issubset(palette):
                    break
            else:
                if len(palettes) == 8:
                    raise ValueError(f"{name} exceeds eight palettes at ({x // 8}, {y // 8})")
                palette_id = len(palettes)
                colors = sorted(used_colors, key=lambda color: (color != INK, color))
                palette = tuple(colors + [INK] * (4 - len(colors)))
                palettes.append(palette)
            tile = encode_tile(image, x, y, palette)
            if tile not in tile_ids:
                if len(tile_ids) == 256:
                    raise ValueError(f"{name} exceeds 256 tiles")
                tile_ids[tile] = len(tile_ids)
            tile_map.append(tile_ids[tile])
            attributes.append(palette_id)
    tiles = b"".join(tile_ids)
    palette_data = b"".join(cgb_color(color) for palette in palettes for color in palette)
    print(f"{name}: {len(tile_ids)} tiles, {len(palettes)} palettes")
    return palette_data.ljust(64, b"\0") + tile_map + attributes + len(tiles).to_bytes(2, "little") + tiles
