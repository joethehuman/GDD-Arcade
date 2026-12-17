"""Controller tests for restart, deadlines, aliases and a failed final save.

The failed readback probe touches one uncommitted byte of disposable SRAM.
"""
from hashlib import sha256
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "arcade"))
from check_menus import Crossing, cross, express, live
from check_profiles import ROM, SYM, boot
from playtest import DEAD, Driver, PAUSE, PLAY, ROM as SOLO, run_tracks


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
        frozen = d["X"], d["Hop"], d["Aim"], d["Clock"], d["Seconds"], d["Deadline"], c.m[0xc100:0xc140]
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
        assert frozen == (d["X"], d["Hop"], d["Aim"], d["Clock"], d["Seconds"], d["Deadline"], c.m[0xc100:0xc140])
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
        assert not any(c.ram())


def deadline(image):
    with boot(image) as c:
        d = play(c)
        c.step(6, "a", "b")
        assert not d["Started"]
        c.step(8)
        c.step(2, "a", "right")
        c.step(7)
        assert (d["Row"], d["X"]) == (7, 88)
        pause(d)
        confirm(d)
        reset(d)
        assert (d["Seconds"], d["Deadline"]) == (22, 60)
        c.step(22*60-1)
        assert d["Mode"] == PLAY and d["Seconds"] == 1
        c.step(2)
        assert d["Mode"] == DEAD and d["Miss"] == 5 and not any(c.ram())
        c.step(30, "a")
        assert d["Mode"] == PLAY and not d["Started"] and d["Seconds"] == 22
        c.step(1)
        # A and B must generate precisely the same hops and repeats as
        # the D-pad. Walk to the median, then back toward the dock.
        d.slide(56)
        run_tracks(d, [6, 5], "out", direction="a")
        assert d["Row"] == 4
        run_tracks(d, [5, 6], "back", direction="b")
        assert d["Row"] == 7
        assert not any(c.ram())


def replay(image):
    with boot(image) as c:
        d = play(c)
        express(c, d)
        old = c.copies(2)
        for _ in range(8):
            c.step(2, "b")
            c.step(10)
            assert d["Mode"] == 3 and d["Stage"] == 1
        c.step(18)
        c.tap("b", 32)
        assert d["Mode"] == PLAY and not d["Started"] and not d["Count"]
        assert live(c, 2) == (0, 1140)
        cross(d, 0, board_records=True)
        assert c.ram() == old
        pause(d)
        confirm(d)
        assert c.m[0xff40] == 0x89
        for y, expected in ((6, b"GATES LOST     1"), (8, f"POINTS LOST {d.word('Score')*10:4d}".encode())):
            line = 0x9c00 + y*32 + 2
            assert bytes(c.m[0, line:line+16]) == expected
        reset(d)
        assert live(c, 2) == (0, 1140) and c.ram() == old
        cross(d, 2, board_records=True)
        pause(d)
        confirm(d)
        c.exit()
        assert c.ram() == old
        c.map(2)
        c.tap("left")
        c.launch()
        assert not d["Bits"] and live(c, 2) == (0, 1140)
    with boot(image, old) as c:
        d = play(c)
        assert live(c, 2) == (0, 1140)
        assert not d["Count"] and not d["Falls"]


def failed_write(image):
    with boot(image) as c:
        d = play(c)
        def fault(_):
            regs = c.p.register_file
            if regs.B == 80:
                c.m[(regs.D << 8) + regs.E] ^= 1

        addr = SYM["CommitProfile.verify"]
        c.p.hook_register(0, addr, fault, None)
        for gate in (0, 1, 2):
            cross(d, gate, board_records=True)
            if gate < 2:
                assert not any(c.ram())
        c.p.hook_deregister(0, addr)
        c.step(20)
        card = bytes(c.m[0, 0x9c00:0x9e40])
        assert b"NOT SAVED" in card and b"CHECK CARTRIDGE" in card
        with boot(image, c.ram()) as recovered:
            assert not recovered["sRiver"] and not play(recovered)["Count"]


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
    deadline(image)
    replay(image)
    failed_write(image)
    solo()
    print("Restart, hops, deadline, failed verification and replay OK", sha256(image).hexdigest())
