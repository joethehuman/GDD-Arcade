"""Alternate cold routes on the direct and integrated cartridges.

Record just the game buttons from each direct build and a reversed-order
session from the menu. No state restoration or emulator memory writes.
"""
from contextlib import closing
from hashlib import sha256
from pathlib import Path
from itertools import accumulate
import json
from check import Driver, Pad, OUT, ROM, GAMES, compare, platform
from crossing.playtest import cross, CLEAR

# Order indexes are left, center, right. All six permutations are used.
ORDERS = ((0,1,2), (1,2,0), (2,1,0), (2,0,1), (0,2,1), (1,0,2),
          (2,1,0), (2,0,1), (0,1,2))
GATES = (1140, 2280, 3440, 4540, 5660, 6830, 7960, 9150, 10270)
FAST_CAST = (4470, 13400, 21910, 32200, 42640, 51210, 61040, 74260, 84110)


def crossing():
    d = Driver(Path("build")/GAMES[2].rom)
    try:
        totals = []
        d.tick(174)
        for board, order in enumerate(ORDERS, 1):
            assert d["Stage"] == board
            for slot in order:
                cross(d,slot)
            assert d["Mode"] == CLEAR
            totals.append(10*d.word("Score"))
            d.tick(172 if board == len(ORDERS) else 120)
            if board < len(ORDERS):
                d.tick(6,"a")
                d.tick(100)
        assert tuple(totals) == GATES, totals
        return d.record, GATES
    finally:
        d.stop()


def magic(singles):
    routes, awards = [], []
    for n in range(len(platform.ROUTES)):
        small = n+1 in singles
        route = (platform.SINGLES if small else platform.ROUTES)[n]
        # Add time to look at each new room before moving. The room waits
        # for the first direction or action, so this never runs down a clock.
        if n:
            routes.append("10:a 86")
        totals = platform.SINGLE_SCORES if small else platform.SCORES
        awards.append(totals[n] - (totals[n-1] if n else 0))
        routes.append(route)
    return list(platform.decode(" ".join(routes))), tuple(accumulate(awards))


def run():
    report = dict(sha256=sha256(ROM.read_bytes()).hexdigest())
    out = OUT/"routes"
    out.mkdir(exist_ok=True)
    with closing(Pad(ROM)) as pad:
        pad.step(480)
        for game, (keys, expected) in [
            (GAMES[2], crossing()),
            (GAMES[1], (json.loads(Path("survival/fast-cast.json").read_text()), FAST_CAST)),
            (GAMES[0], magic({2, 5, 7, 10, 11, 13, 16, 17})),
        ]:
            title = game.name
            (out/(title+"-inputs.json")).write_text(json.dumps(keys)+"\n")
            report[title] = compare(pad, game, keys, expected)
            print(title, report[title]["matching_frames"], expected, flush=True)
        assert all(int(pad.digits(g)) == report[g.name]["score"] for g in GAMES)
        (out/"inputs.json").write_text(json.dumps(pad.record)+"\n")
    # A separate cold run demonstrates that even the last room can be
    # solved serially. Its score is much lower than the full combos.
    with closing(Pad(ROM)) as pad:
        pad.step(420)
        keys, expected = magic(set(range(1, len(platform.ROUTES)+1)))
        (out/"singles-inputs.json").write_text(json.dumps(keys)+"\n")
        report["singles"] = compare(pad, GAMES[0], keys, expected)
        print("singles", report["singles"]["matching_frames"], expected)
    (out/"checks.json").write_text(json.dumps(report, indent=2)+"\n")

if __name__ == "__main__":
    run()
