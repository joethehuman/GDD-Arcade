"""Verify every gate order and authored start on the collection with disposable RAM.

Only complete stages survive power cycles. Rescues survive an ordinary miss
while hearts remain. Previous release partials must never cover a completed stage.
"""
from itertools import permutations
from pathlib import Path
import re

from check_restart import boot, Crossing, cross, ROM
from check_profiles import encode, EXTRA
from playtest import STAGES, hud_font
from tiles import STARTS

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
        assert (x, y, palette) == (stops[g]+4, 28, ramp)
        assert tile in (expected, expected+1)
    # The backing must follow the last gate, even when it is on the left.
    # Leave the shadow and all six dive cues in their normal slots.
    backing = d.c.m[0xfe40:0xfe44]
    if len(order) == 3:
        assert backing == [28, stops[order[-1]]+4, TILES["Shade"], 7]
    else:
        assert not backing[0]
    assert d["Gem"] == backing[0]
    for g, x in enumerate(stops):
        addr = 0x9820 + x//8 - 1
        assert d.c.m[0, addr] == TILES["Taken" if g in order else "Gate"]
        assert d.c.m[1, addr] == (2 if g in order else 1)


class Party(Crossing):
    def note(self, name):
        if name == "claimed":
            badges(self, self.expected)
            line = self.c.m[0, 0x9a20:0x9a34]
            who = ("CARL", "MONGO", "DONUT")[len(self.expected)-1]
            claim = f"{who+' SAFE':16}+{self['Last']*10}"
            assert line == [FONT[ch] for ch in claim]
            assert self.c.m[0, 0x9808] == FONT[str(len(self.expected))]
        return super().note(name)


def enter(c, stage, delay=0):
    c.picker(2)
    c.map(2)
    assert c["sCursor"] == stage
    c.step(delay)
    c.launch()
    d = Party(c)
    assert d["Stage"] == stage
    return d


def starts(image, initial, stage):
    """Reach each arrangement through a different amount of map viewing time."""
    if stage not in STARTS:
        return {None: 0}
    seen = {}
    for delay in range(32):
        with boot(image, initial) as c:
            plan = enter(c, stage, delay)["Variant"]
        seen.setdefault(plan, delay)
        if len(seen) == 4:
            break
    assert set(seen) == set(range(4))
    return seen


def sequence(image, seed, stage, order, delay, variant):
    with boot(image, seed) as c:
        d = enter(c, stage, delay)
        badges(d, ())
        before = c.ram()
        assert not d.word("Score")
        for j, gate in enumerate(order):
            d.expected = order[:j+1]
            if variant is not None:
                assert d["Variant"] == variant and bool(d["Alternate"]) == bool(variant & 1)
            cross(d, gate, board_records=True)
            if j < 2:
                badges(d, d.expected)
                assert c.ram() == before and c["sRiver"] == stage-1
            else:
                assert c["sRiver"] == stage and c.records(2)[stage-1] == d.word("Score") * 10
        return c.copies(2)


def interrupt(image, cleared):
    # Recreate RC1-style partials in every slot, including the final order bit.
    old = bytearray(cleared)
    data = old[768:768+80]
    data[EXTRA:ORDER] = bytes.fromhex("6506 0102") * 9
    data[ORDER:ORDER+2] = bytes([255, 1])
    for start in (768, 896):
        old[start:start+83] = encode(data)
    with boot(image, old) as c:
        d = enter(c, 9)
        badges(d, ())
        assert c.profile(2)[:EXTRA] == data[:EXTRA]
        assert c.ram() == old and not d["Falls"] and not d.word("Score")
        for j, g in enumerate((2, 1)):
            d.expected = (2, 1)[:j+1]
            cross(d, g, board_records=True)
        score = d.word("Score")
        c.step((d["Seconds"] - 1)*60 + d["Deadline"] + 20)
        assert not d["Miss"] and d["Falls"] == 1 and d["Hearts"] == 2
        assert not c["hCardKind"] and (d["X"], d["Row"]) == (72, 7)
        badges(d, (2, 1))
        assert d.word("Score") == score
        c.exit()
        assert c.ram() == old
        c.map(2)
        c.launch()
        badges(d, ())
        assert d["Stage"] == 9 and not d.word("Score")
        assert c.profile(2)[:EXTRA] == data[:EXTRA]
    with boot(image, old) as c:
        d = enter(c, 9)
        badges(d, ())
        assert c.records(2)[8] == d.word("Best") * 10
        assert c.ram() == old and not d["Falls"]


def main():
    image = ROM.read_bytes()
    ram = None
    tested = 0
    for stage in range(1, 10):
        for variant, delay in starts(image, ram, stage).items():
            for order in permutations(range(3)):
                earned = sequence(image, ram, stage, order, delay, variant)
                tested += 1
            print("stage", stage, "plan", variant, "all six orders", flush=True)
        ram = earned
    interrupt(image, ram)
    print(tested, "clears,", tested*3, "rescues,", tested*2,
          "unsaved partials, timeout recovery and 9 legacy slots OK")


if __name__ == "__main__":
    main()
