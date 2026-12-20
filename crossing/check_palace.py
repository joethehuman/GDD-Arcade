"""River Palace controller checks. Build the collection and direct ROMs first."""
from hashlib import sha256
from itertools import permutations

from check_party import badges, interrupt, sequence, starts
from check_restart import ROM, boot, confirm, cross, fresh, pause, reset
from check_rides import launch, missed_attempt, sideways
from check_ending import collection, ordinary, records
from check_menus import card_row, loss_card
from dive_test import exercise, reach_bank
from playtest import DEAD, HOP, PLAY, retry
from tiles import NAMES, STAGES


def swim(d, local_x, button):
    """Hop back from the riverbank at a chosen edge of the visible swimmer."""
    reach_bank(d)
    # The swimmer travels right by one pixel per tick. Read the actual
    # phase at screen x0, then count to touchdown with no input patches.
    phase = d.p.memory[d.names["wLanes"] + 4*8 + 1]
    d.tick((phase + d["X"] - HOP - local_x) % 88)
    d.tick(3, button)
    d.tick(HOP-3)
    assert d["Row"] == 4 and not d["Hop"]


def edges(image, data, delay, variant):
    # The 22 visible columns run from 1 through 22 inclusive. The paws
    # cover x-4..x+3, so centers 27 and 85 are safe on an 88px repeat.
    for x in (27, 85):
        with boot(image, data) as c:
            d = launch(c, 9, delay)
            swim(d, x, "down")
            assert d["Mode"] == PLAY and d["Hearts"] == 3
            d.tap("a", HOP)
            assert d["Row"] == 3 and c.ram() == data

    with boot(image, data) as c:
        d = launch(c, 9, delay)
        for gate in (2, 0):
            cross(d, gate, board_records=True)
        score = d.word("Score")
        for left, x in ((2, 26), (1, 86), (0, 12)):
            swim(d, x, "b")
            assert d["Mode"] == DEAD and d["Miss"] == 1 and d["Hearts"] == left
            assert not d["Pending"] and c.ram() == data
            if left:
                retry(d, 1)
                badges(d, (2, 0))
                assert d.word("Score") == score and d["Variant"] == variant
        c.step(22)
        loss_card(c, 2)
        c.step(1, "a")
        fresh(d)
        c.step(16, "a")
        badges(d, ())
        assert not d["Started"] and d["Variant"] == (variant+1) % 4
        assert c.ram() == data


def restart(image, data, delay, variant):
    with boot(image, data) as c:
        d = launch(c, 9, delay)
        for gate in (1, 2):
            cross(d, gate, board_records=True)
        pause(d)
        assert card_row(c, 4).strip() == b"RIVER PALACE"
        confirm(d)
        reset(d)
        c.step(6)
        badges(d, ())
        assert d["Variant"] == (variant+1) % 4 and c.ram() == data


def main():
    image = ROM.read_bytes()
    print("Collection", sha256(image).hexdigest())
    assert NAMES[6:] == ("GNOME FORTRESS", "THE AKULA", "RIVER PALACE")
    assert STAGES[8][0] == (24, 88, 136) and STAGES[8][1][3] == ("Naiad", 88, 16, 56)
    data = records((0, 0, 8))
    for variant, delay in starts(image, data, 9).items():
        for order in permutations(range(3)):
            earned = sequence(image, data, 9, order, delay, variant)
        for outcome in ("loss", "back", "forward", "solid", "edge", "side"):
            with boot(image, data) as c:
                d = launch(c, 9, delay)
                if outcome == "side":
                    sideways(d)
                else:
                    exercise(d, outcome, pause=True)
                assert d["Variant"] == variant and c.ram() == data
                assert d["Hearts"] == (2 if outcome in ("loss", "edge") else 3)
        for last in range(3):
            missed_attempt(image, data, 9, delay, variant, last)
        restart(image, data, delay, variant)
        edges(image, data, delay, variant)
        print("Start", variant, "six gate orders, rides, three last gates, restart and Naiad edges OK", flush=True)
    interrupt(image, earned)
    ordinary(image, 2)
    collection(image, 2)
    print("Legacy partials, best scores, replay, Puddle Queen, Grand Champion, credits and cold boot OK")


if __name__ == "__main__":
    main()
