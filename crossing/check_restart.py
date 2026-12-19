"""Controller tests for restart, deadlines, aliases and a failed final save.

The failed readback probe touches one uncommitted byte of disposable SRAM.
"""
from hashlib import sha256
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "arcade"))
from check_menus import Crossing, cross, display_rgb, express, live, loss_card
from interface import UI_GOLD
from check_profiles import ROM, SYM, boot
from check_ending import records
from playtest import DEAD, Driver, HOP, PAUSE, PLAY, ROM as SOLO, hud_font, projected, retry, run_tracks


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
    for key in (("down", "down", "a") if isinstance(d, Crossing) else ("down", "a")):
        d.tick(2, key)
        d.tick(6)
    assert (d["PausePage"], d["Choice"]) == (1, 0)
    d.tick(2, "down")
    d.tick(6)
    assert d["Choice"] == 1


def reset(d, entry=0):
    d.tick(2, "a")
    fresh(d, entry)


def fresh(d, entry=0):
    assert d["Mode"] == PLAY and d.word("Score") == entry and d["Hearts"] == 3
    for field in ("Count", "Bits", "First", "Falls", "Last", "Quick", "Started", "Hop",
                  "Queue", "Hold", "Repeat", "Centers", "Pending", "Flash", "Miss", "Clean",
                  "MostCenters", "Dive", "Dwell", "PausePage", "Choice", "BankTime"):
        assert not d[field], field
    assert (d["X"], d["Row"], d["Farthest"], d["Clock"], d["Bonus"]) == (72, 7, 7, 60, 15)
    assert (d["Seconds"], d["Deadline"]) == (max(11, 19-d["Stage"]), 60)


def keys(c, message):
    """Only active keys get gold. The timer has its own five cells."""
    font = hud_font()
    text = message.ljust(15)
    assert bytes(c.m[0, 0x9a20:0x9a20+len(text)]) == bytes(font[ch] for ch in text)
    warning = message == "TIME UP"
    assert bytes(c.m[1, 0x9a20:0x9a2f]) == bytes([7 if warning else 6] * 15)
    for x, ch in enumerate(text):
        if ch in "ab":
            key = c.p.screen.image.crop((x*8, 136, x*8+8, 144)).convert("RGB")
            assert sorted(key.getcolors())[-1][1] == display_rgb(UI_GOLD), (ch, key.getcolors())


def controls(image):
    with boot(image) as c:
        d = play(c)
        keys(c, " a UP   b DOWN")
        # Pause in flight. Neither cancel nor held navigation may add a turn.
        c.step(4, "right")
        keys(c, " a UP   b DOWN")
        pause(d)
        frozen = d["X"], d["Hop"], d["Aim"], d["Clock"], d["Seconds"], d["Deadline"], c.m[0xc100:0xc140]
        c.step(40, "down")
        assert d["Choice"] == 1  # a hold stops on Stage Map
        c.step(2)
        c.step(2, "down")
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
        # A collision costs one heart, with no card or repeating input.
        c.step(200, "up")
        assert d["Mode"] == PLAY and d["Falls"] == 1 and d["Hearts"] == 2
        assert not c["hCardKind"] and not d["Hop"] and not d["Pending"]
        assert d["Row"] == 7 and d["X"] == 72 and d["Seconds"] < 18
        c.step(2)
        for left in (1, 0):
            c.step((d["Seconds"] - 1)*60 + d["Deadline"] + 20)
            assert d["Hearts"] == left and not any(c.ram())
            assert bool(c["hCardKind"]) == (left == 0)
        assert d["Mode"] == DEAD and d["Falls"] == 3
        loss_card(c, 2)
        assert c["sCardTint"] and c.m[0xff40] == 0x89
        c.tap("a", 4)
        assert not c["hCardKind"] and not c["sCardTint"] and c.m[0xff40] == 0x93
        keys(c, " a UP   b DOWN")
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
        assert (d["Seconds"], d["Deadline"]) == (18, 60)
        stage = bytes(c.m[0, 0x9803:0x9807])
        c.step(18*60-1)
        assert d["Mode"] == PLAY and d["Seconds"] == 1
        c.step(2)
        assert d["Mode"] == DEAD and d["Miss"] == 5 and not any(c.ram())
        keys(c, " a UP   b DOWN")
        assert d["Hearts"] == 2 and d["Landing"] and not c["hCardKind"]
        c.step(30, "a")  # Holding a key through recovery cannot launch a hop.
        assert not c["hCardKind"] and not c["sCardTint"]
        assert d["Mode"] == PLAY and not d["Started"] and d["Seconds"] == 18
        assert bytes(c.m[0, 0x9803:0x9807]) == stage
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
        c.tap("start", 32)
        assert d["Mode"] == PLAY and not d["Started"] and not d["Count"]
        assert live(c, 2) == (0, 1140)
        cross(d, 0, board_records=True)
        assert c.ram() == old
        pause(d)
        confirm(d)
        assert c.m[0xff40] == 0x89
        assert b"GATES 1/3" in bytes(c.m[0, 0x9d00:0x9d14])
        assert b"RESTART STAGE?" in bytes(c.m[0, 0x9d40:0x9d54])
        assert str(d.word("Score")*10).encode() in bytes(c.m[0, 0x9cc0:0x9cd4])
        reset(d)
        assert live(c, 2) == (0, 1140) and c.ram() == old
        cross(d, 2, board_records=True)
        pause(d)
        confirm(d)
        c.exit()
        assert c.ram() == old
        c.map(2, 1)
        c.launch()
        assert not d["Bits"] and live(c, 2) == (0, 1140)
    with boot(image, old) as c:
        d = play(c)
        assert live(c, 2) == (0, 1140)
        assert not d["Count"] and not d["Falls"]


def direct_map(image):
    """A retries from scratch. B opens the map. Neither restores gates."""
    for gates in range(3):
        for miss in (False, True):
            with boot(image) as c:
                d = play(c)

                def gate_rows():
                    # Both planes of the heart, stage, score and gate rows.
                    return tuple(bytes(c.m[b, 0x9800:0x9860]) for b in (0, 1))

                original = gate_rows()
                for gate in range(gates):
                    cross(d, gate, board_records=True)
                assert d["Count"] == gates
                if miss:
                    keep = d["Bits"], d["Quick"], d.word("Score")
                    for left in (2, 1):
                        c.step((d["Seconds"] - 1)*60 + d["Deadline"] + 17)
                        assert d["Mode"] == PLAY and d["Hearts"] == left
                        assert (d["Bits"], d["Quick"], d.word("Score")) == keep
                        assert not c["hCardKind"] and not c["sCardTint"]
                    c.step((d["Seconds"] - 1)*60 + d["Deadline"])
                    for ticks in range(15, -1, -1):
                        c.step(1)
                        assert d["Mode"] == DEAD and d["Landing"] == ticks
                        assert not c["hCardKind"] and not c["sCardTint"]
                        keys(c, "TIME UP")
                    c.step(2)  # Transfer the card and render one complete frame.
                    assert c["sCardTint"] and not any(c.ram())
                    loss_card(c, 2)
                    c.shot(f"miss-{gates}")
                    lanes = d.names["wLanes"]
                    phases = bytes(c.m[lanes:lanes+64])
                    c.step(1, "a")
                    fresh(d)
                    assert bytes(c.m[lanes:lanes+64]) == phases
                    c.step(22, "a")
                    assert not d["Started"] and gate_rows() == original
                    c.step(1)
                    assert not c["sCardTint"] and not any(c.ram())
                    assert d["Hearts"] == 3
                    c.step(3 * (18*60+17) + 10)
                    loss_card(c, 2)
                    c.tap("b", 32)
                else:
                    pause(d)
                    c.tap("down", 6)
                    assert d["Choice"] == 1 and not d["PausePage"]
                    assert f"GATES {gates}/3".encode() in bytes(c.m[0, 0x9d00:0x9d14])
                    assert b"LOST" not in bytes(c.m[0, 0x9c00:0x9e40])
                    c.shot(f"pause-{gates}")
                    c.tap("a", 32)
                assert not c["hArcadeGame"] and c["sCursor"] == 1 and not any(c.ram())
                c.launch()
                assert d["Count"] == d["Bits"] == 0 and live(c, 2) == (0, 0)


def last_rail(d):
    """Take the two runs through Platform 83 and stop one hop from the gate."""
    d.slide(104)
    run_tracks(d, [6, 5], "platform")
    d.slide(136)
    line = [projected(d, row)[0] for row in (3, 2, 1)]
    opening = next(t for t in range(18, 400) if all(
        gap(136, t+dt) >= 2 for gap, start, end in zip(line, (8, 24, 34), (16, 26, 39))
        for dt in range(start, end+1)))
    d.tick(opening)
    d.tick(31, "up")
    d.tick(4)
    assert d["Row"] == 1 and d["Pending"] >= 6 and d["Seconds"] < 14


def late_loss(image):
    initial = records((5, 3, 4))
    with boot(image, initial) as c:
        c.picker(2)
        c.map(2, 5)
        c.launch()
        d = Crossing(c)
        for slot in (0, 1):
            cross(d, slot, board_records=True)
        saved = d.word("Score")
        skill = d["Quick"], d["Clean"], d["MostCenters"]
        for hearts in (2, 1):
            last_rail(d)
            for _ in range(72):
                if d["Mode"] == DEAD:
                    break
                d.tick(1)
            assert d["Row"] == 1 and not d["Pending"]
            retry(d, 1)
            assert (d["Hearts"], d["Falls"]) == (hearts, 3-hearts)
            assert (d["Bits"], d["First"], d["Count"]) == (3, 1, 2)
            assert live(c, 2) == (10*saved, 0) and c.ram() == initial
            assert skill == (d["Quick"], d["Clean"], d["MostCenters"])
        # The final jump adds one row, a rescue, any close departure
        # and the remaining speed award. No failed points or clean bonus.
        last_rail(d)
        close = projected(d, 1)[0](136, 0) <= 5
        speed = d["Bonus"] - int(d["Clock"] <= HOP)
        last = d["Pending"] + 1 + 10 + 2*close + speed
        d.tap("up", 12)
        d.tick(36)
        assert d["Last"] == last
        assert d["Clean"] == 2 and d["Bits"] == 7 and d["Hearts"] == 1
        assert c.records(2)[4] == (saved + d["Last"])*10
        earned = c.copies(2)
    with boot(image, earned) as c:
        assert c["sRiver"] == 5 and c.records(2)[4] == (saved + last)*10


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
        cross(d, 2)
        for _ in range(3):
            d.tick((d["Seconds"] - 1)*60 + d["Deadline"] + 1)
            retry(d, 5)
        assert d["Stage"] == 2 and not d["Bits"] and d.word("Score") == entry
    finally:
        d.stop()


if __name__ == "__main__":
    image = ROM.read_bytes()
    controls(image)
    deadline(image)
    replay(image)
    direct_map(image)
    late_loss(image)
    failed_write(image)
    solo()
    print("Restart, hops, deadline, failed verification and replay OK", sha256(image).hexdigest())
