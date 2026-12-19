"""Legal-input tests of the diving decks. Run playtest.py on this ROM first."""

import hashlib
import json

from playtest import BUILD, DEAD, HOP, PAUSE, PLAY, ROM, projected, retry, run_tracks
from probe import Observer
from tiles import formation


def at_board(stage):
    """Fast-forward the cold tape, then inspect each new input frame."""
    d = Observer()
    d.detailed = False
    events = json.loads((BUILD / "crossing-frames.json").read_text())
    frame = next(n for n, s, event, *_ in events if s == stage and event == "start")
    for n, buttons in json.loads((BUILD / "crossing-clear.json").read_text()):
        d.tick(min(frame, n), *buttons)
        frame -= min(frame, n)
        if frame == 0:
            break
    assert d["Stage"] == stage and d["Mode"] == PLAY and d["Bits"] == 0
    d.detailed = True
    return d


# Occupied ticks before the drops. The second note starts a 22-tick
# critical period. Use only visible landings on the three real playfields.
CALM = {7: 96, 8: 84, 9: 72}
ROWS = {7: 4, 8: 3, 9: 2}


def reach_bank(d):
    stage = d["Stage"]
    if stage == 7:
        d.slide(120)
        run_tracks(d, [6], "pier")
    else:
        d.slide(40)
        run_tracks(d, [6, 5] if stage == 8 else [6, 5, 4], "entry")
    assert d["Row"] == d["DiveRow"] + 1


def board_float(d, marked=True, forward=False, edge=False):
    """Choose an actual marked or dependable deck, leaving room to ride."""
    stage = d["Stage"]
    row = ROWS[stage]
    deadline = (d["Seconds"]-1)*60 + d["Deadline"]
    length = CALM[stage]+48
    addr = d.names["wLanes"] + 8*row
    phase = d.p.memory[addr+1]
    _, drift, _ = projected(d, row)
    marks = {(phase + d[k]) % 256 for k in ("DiveX", "DiveOther")}
    if row != 4:
        _, next_drift, _ = projected(d, row-1)
        upper = d.p.memory[addr-7]
    options = []
    for x in range(8, 153, 16):
        walk = abs(d["X"]-x)//16*12+5
        for wait in range(5, deadline-walk-length-32):
            t = walk + wait + HOP
            last = t + length - 1
            go = x + drift(last) - drift(t)
            if not 8 <= go <= 152:
                continue
            pos = (x + phase - drift(t)) % 256
            if not any((start in marks) == marked and abs(pos-start-20) <= 10
                       for start, width in formation(stage, row, d["Variant"])):
                continue
            if forward and row != 4:
                aim = (go + upper - next_drift(last+HOP)) % 256
                if not any(6 <= aim-off < width-6
                           for off, width in formation(stage, row-1, d["Variant"])):
                    continue
            target = (12 if row == 4 else 148) if edge else 80
            options.append((4*abs(go-target)+t, x, wait))
    assert options, ("no float", stage, d["Variant"], marked, forward, deadline)
    _, x, wait = min(options)
    d.slide(x)
    d.tick(wait)
    d.note("approach")
    d.tap("a", HOP)
    assert d["Row"] == row and d["Dwell"] == int(marked)
    d.note("aboard")


def exercise(d, outcome, pause=False, folder=None):
    stage = d["Stage"]
    calm = CALM[stage]
    reach_bank(d)
    board_float(d, outcome != "solid", outcome == "forward", outcome == "edge")

    def mark(tag):
        d.note(tag)
        if folder:
            d.p.screen.image.save(folder / f"{stage}-{tag}.png")

    if outcome == "solid":
        d.tick(calm+50)
        assert d["Mode"] == PLAY and not (d["Dwell"] or d["Dive"])
        d.tap("b", 12)
        assert d["Row"] == ROWS[stage]+1
        return
    d.tick(calm-1)
    assert d["Dive"] == 0
    d.tick(1)
    assert d["Dive"] == 1 and d["BubbleTime"]
    assert d.p.memory[0xff18] in (0x9d, 0xff)  # write-only on hardware
    d.tick(3)
    mark("warning")
    if pause:
        d.tick(1, "start")
        assert d["Mode"] == PAUSE
        fields = ("X", "DiveX", "Dive", "Dwell", "Clock", "Deadline", "Seconds")
        frozen = [d[k] for k in fields]
        d.tick(41)
        assert frozen == [d[k] for k in fields]
        d.tick(1, "start")
        assert d["Mode"] == PLAY
    d.tick(22)
    assert d["Dive"] == 1
    d.tick(1)
    assert d["Dive"] == 2 and d["BubbleTime"]
    d.tick(5)
    mark("critical")
    d.tick(16)
    assert d["Mode"] == PLAY and d["Dive"] == 2 and d["Dwell"] == calm+48
    mark("last")
    if outcome in ("forward", "back"):
        d.tap("a" if outcome == "forward" else "b", HOP)
        assert d["Mode"] == PLAY and d["Dive"] == 3
        assert d["Row"] == ROWS[stage] + (-1 if outcome == "forward" else 1)
        mark(outcome)
    else:
        d.tick(1)
        assert d["Mode"] == DEAD and d["Dive"] == 3 and d["Miss"] == 4
        d.tick(4)
        mark("lost")
        retry(d, 4)
        assert d["Row"] == ROWS[stage]+1 and not (d["Dive"] or d["Dwell"])


def immersion(stage, outcome):
    d = at_board(stage)
    folder = BUILD / "crossing-dives"
    folder.mkdir(exist_ok=True)
    try:
        exercise(d, outcome, pause=True, folder=folder)
        (folder / f"{stage}-{outcome}.json").write_text(json.dumps(d.record) + "\n")
        print(stage, outcome, d.busy, "objects/line", d.line, "latest LY")
    finally:
        d.stop()


def hold(stage):
    d = at_board(stage)
    try:
        d.detailed = False
        for _ in range(3):
            d.tick(420, "up")
            if d["Mode"] == DEAD:
                d.tick(1, "a")
            d.tick(6)
            assert d["Count"] <= 1 and d["Stage"] == stage
        print(stage, "three held runs", d["Count"], "gate(s)", d["Falls"], "misses")
    finally:
        d.stop()


if __name__ == "__main__":
    print("ROM", hashlib.sha256(ROM.read_bytes()).hexdigest())
    for level in ROWS:
        for case in ("loss", "forward", "back", "solid", "edge"):
            immersion(level, case)
    for level in range(1, 10):
        hold(level)
