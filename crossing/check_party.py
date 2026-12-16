"""Confirm every gate order and both partial saves with disposable RAM only.

Run after building crossing and the collection. The controller earns the
unlocks. The old-checkpoint check zeros just the formerly unused bytes and
reseals the two copies. No player saves or emulator state files are used.
"""
from itertools import permutations
from pathlib import Path
import re

from check_restart import boot, Crossing, confirm, cross, encode, EXTRA, pause, reset, ROM, SYM
from playtest import STAGES, hud_font

FONT = hud_font()
ORDER = EXTRA + 9 * 4
TILES = {name: int(tile) for name, tile in re.findall(
    r"^DEF T(\w+) EQU (\d+)$", Path("build/crossing.inc").read_text(), re.M)}
EMBLEMS = [(TILES[name], ramp) for name, ramp in (("Carl", 4), ("Mongo", 2), ("Tiara", 3))]


def badges(d, order):
    assert d["Bits"] == sum(1 << g for g in order)
    assert d["Count"] == len(order)
    assert d["First"] == (1 << order[0] if order else 0)
    stops = STAGES[d["Stage"]-1][0]
    obj = d.c.m[0xfe14:0xfe20]
    for j, g in enumerate(sorted(order)):
        y, x, tile, palette = obj[4*j:4*j+4]
        expected, ramp = EMBLEMS[order.index(g)]
        assert (x, y, palette) == (stops[g]+4, 36, ramp)
        assert tile in (expected, expected+1)
    for g, x in enumerate(stops):
        addr = 0x9840 + x//8 - 1
        assert d.c.m[0, addr] == TILES["Taken" if g in order else "Gate"]
        assert d.c.m[1, addr] == (2 if g in order else 1)


class Party(Crossing):
    def note(self, name):
        if name == "claimed":
            badges(self, self.expected)
            line = self.c.m[0, 0x9820:0x9834]
            who = ("CARL", "MONGO", "DONUT")[len(self.expected)-1]
            claim = f"{who+' SAFE':16}+{self['Last']*10}"
            assert line == [FONT[ch] for ch in claim]
            assert self.c.m[0, 0x9808] == FONT[str(len(self.expected))]
        return super().note(name)


def enter(c, stage):
    c.picker(2)
    c.map(2)
    assert c["sCursor"] == stage
    c.launch()
    d = Party(c)
    assert d["Stage"] == stage
    return d


def sequence(image, seed, stage, order):
    ram = seed
    score = 0
    for j, gate in enumerate(order):
        with boot(image, ram) as c:
            d = enter(c, stage)
            badges(d, order[:j])
            assert d.word("Score") == score
            d.expected = order[:j+1]
            cross(d, gate, board_records=True)
            score = d.word("Score")
            bit = 1 << (stage-1) if j == 1 and order[0] > order[1] else 0
            assert int.from_bytes(c.profile(2)[ORDER:ORDER+2], "little") == bit
            if j < 2:
                badges(d, d.expected)
            ram = c.copies(2)
            if j < 2:
                c.exit()
                assert c.ram() == ram
                if bit and order == (2, 0, 1):
                    old = bytearray(ram)
                    data = bytearray(c.profile(2))
                    data[ORDER:ORDER+2] = bytes(2)
                    for start in (768, 896):
                        old[start:start+83] = encode(data)
                    with boot(image, old) as legacy:
                        ld = enter(legacy, stage)
                        badges(ld, (0, 2))
                        assert ld.word("Score") == score and legacy.ram() == bytes(old)
            else:
                assert c["sRiver"] == stage and c.records(2)[stage-1] == score * 10
    return ram


def interrupt(image, cleared):
    # Make all nine boards active at once. The ninth uses the next byte.
    ram = cleared
    for stage in range(9, 0, -1):
        with boot(image, ram) as c:
            c.picker(2)
            c.map(2)
            row, col = divmod(stage-1, 3)
            for _ in range(2-row):
                c.tap("up")
            for _ in range(col if row == 1 else 2-col):
                c.tap("left")
            assert c["sCursor"] == stage
            c.launch()
            d = Crossing(c)
            for g in (2, 1):
                cross(d, g, board_records=True)
            ram = c.copies(2)
    with boot(image, ram) as c:
        d = enter(c, 9)
        badges(d, (2, 1))
        # A held run that survives traffic stops on a ride. Let Donut
        # drift off if necessary. Both the miss and retry keep the order.
        c.step(340, "up")
        assert d["Miss"] and d["Falls"] == 1
        c.tap("a", 16)
        badges(d, (2, 1))
        ram = c.copies(2)
    with boot(image, ram) as c:
        d = enter(c, 9)
        badges(d, (2, 1))
        assert d["Falls"] == 1
        old = c.profile(2)
        assert old[ORDER:ORDER+2] == b"\xff\x01"
        pause(d)
        confirm(d)

        def fault(_):
            regs = c.p.register_file
            if regs.B == 80:
                c.m[(regs.D << 8) + regs.E] ^= 1

        addr = SYM["CommitProfile.verify"]
        c.p.hook_register(0, addr, fault, None)
        c.tap("a", 6)
        c.p.hook_deregister(0, addr)
        assert d["PausePage"] == 2 and c.profile(2) == old
        confirm(d)
        reset(d)
        c.step(48)
        badges(d, ())
        new = c.profile(2)
        assert new[:ORDER-4] == old[:ORDER-4]
        assert new[ORDER-4:ORDER+2] == bytes(4) + b"\xff\x00"
        c.copies(2)


def main():
    image = ROM.read_bytes()
    ram = None
    for stage in range(1, 10):
        for order in permutations(range(3)):
            earned = sequence(image, ram, stage, order)
        ram = earned
    interrupt(image, ram)
    print("54 gate orders, 108 partial resumes, 9 earlier slots and failed restart OK")


if __name__ == "__main__":
    main()
