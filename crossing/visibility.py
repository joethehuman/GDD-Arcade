"""Compare the physical surface, scenery and collision bytes in every strip.

Usage: python crossing/visibility.py path/to/collection.gbc [prior.gbc] [--rc25 | --dock]
Baselines are RC2 (older HUD), RC2.5 or the final pre-palace dock layout.
"""
from pathlib import Path
import sys

from tiles import CRATE_INSET, RIDES, STAGES, layouts


def phase_row(bank, attr, phase, base, y):
    """Decode the actual strips, patterns, hardware flips and second lap."""
    stride = 64 if base >= 0x3000 else 32
    stream = base + (y // 8 * 8 + phase) * stride
    ids = bank[stream:stream + stride]
    if stride == 64:
        assert ids[32:] == ids[:32]
    row = []
    for tile in ids[:32]:
        pattern = 0x2000 + tile * 16 if attr & 8 else 0x1400 + (tile - 96) * 16
        iy = (y & 7) ^ (7 if attr & 64 else 0)
        lo, hi = bank[pattern + 2 * iy:pattern + 2 * iy + 2]
        for dx in range(8):
            bit = dx if attr & 32 else 7 - dx
            row.append(((lo >> bit) & 1) + 2 * ((hi >> bit) & 1))
    return row


def gaps(rows, phase, name, decks, pitch):
    """Strip out the motion of every gap and leave room for the trailing wake."""
    for (x, width), (end, _) in zip(decks, decks[1:] + ((pitch, 0),)):
        gap = [row[x + width - phase:end - phase] for row in rows]
        if name in RIDES and name != "Canopy":
            gap[8:] = [row[8:-8] for row in gap[8:]]
        yield gap


def check_scenery(gap, name, where):
    if name not in RIDES:
        assert all(len(set(row)) == 1 for row in gap), (where, "moving traffic ground")
        return
    assert any(len(set(row)) > 1 for row in gap), (where, "missing drift")
    assert all(not any(row) or (4 <= y < 8 and max(row) == 1)
               for y, row in enumerate(gap)), (where, "false footing")
    if name == "Pontoon":
        assert all(row[8:] == row[:-8] for row in gap), (where, "dive seam")


def fixed_tile(rom, bank, y, x):
    """Resolve an 8x8 stamp through either VRAM bank and both map flips."""
    cell = 0x56b + y * 32 + x
    tile, attr = bank[cell], bank[cell+576]
    if attr & 8:
        data, base = bank, 0x2000 + tile * 16
    elif tile < 96:
        data, base = rom, 6 * 0x4000 + tile * 16
    else:
        data, base = bank, 0x1400 + (tile-96)*16
    pairs = [data[i:i+2] for i in range(base, base+16, 2)]
    if attr & 64:
        pairs.reverse()
    pixels = b"".join(pairs)
    if attr & 32:
        pixels = bytes(int(f"{v:08b}"[::-1], 2) for v in pixels)
    return attr & 7, pixels


def check(rom, original=None, rc25=False, dock=False):
    shift = 0 if rc25 or dock else 1
    converted = set() if dock else {(4, 4), (5, 1), (6, 4)}
    if dock:
        assert rom[16*0x4000:24*0x4000] == original[16*0x4000:24*0x4000], "boards 1–8 changed"
    phases = samples = fixed = 0
    for n, (gates, lanes) in enumerate(STAGES, 1):
        offset = (15+n) * 0x4000
        bank = rom[offset:offset + 0x4000]
        assert bank[0x528:0x52b] == bytes(gates)
        kinds = bank[0x533:0x563:8]
        assert len(kinds) == 6 and kinds[0] and kinds.count(0) <= 2
        if n >= 7:
            marked = {7: 4, 8: 3, 9: 2}[n]
            assert kinds[marked-1] == 2 and kinds[marked] == 0
        if original:
            prior = original[offset:offset + 0x4000]
            if n == 9:
                # Only BG3 (stone and foliage) and BG6 (swimmer) changed.
                assert bank[0x508:0x518] == prior[0x508:0x518]
                assert bank[0x520:0x52b] == prior[0x520:0x52b]
            else:
                assert bank[0x500:0x52b] == prior[0x500:0x52b], (n, "palette or gate")
            for r, lane in enumerate((None, *lanes, None)):
                if lane:
                    continue
                for y in (1 + r*2, 2 + r*2):
                    for x in range(20):
                        if n == 9 and not ((r == 0 and x//2 * 16 + 8 in gates) or
                                           (r == 7 and x//2 == 4)):
                            continue  # the new wall, riverbank and dock
                        assert fixed_tile(rom, bank, y, x) == fixed_tile(original, prior, y+shift, x), (n, r, y, x)
                        fixed += 1
        for r, lane in enumerate(lanes, 1):
            if not lane:
                continue
            name, pitch, speed, initial = lane
            data = 0x52b + 8 * r
            assert bank[data+1:data+5] == bytes([initial, 0, speed & 255, pitch & 255])
            start = 0x56b + 576 + (1 + 2*r) * 32
            for alt, decks in enumerate(layouts(n, r, name)):
                contact = 0x1e00 if alt else (bank[data+7]-0xc7)*256
                base = 0x3c00 if alt else (bank[data+5]-0x40)*256
                assert (base >= 0x3000) == (pitch == 256)
                width = decks[0][1]
                for phase in range(8):
                    phases += 1
                    where = n, r, name, alt, phase
                    rows = [phase_row(bank, bank[start + 32*(y//8)], phase, base, y) for y in range(16)]
                    if original and (n, r) in converted:
                        assert not prior[data] and bank[data] == 1, where
                    elif original and (not shift or pitch != 256):
                        # Compare existing strips and contacts even when
                        # the compiler assigned a different graphics page.
                        assert bank[data:data+5] == prior[data:data+5], where
                        old = 0x3c00 if alt else (prior[data+5]-0x40)*256
                        old_hit = 0x1e00 if alt else (prior[data+7]-0xc7)*256
                        assert bank[contact:contact+256] == prior[old_hit:old_hit+256], where
                        if name != "Naiad":
                            for y in range(16):
                                line = start + 32*(y//8)
                                attr = prior[line + 32*shift]
                                assert bank[line] & 7 == attr & 7, where
                                assert rows[y] == phase_row(prior, attr, phase, old, y), where
                    scenery = list(gaps(rows, phase, name, decks, pitch))
                    if phase == 0:
                        for gap in scenery:
                            check_scenery(gap, name, where)
                        reference = scenery
                    else:
                        assert scenery == reference, (where, "unstable scenery")
                    for x in range(256):
                        dx = (x + phase) % pitch
                        if name in RIDES:
                            inset = CRATE_INSET if name == "Crates" else 2
                            lip = any(inset <= dx-a < w-inset for a, w in decks)
                            assert (rows[3][x] == 3) == lip, (where, x)
                            if any(dx-a in (inset, w-1-inset) for a, w in decks):
                                assert rows[11][x] == 3, (where, x)
                            if name == "Crates":
                                assert (rows[11][x] >= 2) == lip, (where, x)
                            if not x:
                                continue
                            safe = rows[3][x-1] == rows[3][x] == 3
                            precision = any(abs(dx-a-w//2) <= 5 for a, w in decks)
                        else:
                            occupied = any(rows[y][x] for y in range(2, 14))
                            assert occupied == (1 <= dx < width - 1), (where, x)
                            if not 4 <= x <= 252:
                                continue
                            safe = not any(rows[y][i] for y in range(2, 14) for i in range(x-4, x+4))
                            precision = min(dx-width-3, pitch-dx-3) <= 5
                        actual = bank[contact+dx]
                        assert actual == (int(precision) if safe else 128), (where, x, actual)
                        samples += 1
                for phase in range(pitch):
                    for x in range(4, 157):
                        # The assembly uses byte addition for every lookup.
                        pos = x + phase
                        assert bank[contact + (pos & 255)] == bank[contact + pos % pitch], (n, r, pos)
    if original:
        print(f"{fixed} gate wall, safe bank and dock tiles identical to the baseline")
    print(f"{phases} lane phases and {samples} paw positions checked in ROM")


if __name__ == "__main__":
    rc25, dock = "--rc25" in sys.argv, "--dock" in sys.argv
    images = [Path(name).read_bytes() for name in sys.argv[1:] if name not in ("--rc25", "--dock")]
    assert not (rc25 and dock) and (not (rc25 or dock) or len(images) == 2)
    check(*images, rc25=rc25, dock=dock)
