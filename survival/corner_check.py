"""Check every visible tick of the Championship's telegraph on real routes.

Prime the final wave by playing Fast Cast II from boot for each approach.
Approach all four corners and give each of two cardinal headings. The
reticle and every ground mark must stay put after the second lock. Reads
only, with no state loads. Output native 160 x 144 frames for inspection.
"""

from itertools import product
import json
from hashlib import sha256

from check import BUILD, SOURCE, ROM, SYMS, Game, PLAY, check_oam


def expected(x, y, buttons):
    dx = bool(buttons & 1) - bool(buttons & 2)
    dy = bool(buttons & 8) - bool(buttons & 4)
    if dx and not dy and (y <= 24 or y >= 120):
        edge = 152 if dx == 1 else 8
        rest = 104 - abs(edge-x)
        if rest > 0:
            return edge, (16+rest if y < 72 else 128-rest)
        return x+104*dx, y
    if dy and not dx and (x <= 16 or x >= 144):
        edge = 128 if dy == 1 else 16
        rest = 104 - abs(edge-y)
        if rest > 0:
            return (8+rest if x < 80 else 152-rest), edge
        return x, y+104*dy
    lead = 40 if dx and dy else 56
    return max(8, min(152, x+dx*lead)), max(16, min(128, y+dy*lead))


def watch(g):
    if g("mode") != PLAY:
        return
    if g("bossState") != 1:
        if g.active:
            assert g.active["ticks"] == 35
            g.active = None
        return
    marks = g.mem[SYMS["marks"]:SYMS["marks"]+8]
    x, y = g("px"), g("py")
    if g("bossDelay") == 35:
        aim = expected(x, y, g("moveDir")) if g("doubleCharge") else (x, y)
        assert aim == tuple(marks[:2]), (x, y, g("moveDir"), marks, aim)
        g.active = dict(at=g.frame+1, player=(x, y), direction=g("moveDir"),
                        second=g("doubleCharge"), marks=marks, ticks=0)
        g.locks.append(g.active)
    lock = g.active
    assert lock and lock["marks"] == marks
    assert 35-lock["ticks"] == g("bossDelay")
    lock["ticks"] += 1
    assert g("cueCount") == 3 and g("cueTile") == 240
    raw = g.mem[0xfe00:0xfea0]
    check_oam(raw, False)
    # Donut, boss and every live enemy precede the warning pair.
    index = 4*(8 + sum(bool(g.mem[n]) for n in range(SYMS["enemies"], SYMS["boss"], 8)))
    warning = [36, 4] if g("doubleCharge") else [17, 12]
    assert raw[index+2:index+4] == warning and raw[index+6] == 8
    assert raw[index+4:index+6] == [marks[1]+12, marks[0]+4]
    for i in (2, 4, 6):
        address = 0x9800 + 32*(marks[i+1]//8) + marks[i]//8
        assert g.mem[address] == 240 + bool(g("time") & 8) and g.mem[1, address] == 5


def trial(h, v, vertical):
    with Game(ROM) as g:
        for duration, held in json.loads((SOURCE/"fast-cast.json").read_text()):
            g.step(duration, held)
            if g("wave") == 8 and g("boss"):
                break
        assert g("mode") == PLAY and g("heart") == 4
        g.locks, g.active = [], None
        g.gb.hook_register(2, SYMS["input_update"], watch, g)
        horiz = ("left", "right")
        vert = ("up", "down")
        for t in range(210):
            if g("mode") != PLAY or (len(g.locks) == 2 and not g.active):
                break
            # Take each corner diagonally, then commit along one wall.
            # Turn away as soon as the second signal appears.
            if not g.locks:
                keys = [horiz[h], vert[v]]
                if 12 <= t < 20:
                    keys.append("a")
            elif len(g.locks) == 1:
                keys = [vert[v] if vertical else horiz[h]]
            else:
                keys = [horiz[1-h], vert[1-v]]
            g.step(1, keys, True)
            if g.active and g.active["second"] and g.active["ticks"] in (3, 19, 35):
                g.gb.screen.image.save(BUILD/"corners"/f'{h}{v}-{vertical}-{g.frame}.png')
        return g.locks


if __name__ == "__main__":
    (BUILD/"corners").mkdir(exist_ok=True)
    runs = {f"{h}{v}-{s}": trial(h, v, s) for h, v, s in product(range(2), repeat=3)}
    turns = [lock for run in runs.values() for lock in run if lock["second"] and lock["ticks"] == 35]
    directions = {turn["direction"] for turn in turns}
    print(len(turns), "complete second locks", sorted(directions), flush=True)
    (BUILD/"corners.json").write_text(json.dumps(dict(sha256=sha256(ROM.read_bytes()).hexdigest(),
                                                   runs=runs), indent=2)+"\n")
    assert len(turns) == 8 and directions == {1, 2, 4, 8}
