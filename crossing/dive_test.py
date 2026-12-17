"""Legal-input tests of the diving decks. Run playtest.py on this ROM first."""

import hashlib
import json

from playtest import BUILD, DEAD, HOP, PAUSE, PLAY, ROM, projected, retry, run_tracks
from probe import Observer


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


def fort(d):
    d.slide(120)
    run_tracks(d, [6], "crab")
    # Start just before the first bubble. Stay aboard for the whole warning.
    for _ in range(450):
        if d["DiveX"] == 117:
            break
        d.tick(1)
    assert d["DiveX"] == 117
    d.tap("up", 12)
    assert d["Row"] == 4 and not d["Dive"]


def regatta(d):
    """Find an intentional transfer to a pontoon about to sink.

    Require a route to the upper plank with time for a full hop on the last
    dry tick. All predictions are checked by playing the resulting buttons.
    """
    d.slide(88)  # arrive for the first warned pontoon before the deadline
    run_tracks(d, [6, 5], "entry")
    _, _, top = projected(d, 1)
    _, mid, _ = projected(d, 2)
    _, lower, center = projected(d, 3)
    start = d["DiveX"]
    choices = []
    for x in range(40, 153, 16):
        walk = abs(x - d["X"]) // 16 * 12 + 5
        for wait in range(10, 360):
            first = walk + wait + HOP
            if center(x, first) > 10:
                continue
            for ride in range(15, 122):
                dest = x + lower(first + ride) - lower(first)
                if dest < 16:
                    break
                land = first + ride + HOP
                left = (start + mid(land)) % 216
                if not (4 <= left <= 13 and 10 <= dest - left <= 30):
                    continue
                jump = land
                while (start + mid(jump + 1)) % 216 <= 53:
                    jump += 1
                takeoff = dest + mid(jump) - mid(land)
                if top(takeoff, jump + HOP) <= 9:
                    choices.append((jump, abs(dest - left - 20), x, wait, ride))
    assert choices
    _, _, x, wait, ride = min(choices)
    d.slide(x)
    d.tick(wait)
    d.tap("up", 12)
    d.tick(ride + HOP - 12)
    d.tap("up", 12)
    assert d["Row"] == 2 and not d["Dive"]


def immersion(stage, escape):
    d = at_board(stage)
    folder = BUILD / "crossing-dives"
    folder.mkdir(exist_ok=True)
    try:
        (fort if stage == 7 else regatta)(d)
        for _ in range(60):
            if d["Dive"]:
                break
            d.tick(1)
        assert d["Dive"] == 1
        _, drift, _ = projected(d, d["Row"])
        x = d["DiveX"]
        lead = next(n for n in range(1, 80) if 54 <= x + drift(n) <= 80)
        assert lead >= 36
        d.tick(6)
        d.p.screen.image.save(folder / f"{stage}-warning.png")
        d.tick(1, "start")
        assert d["Mode"] == PAUSE
        frozen = [d[k] for k in ("X", "DiveX", "Dive", "Clock", "Deadline", "Seconds")]
        d.tick(41)
        assert frozen == [d[k] for k in ("X", "DiveX", "Dive", "Clock", "Deadline", "Seconds")]
        d.tick(1, "start")
        d.tick(lead - 7)
        assert d["Mode"] == PLAY and d["Dive"] == 2
        d.p.screen.image.save(folder / f"{stage}-last.png")
        if escape:
            d.tap("up", 12)
            assert d["Mode"] == PLAY and d["Dive"] == 3
            assert d["Row"] == (3 if stage == 7 else 1)
            d.p.screen.image.save(folder / f"{stage}-escaped.png")
        else:
            d.tick(1)
            assert d["Mode"] == DEAD and d["Dive"] == 3 and d["Miss"] == 4
            d.tick(4)
            d.p.screen.image.save(folder / f"{stage}-lost.png")
            retry(d, 4)
        outcome = "escape" if escape else "loss"
        (folder / f"{stage}-{outcome}.json").write_text(json.dumps(d.record) + "\n")
        print(stage, outcome, lead, "active warning ticks", d.busy, "objects/line", d.line, "latest LY")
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
    for level in (7, 9):
        immersion(level, False)
        immersion(level, True)
    for level in range(1, 10):
        hold(level)
