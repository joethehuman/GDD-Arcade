"""Exercise the new moving decks on the collection with buttons and disposable SRAM."""
from hashlib import sha256

from check_restart import Crossing, ROM, boot, confirm, cross, pause, reset
from check_party import starts
from check_ending import records
from dive_test import CALM, board_float, exercise, reach_bank
from playtest import CLEAR, DEAD, HOP, PLAY, retry
from tiles import STARTS


def launch(c, stage, delay):
    c.picker(2)
    c.map(2, stage)
    c.step(delay)
    c.launch()
    d = Crossing(c)
    assert d["Stage"] == stage
    return d


def sideways(d):
    """A sidestep on a loaded pontoon neither cancels nor restarts its fuse."""
    reach_bank(d)
    board_float(d)
    x = (d["X"] - d["DiveX"]) % 256
    d.tick(CALM[d["Stage"]]-3)
    d.tick(3, "right" if x < 20 else "left")
    assert d["Dive"] == 1 and d["BubbleTime"] and d["HopMute"]
    d.tick(HOP-3)
    assert d["Mode"] == PLAY and not d["Hop"] and d["Dwell"] == CALM[d["Stage"]]+6
    d.tap("down", HOP)
    assert d["Row"] == d["DiveRow"]+1 and not d["Dwell"] and not d["Dive"]


def missed_attempt(image, initial, stage, delay, plan, last):
    """Retain two rescues across three timeouts and a change of arrangement."""
    with boot(image, initial) as c:
        d = launch(c, stage, delay)
        for slot in range(3):
            if slot != last:
                cross(d, slot, board_records=True)
        assert d["Count"] == 2 and d["Bits"] == (7 ^ (1 << last))

        def rescued():
            return d.word("Score"), d["Bits"], d["First"], d["Quick"], d["MostCenters"]

        kept = rescued()
        for hearts in (2, 1, 0):
            c.step((d["Seconds"] - 1)*60 + d["Deadline"] + 1)
            assert d["Mode"] == DEAD and d["Miss"] == 5
            if hearts:
                retry(d, 5)
            else:
                c.step(19)
            assert d["Mode"] == (PLAY if hearts else DEAD) and d["Hearts"] == hearts
            assert d["Variant"] == plan and rescued() == kept and c.ram() == initial
        c.tap("a", 4)
        assert d["Hearts"] == 3 and d["Falls"] == 3 and d["Mode"] == PLAY
        assert rescued() == kept and d["Variant"] == (plan+1) % 4
        assert d["Row"] == 7 and not d["Pending"] and not d["Dive"]
        cross(d, last, board_records=True)
        assert d["Mode"] == CLEAR and d["Bits"] == 7
        assert d.word("Score") == kept[0] + d["Last"]
        assert c.records(2)[stage-1] == d.word("Score")*10
        earned = c.copies(2)
    with boot(image, earned) as c:
        assert c["sRiver"] == stage and c.ram() == earned
        assert c.records(2)[stage-1] > 0


def main():
    image = ROM.read_bytes()
    print("Collection", sha256(image).hexdigest())
    for stage in STARTS:
        initial = records((0, 0, stage-1))
        for plan, delay in starts(image, initial, stage).items():
            if stage in CALM:
                for outcome in ("loss", "back", "forward", "solid", "edge", "side"):
                    with boot(image, initial) as c:
                        d = launch(c, stage, delay)
                        if outcome == "side":
                            sideways(d)
                        else:
                            exercise(d, outcome, pause=True)
                        assert d["Variant"] == plan and c.ram() == initial
                        assert d["Hearts"] == (2 if outcome in ("loss", "edge") else 3)
            with boot(image, initial) as c:
                d = launch(c, stage, delay)
                cross(d, 1, board_records=True)
                pause(d)
                confirm(d)
                reset(d)
                assert d["Variant"] == (plan+1) % 4 and c.ram() == initial
            for last in range(3):
                missed_attempt(image, initial, stage, delay, plan, last)
            print("stage", stage, "start", plan, "restart and all three last gates after retry OK", flush=True)


if __name__ == "__main__":
    main()
