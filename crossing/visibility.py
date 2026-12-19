"""Read the compiled cartridge and compare the art and paw samples in each scroll phase.

Usage: python crossing/visibility.py path/to/collection.gbc [original.gbc]
Both the collection and the direct game carry boards in banks 16 through 24.
"""
from pathlib import Path
import sys

from tiles import CRATE_INSET, RIDES, STAGES, hulls


def phase_row(bank, attr, phase, page, y):
    """Read the actual strips, patterns and hardware flip bits."""
    stream = 0xa00 + page * 512 + (y // 8) * 256 + phase * 32
    row = []
    for tile in bank[stream:stream + 32]:
        pattern = 0x2000 + tile * 16 if attr & 8 else 0x1400 + (tile - 96) * 16
        iy = (y & 7) ^ (7 if attr & 64 else 0)
        lo, hi = bank[pattern + 2 * iy:pattern + 2 * iy + 2]
        for dx in range(8):
            bit = dx if attr & 32 else 7 - dx
            row.append(((lo >> bit) & 1) + 2 * ((hi >> bit) & 1))
    return row


def scenery(rows, phase, name, width, period):
    """Align the gap in strip coordinates. Leave room for a wake on either side."""
    left, right = width - phase, period - phase
    gap = [row[left:right] for row in rows]
    if name in RIDES and name != "Canopy":
        gap[8:] = [row[8:-8] for row in gap[8:]]
    return gap


def check_scenery(gap, name, where):
    if name not in RIDES:
        # A constant scanline stays still as the object moves.
        assert all(len(set(row)) == 1 for row in gap), (where, "moving traffic ground")
        return
    # Dim broken reflections move with the lip. Nothing in open water
    # or sky may extend either support marker.
    assert any(len(set(row)) > 1 for row in gap), (where, "missing drift")
    assert all(not any(row) or (4 <= y < 8 and max(row) == 1)
               for y, row in enumerate(gap)), (where, "false footing")
    if name == "Pontoon":
        # FloodDeck fills a submerged span with copies of one water tile.
        assert all(row[8:] == row[:-8] for row in gap), (where, "dive seam")


def check(rom, original=None):
    phases = samples = 0
    for n, (_, lanes) in enumerate(STAGES, 16):
        offset = n * 0x4000
        bank = rom[offset:offset + 0x4000]
        if original:
            # All five contact pages and the gate, phase and speed records.
            prior = original[offset:offset + 0x4000]
            assert bank[:0x500] == prior[:0x500], n
            assert bank[0x528:0x56b] == prior[0x528:0x56b], n
        for lane_no, lane in enumerate(lanes, 1):
            if not lane:
                continue
            name, period, _, _ = lane
            width = hulls(name)[0][1]
            data = 0x528 + 3 + 8 * lane_no
            page = bank[data + 7] - 0xc7
            assert bank[data + 5] == 0x4a + 2 * page
            start = 0x56b + 576 + (2 + 2 * lane_no) * 32
            for phase in range(8):
                phases += 1
                rows = [phase_row(bank, bank[start + 32 * (y // 8)], phase, page, y)
                        for y in range(16)]
                gap = scenery(rows, phase, name, width, period)
                where = n - 15, lane_no, name, phase
                if phase == 0:
                    check_scenery(gap, name, where)
                    reference = gap
                else:
                    # With the scroll removed, the scenery must never flicker.
                    assert gap == reference, (where, "unstable scenery")
                for x in range(160):
                    dx = (x + phase) % period
                    where = n - 15, lane_no, phase, x
                    if name in RIDES:
                        inset = CRATE_INSET if name == "Crates" else 2
                        assert (rows[3][x] == 3) == (inset <= dx < width - inset), where
                        if dx in (inset, width - 1 - inset):
                            assert rows[11][x] == 3, where
                        if x == 0:
                            continue
                        safe = rows[3][x - 1] == rows[3][x] == 3
                    else:
                        # No invisible stretch in a pair. A dark sleeper or
                        # road line never counts as a moving body.
                        occupied = any(rows[y][x] for y in range(2, 14))
                        assert occupied == (1 <= dx < width - 1), where
                        if x < 4:
                            continue
                        safe = all(not 1 <= (dx + p) % period < width - 1 for p in range(-4, 4))
                    actual = bank[page * 256 + x + phase]
                    assert safe == (actual < 128), where
                    samples += 1
    print(f"{phases} lane phases and {samples} paw positions checked in ROM")


if __name__ == "__main__":
    check(*(Path(name).read_bytes() for name in sys.argv[1:]))
