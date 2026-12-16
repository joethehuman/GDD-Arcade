"""Targeted controller and disposable SRAM checks for Restart Board.

Run from the root after the direct and collection builds. Only the failed
readback probe deliberately corrupts a byte, in an uncommitted SRAM copy.
"""
from hashlib import sha256
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "arcade"))
from check_menus import Crossing, cross, express, live
from check_profiles import (BESTS, EXTRA, ROM, SKILL, SYM, TOTAL, bcd,
                            boot, encode)
from playtest import DEAD, Driver, PAUSE, PLAY, ROM as SOLO, hud_font, run_tracks


def play(c, stage=1):
    c.picker(2)
    c.map(2)
    if c["sCursor"] != stage:
        c.tap("left")
    assert c["sCursor"] == stage
    c.launch()
    return Crossing(c)


def pause(d):
    d.tick(1, "start")
    d.tick(3)
    assert (d["Mode"], d["PausePage"], d["Choice"]) == (PAUSE, 0, 0)


def confirm(d):
    for key in ("down", "a"):
        d.tick(2, key)
        d.tick(6)
    assert (d["PausePage"], d["Choice"]) == (1, 0)
    d.tick(2, "down")
    d.tick(6)
    assert d["Choice"] == 1


def reset(d, entry=0):
    d.tick(2, "a")
    assert d["Mode"] == PLAY and d.word("Score") == entry
    for field in ("Count", "Bits", "Falls", "Last", "Quick", "Started", "Hop",
                  "Queue", "Hold", "Repeat", "Centers", "Pending", "Flash", "Miss"):
        assert not d[field], field
    assert (d["X"], d["Row"], d["Farthest"], d["Clock"], d["Bonus"]) == (72, 7, 7, 60, 15)


def controls(image):
    with boot(image) as c:
        d = play(c)
        # Pause in flight. Neither cancel nor held navigation may add a turn.
        c.step(4, "right")
        pause(d)
        frozen = d["X"], d["Hop"], d["Aim"], d["Clock"], c.m[0xc100:0xc140]
        c.step(40, "down")
        c.step(36, "down", "a")
        assert d["PausePage"] == 1 and not d["Choice"]
        c.step(2)
        c.step(6, "a", "down")
        assert not d["Choice"]
        c.step(1)
        c.tap("a", 3)  # accidental second A cancels
        assert not d["PausePage"] and not d["Choice"]
        confirm(d)
        c.step(2, "a", "down")
        c.step(3)
        assert d["PausePage"] == d["Choice"] == 1
        c.tap("b", 3)
        assert not d["PausePage"] and not d["Choice"]
        assert frozen == (d["X"], d["Hop"], d["Aim"], d["Clock"], c.m[0xc100:0xc140])
        c.step(14, "b", "down")
        assert d["Mode"] == PLAY and d["X"] == 88 and d["Row"] == 7
        c.step(1)
        pause(d)
        confirm(d)
        c.tap("start", 4)
        assert d["Mode"] == PLAY
        run_tracks(d, [6, 5], "first")
        assert d["Pending"] > 0
        pause(d)
        confirm(d)
        reset(d)
        c.step(25, "a")
        assert not d["Started"] and not any(c.ram())
        # An actual miss before the first gate is local to the attempt.
        c.step(200, "up")
        assert d["Mode"] == 1 and d["Falls"] == 1
        c.tap("a", 4)
        pause(d)
        confirm(d)
        reset(d)
        assert not any(c.ram())
        # Two gates and an unfinished climb must all disappear together.
        for slot in (0, 1):
            cross(d, slot, board_records=True)
        assert d["Count"] == 2 and d["Bits"] == 3
        run_tracks(d, [6, 5], "third")
        assert d["Pending"]
        pause(d)
        confirm(d)
        reset(d)
        assert c.copies(2)[768+EXTRA:768+EXTRA+4] == bytes(4)


def checkpoints(image):
    # Sentinel scores in the other two games, then earn a best in this one.
    with boot(image) as c:
        seed = bytearray(c.ram())
        for j in (0, 1):
            data = bytearray(c.profile(j))
            data[0] = 1
            data[TOTAL:TOTAL+3] = data[BESTS:BESTS+3] = bcd(1000 + 10*j)
            start = (j+1)*256
            for offset in (start, start+128):
                seed[offset:offset+83] = encode(data)
    with boot(image, bytes(seed)) as c:
        d = play(c)
        for slot in (0, 1, 2):
            cross(d, slot, board_records=True)
        c.tap("a", 94)
        assert d["Stage"] == 2
        cross(d, 1, board_records=True)
        c.exit()
        c.map(2)
        c.tap("left")
        c.launch()
        assert live(c, 2) == (0, 1150)
        c.step(69)
        for _ in range(7):
            d.tap("up", 12)
        c.step(43)
        c.step(64, "up")
        assert d["Mode"] == 1
        c.tap("a", 17)
        pause(d)
        before = c.copies(2)
        assert c.profile(2)[EXTRA:EXTRA+8] == bytes.fromhex("37020101 33020000")
        confirm(d)
        c.exit()  # Select with A and Down must always win.
        assert c.ram() == before
    return before


def interrupt(image, before):
    with boot(image, before) as c:
        d = play(c)
        assert live(c, 2) == (370, 1150) and d["Falls"] == d["Quick"] == 1
        pause(d)
        confirm(d)
        assert c.m[0xff40] == 0x89
        for y, expected in ((6, b"GATES LOST     1"), (8, b"POINTS LOST  370")):
            line = 0x9c00 + y*32 + 2
            assert bytes(c.m[0, line:line+16]) == expected
        old = c.profile(2)
        cuts = []

        def sample(_):
            if c.p.register_file.B in (80, 40, 1):
                cuts.append(bytes(c.m[0xa000:0xc000]))

        addr = SYM["CommitProfile.loop"]
        c.p.hook_register(0, addr, sample, None)
        reset(d)
        c.p.hook_deregister(0, addr)
        after = c.copies(2)
        new = c.profile(2)
        assert len(cuts) == 6 and old[79]+1 == new[79]
        assert new[:79] == old[:EXTRA]+bytes(4)+old[EXTRA+4:79]
        assert before[:768] == after[:768] and before[1024:] == after[1024:]
        assert live(c, 2) == (0, 1150) and d["Stage"] == 1
        c.step(67)  # same traffic phase as a launch from the map
        express(c, d)
        assert c.profile(2)[SKILL:SKILL+2] == bytes([3, 3])
        assert live(c, 2) == (1140, 1150) and c.records(2)[0] == 1150

    for index, data in enumerate(cuts):
        with boot(image, data) as c:
            assert c.profile(2) == (old if index < 3 else new)
            assert c.ram() == data
    for stage, score, bits in ((1, 0, 0), (2, 330, 2)):
        with boot(image, after) as c:
            d = play(c, stage)
            assert d.word("Score")*10 == score and d["Bits"] == bits
            assert c.records(0)[0] == 1000 and c.records(1)[0] == 1010
            assert c.records(2)[0] == 1150 and c["sRiver"] == 1
            assert c.ram() == after


def failed_write(image, before):
    with boot(image, before) as c:
        d = play(c)
        pause(d)
        confirm(d)
        original = c.profile(2)

        def fault(_):
            regs = c.p.register_file
            if regs.B == 80:
                c.m[(regs.D << 8) + regs.E] ^= 1

        addr = SYM["CommitProfile.verify"]
        c.p.hook_register(0, addr, fault, None)
        c.tap("a", 6)
        c.p.hook_deregister(0, addr)
        assert c.profile(2) == original and live(c, 2) == (370, 1150)
        assert (d["Mode"], d["PausePage"], d["Choice"]) == (PAUSE, 2, 0)
        assert (d["Bits"], d["Falls"], d["Quick"]) == (2, 1, 1)
        assert c.m[0xff40] == 0x89
        line = 0x9c00+6*32+4
        assert bytes(c.m[0, line:line+12]) == b"SAVE FAILED!"
        with boot(image, c.ram()) as recovered:
            assert recovered.profile(2) == original
        confirm(d)
        reset(d)
        c.copies(2)


def missed_checkpoint(image):
    # Fail the first gate and the next fall. The failure must outlast the
    # short animation and must not cover new movement cues after a retry.
    font = hud_font()
    with boot(image) as c:
        d = play(c)

        def status(message):
            assert c.m[0, 0x9820:0x9834] == [font[ch] for ch in message.ljust(20)]

        def fault(_):
            regs = c.p.register_file
            if regs.B == 80:
                c.m[(regs.D << 8) + regs.E] ^= 1

        addr = SYM["CommitProfile.verify"]
        c.p.hook_register(0, addr, fault, None)
        cross(d, 0, board_records=True)
        c.step(95)
        status("SAVE FAILED!")
        c.step(220, "up")
        c.p.hook_deregister(0, addr)
        assert d["Mode"] == DEAD and d["Count"] == 1
        status("SAVE FAILED! @ RETRY")
        with boot(image, c.ram()) as recovered:
            assert not play(recovered)["Count"]
        c.tap("a", 25)
        status("SAVE FAILED!")
        c.step(3, "up")
        c.step(11)
        status("LEAD MONGO     ~+150")
        c.step(220, "up")
        assert d["Mode"] == DEAD
        c.tap("a", 25)
        status("LEAD MONGO     ~+150")
        with boot(image, c.ram()) as recovered:
            assert play(recovered)["Count"] == 1


def solo():
    d = Driver(SOLO)
    try:
        d.tick(174)
        for gate in (0, 1, 2):
            cross(d, gate)
        entry = d.word("Score")
        d.tap("a", 100)
        assert d["Stage"] == 2
        cross(d, 1)
        best = d.word("Best")
        assert best > entry > 0
        pause(d)
        confirm(d)
        reset(d, entry)
        assert d["Stage"] == 2 and d.word("Best") == best
    finally:
        d.stop()


if __name__ == "__main__":
    image = ROM.read_bytes()
    controls(image)
    before = checkpoints(image)
    interrupt(image, before)
    failed_write(image, before)
    missed_checkpoint(image)
    solo()
    print("Restart, cancellation, six interrupted writes, failed verification and replay OK", sha256(image).hexdigest())
