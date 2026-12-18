"""Exercise every upgrade distribution through to the Arena Champion.

Run after make survival. Every entry comes from a cold boot, normal inputs
and a legal run. The collector is a fast control heuristic, not a human.
--pressure takes separate branches from observed wave entries for comparison.
"""

import argparse
from hashlib import sha256
from io import BytesIO
import json

from check import BUILD, CHOOSE, DEAD, NEXT, PLAY, ROM, WON, Game, sweep
from dock_check import enter


# Order of choices, not final ranks. 0 Fast Cast, 1 Mongo, 2 Dash Blast.
# Cover all seven third-pick distributions and all six fourth-pick builds.
ORDERS = ("0011", "0022", "1200", "1210", "1221", "1102", "2201")
PATTERNS = ("idle", "nova", "square", "vertical", "outer", "outer_b")


def profile(g):
    return "".join(str(g(name)) for name in ("rapid", "mongo", "impact"))


def simple(g, pattern):
    start = g.decimal("score")
    toward_top = False
    for t in range(0, 4400, 5):
        if g("mode") != PLAY:
            break
        keys = ""
        if pattern == "square":
            keys = ("right", "down", "left", "up")[(t//40) % 4]
        elif pattern == "vertical":
            if g("py") <= 28:
                toward_top = False
            elif g("py") >= 116:
                toward_top = True
            keys = "up" if toward_top else "down"
        elif pattern.startswith("outer"):
            # Lower right from center, followed by clockwise laps.
            k = (t-50) % 385
            keys = ("right down" if t < 50 else "down" if k < 15 else
                    "left" if k < 120 else "up" if k < 205 else
                    "right" if k < 310 else "down")
        if pattern in ("nova", "outer_b") and t > 50 and not g("novaWait"):
            keys += " b"
        g.step(5, keys)
    g.step(34)  # Include the boss defeat beat and the clear bonus.
    assert g("mode") in (DEAD, NEXT, CHOOSE, WON)
    return dict(hearts=g("heart"), points=10*(g.decimal("score")-start), sampled_tick=t)


def test_patterns(g):
    # No ROM or RAM edits. These six comparative tests branch from the
    # same legitimate entry. Resume that entry for the collector afterward.
    f, held, snap = g.frame, g.held, BytesIO()
    g.gb.save_state(snap)
    results = {}
    for pattern in PATTERNS:
        results[pattern] = simple(g, pattern)
        snap.seek(0)
        g.gb.load_state(snap)
        g.frame, g.held = f, held
    return results


def campaign(order, pressure=None):
    first, second, third, fourth = map(int, order)
    choices = iter((third, fourth))
    with Game(ROM) as g:
        enter(g, first, second)
        sweep(g, 8 if {first, second} == {1, 2} else 5)
        report = {}
        for wave in range(5, 10):
            if g("mode") == CHOOSE:
                g.choose(next(choices))
            else:
                g.advance()
            assert g("mode") == PLAY and g("wave")+1 == wave
            ranks = profile(g)
            if pressure is not None:
                table = pressure.setdefault(wave, {})
                if ranks not in table:
                    table[ranks] = test_patterns(g)
            # A different turning rhythm on these legs keeps the crystal
            # route open. The controller still follows the nearest drop.
            rhythm = {(5, "021"): 9, (6, "021"): 7, (6, "111"): 7, (6, "012"): 7,
                      (7, "022"): 8, (7, "112"): 7, (9, "022"): 11,
                      (9, "202"): 8, (9, "211"): 7, (9, "112"): 8}
            sweep(g, rhythm.get((wave, ranks), 5))
            assert g("mode") in (NEXT, CHOOSE, WON), (order, wave, g("mode"))
            report[wave] = dict(ranks=ranks, hearts=g("heart"),
                                score=10*g.decimal("score"), xp=g.decimal("stars"))
        assert g("mode") == WON and g.decimal("best") == g.decimal("score")
        print(order, ranks, report[9]["score"], [v["hearts"] for v in report.values()], flush=True)
        return report


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--pressure", action="store_true")
    args = parser.parse_args()
    branches = {} if args.pressure else None
    runs = {order: campaign(order, branches) for order in ORDERS}
    data = dict(sha256=sha256(ROM.read_bytes()).hexdigest(), runs=runs)
    assert len({run[5]["ranks"] for run in runs.values()}) == 7
    assert len({run[9]["ranks"] for run in runs.values()}) == 6
    if branches:
        data["branches"] = branches
        for wave, table in branches.items():
            wins = {p: sum(bool(result[p]["hearts"]) for result in table.values())
                    for p in PATTERNS}
            print(wave, len(table), "builds", wins)
    path = "pressure.json" if branches else "campaign.json"
    (BUILD/path).write_text(json.dumps(data, indent=2)+"\n")
    if branches:
        for wave, table in branches.items():
            for ranks, result in table.items():
                assert not result["idle"]["hearts"] and not result["nova"]["hearts"], (wave, ranks)
