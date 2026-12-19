"""Isolated score and HUD boundary probes on the actual cartridge.

Only the initial numeric counters are primed in emulated RAM. The award,
comparison, display, stage clear, death and retry run as ordinary game code.
Two display-only fixtures separately prime a double-digit chain and timers.
Keep these artificial starting totals out of gameplay replays and records.
"""

import argparse
from pathlib import Path

from check import BUILD, GREEN_CARD, DEAD, CHOOSE, PLAY, ROM, SYMS, Game


def number(g, field, value, size=3):
    address = SYMS[field]
    packed = bytes.fromhex(f"{value:0{2*size}d}")[::-1]
    for i, digit in enumerate(packed):
        g.mem[address+i] = digit


def digits(g, row, col, count=7):
    base = 0x9c00 if g.mem[0xff40] & 8 else 0x9800
    at = base + 32*row + col
    return bytes(g.mem[at:at+count]).decode("ascii")


def probe(path):
    assert path.read_bytes() == ROM.read_bytes()
    target = BUILD / "score-proof"
    target.mkdir(exist_ok=True)
    with Game(path) as g:
        g.play(0, 310)
        assert g("mode") == PLAY and not g.decimal("score")
        number(g, "score", 9999)
        number(g, "best", 9999)
        number(g, "stars", 9998, 2)
        g.play(310, 345)
        g.step(1, "down", True)
        assert g.decimal("score") == g.decimal("best") == 10000
        assert digits(g, 0, 9) == "SURVIVE"
        g.gb.screen.image.save(target / "carry.png")
        g.play(346, GREEN_CARD+10)
        g.step(1, (), True)
        assert g("mode") == CHOOSE
        assert g.decimal("score") == g.decimal("best") == g.decimal("banked") == 10549
        assert digits(g, 2, 6) == "0105490"
        assert g.decimal("stars") == g.decimal("pickupBank") == 9999
        g.gb.screen.image.save(target / "banked.png")
        g.choose(1)
        g.step(3600, (), True)
        assert g("mode") == DEAD
        record = g.decimal("best")
        assert record > 10549 and g.decimal("score") == record
        assert digits(g, 6, 11) == digits(g, 8, 11) == f"{record*10:07d}"
        assert digits(g, 10, 14, 4) == "9999"
        g.gb.screen.image.save(target / "loss.png")
        g.step(2, "a")
        g.step(84, (), True)
        assert g("mode") == PLAY and g("heart") == 3 and g("mongo") == 1
        assert g.decimal("best") == record and g.decimal("score") == 10549
        assert digits(g, 0, 9, 6) == "DEFEAT" and g.decimal("stars") == 9999
        g.gb.screen.image.save(target / "retry.png")
        g.step(3600)
        g.step(2, "b")
        g.step(2)
        assert g("mode") == DEAD and g("mongo") == 1
        g.step(2, "select")
        g.step(48)
        g.step(2, "a")
        g.step(84, (), True)
        assert g("mode") == PLAY and g("wave") == 0
        assert g.decimal("score") == g.decimal("stars") == 0
        assert g.decimal("best") == record and digits(g, 0, 9) == "SURVIVE"

    with Game(path) as g:
        g.play(0, 310)
        number(g, "score", 999998)
        g.play(310, 450)
        g.step(1, (), True)
        assert g.decimal("score") == g.decimal("best") == 999999
        assert digits(g, 0, 9) == "SURVIVE"
        # The active row stays on the objective. The break gets the full score.
        g.play(451, 1390)
        g.step(1, (), True)
        assert g("restTicks") and digits(g, 17, 13) == "9999990"
        g.gb.screen.image.save(target / "ceiling.png")
    for boost in (0, 1):
        with Game(path) as g:
            g.play(0, 310)
            g.mem[SYMS["chainSize"]] = 12
            g.mem[SYMS["chainTime"]] = 36
            g.mem[SYMS["xp"]] = 5
            g.mem[SYMS["surge"]] = 30 * boost
            g.step(4, (), True)
            assert digits(g, 0, 4, 3) == "1/2"
            assert g.mem[0x9a2b:0x9a34] == [49, 50, 246 * boost] + [111]*5 + [102]
            g.gb.screen.image.save(target / f"chain-fixture-{boost}.png")
    print("Survival counters passed 99,990 + 10, stage clear, retry, record, reset, 9,999,990 and XP caps")
    print("Double-digit chain retained five crystals with Surge both on and off")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--rom", type=Path, default=ROM)
    probe(parser.parse_args().rom)
